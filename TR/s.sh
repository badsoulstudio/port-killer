#!/usr/bin/env bash
#
# ╔════════════════════════════════════════════════════════════════╗
# ║                     Process Port Killer v1.1.0                 ║
# ║                   by BadSoul Studio © 2025                     ║
# ║                                                                ║
# ║  Local TCP portlarında dinleyen tüm işlemleri bulup kapatır    ║
# ║  React, Vue, Next.js, Express, Flask, Django, Flutter, vs.     ║
# ║  GitHub: https://github.com/badsoulstudio/port-killer ║
# ║  License: MIT                                                  ║
# ╚════════════════════════════════════════════════════════════════╝

# Safe PATH
export PATH="/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"

VERSION="1.1.0"

# ── CLI FLAGS ──────────────────────────────────────────────────────────────────
SHOW_LIST_ONLY=0
DRY_RUN=0
FORCE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --list) SHOW_LIST_ONLY=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help)
      cat <<EOF
Process Port Killer v$VERSION
Kullanım:
  ppk [--list] [--dry-run] [--force]

  --list      : Sadece listele, kapatma
  --dry-run   : Ne kapatılacağını göster (kapatma sinyali göndermez)
  --force     : Whitelist korumasını yok say (dikkatli kullan)
  --help      : Bu mesajı göster
EOF
      exit 0
      ;;
    *) echo "Bilinmeyen argüman: $1"; exit 2 ;;
  esac
done

# ── Colors (TTY varsa) ─────────────────────────────────────────────────────────
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
  BLUE='\033[0;34m'; MAGENTA='\033[0;35m'; CYAN='\033[0;36m'; BOLD='\033[1m'
  NC='\033[0m'
else
  RED=''; GREEN=''; YELLOW=''; BLUE=''; MAGENTA=''; CYAN=''; BOLD=''; NC=''
fi

# ── Log ────────────────────────────────────────────────────────────────────────
LOG_FILE="$HOME/.process_killer.log"
log_action() {
  # ISO-8601
  printf '[%(%Y-%m-%dT%H:%M:%S%z)T] %s\n' -1 "$1" >> "$LOG_FILE" 2>/dev/null || true
}

# ── Whitelist (regex satır satır) ─────────────────────────────────────────────
# Varsayılan kritik servisler + kullanıcı dosyası
DEFAULT_WHITELIST='(^|/)(mysqld|mysql|redis-server|redis|postgres|mongod|dockerd|containerd|systemd|launchd|sshd|nginx|apache2|httpd|mdnsresponder)( |$)'
USER_WHITELIST_FILE="$HOME/.ppk_whitelist"
declare -a WHITELIST
WHITELIST+=("$DEFAULT_WHITELIST")
if [[ -f "$USER_WHITELIST_FILE" ]]; then
  # boş/yorum satırları atla
  while IFS= read -r line; do
    [[ -z "$line" || "$line" =~ ^\s*# ]] && continue
    WHITELIST+=("$line")
  done < "$USER_WHITELIST_FILE"
fi
is_whitelisted_cmd() {
  local cmd="$1"
  for rx in "${WHITELIST[@]}"; do
    if [[ "$cmd" =~ $rx ]]; then return 0; fi
  done
  return 1
}

# ── OS detection + collectors ─────────────────────────────────────────────────
OS="$(uname -s)"
HAVE_SS=0; command -v ss >/dev/null 2>&1 && HAVE_SS=1
HAVE_LSOF=0; command -v lsof >/dev/null 2>&1 && HAVE_LSOF=1

if [[ "$OS" == "Linux" && $HAVE_SS -eq 1 ]]; then
  COLLECTOR="ss"
elif [[ $HAVE_LSOF -eq 1 ]]; then
  COLLECTOR="lsof"
else
  echo -e "${RED}Ne ss ne de lsof bulunamadı. Lütfen ss veya lsof kurun.${NC}"
  exit 1
fi

# ── Banner ────────────────────────────────────────────────────────────────────
echo -e "${CYAN}${BOLD}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                   PROCESS PORT KILLER v${VERSION}            ║"
echo "║                   by BadSoul Studio © 2025                   ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"
log_action "Script başlatıldı - Versiyon $VERSION"

# ── Process discovery ─────────────────────────────────────────────────────────
USER_NAME="$(id -un)"
PROCESS_INFO_FILE="$(mktemp)"
cleanup() {
  [[ -f "$PROCESS_INFO_FILE" ]] && rm -f "$PROCESS_INFO_FILE"
  [[ -f "$PID_SEEN_FILE" ]] && rm -f "$PID_SEEN_FILE"
}
trap cleanup EXIT

PID_SEEN_FILE="$(mktemp)"

collect_with_ss() {
  # ss -tunlp → TCP/UDP, LISTEN/UNCONN; sadece TCP LISTEN'e odaklan
  # Format ör: tcp LISTEN 0 4096 127.0.0.1:3000 ... users:(("node",pid=12345,fd=23))
  ss -tunlp 2>/dev/null \
  | awk '/^tcp/ && /LISTEN/ {print}' \
  | while read -r line; do
      # Local address:port
      local_addr_port=$(awk '{print $5}' <<<"$line")
      port=$(sed -E 's/.*:([0-9]+)$/\1/' <<<"$local_addr_port")
      [[ -z "$port" ]] && continue

      # users:(("cmd",pid=123,fd=..)) içinden pid ve cmd çek
      users=$(grep -o 'users:.*' <<<"$line")
      pid=$(grep -o 'pid=[0-9]+' <<<"$users" | head -1 | cut -d= -f2)
      cmd=$(grep -o '\(".*"\)' <<<"$users" | head -1 | sed -E 's/^\("([^"]+)".*/\1/')

      [[ -z "$pid" || -z "$cmd" ]] && continue

      # sadece mevcut kullanıcıya ait prosesler
      if ps -o user= -p "$pid" 2>/dev/null | grep -qx "$USER_NAME"; then
        emit_process_row "$pid" "$port" "$cmd"
      fi
    done
}

collect_with_lsof() {
  # macOS + Linux fallback
  # lsof -nP -iTCP -sTCP:LISTEN
  lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null \
  | tail -n +2 \
  | while read -r line; do
      pid=$(awk '{print $2}' <<<"$line")
      owner=$(awk '{print $3}' <<<"$line")
      [[ "$owner" != "$USER_NAME" ]] && continue
      laddr=$(awk '{print $9}' <<<"$line")
      # IPv4/IPv6 → portu çek
      port=$(sed -E 's/.*:([0-9]+) \(LISTEN\)$/\1/; s/.*:([0-9]+)$/\1/' <<<"$laddr")
      cmd=$(awk '{print $1}' <<<"$line")
      [[ -z "$pid" || -z "$port" ]] && continue
      emit_process_row "$pid" "$port" "$cmd"
    done
}

emit_process_row() {
  local pid="$1" port="$2" cmd="$3"

  # Tekrarlı PID'leri atla (aynı PID birden çok port dinleyebilir; yine de bir kez gösterelim)
  if grep -q "^${pid}$" "$PID_SEEN_FILE" 2>/dev/null; then
    return
  fi
  echo "$pid" >> "$PID_SEEN_FILE"

  # Detay
  local psline etime pcpu pmem full_cmd cwd
  psline=$(ps -p "$pid" -o etime=,pcpu=,pmem=,command= 2>/dev/null)
  etime=$(awk '{print $1}' <<<"$psline")
  pcpu=$(awk '{print $2}' <<<"$psline")
  pmem=$(awk '{print $3}' <<<"$psline")
  full_cmd=$(sed -E 's/^[^ ]+ [^ ]+ [^ ]+ //' <<<"$psline")

  # Çalışma dizini (cwd)
  cwd=""
  if command -v lsof >/dev/null 2>&1; then
    cwd=$(lsof -a -p "$pid" -d cwd -Fn 2>/dev/null | grep '^n' | cut -c2- | head -1)
  fi

  # Whitelist kontrolü (force yoksa)
  local SKIP=0
  if [[ $FORCE -eq 0 ]]; then
    if is_whitelisted_cmd "$full_cmd"; then
      SKIP=1
    fi
  fi

  # Yaz: index sonrası bastıracağız
  printf "0|%s|%s|%s|%s|%s|%s|%s|%s|%s\n" \
    "$pid" "$port" "$cmd" "${etime:-?}" "${pcpu:-0}" "${pmem:-0}" "${full_cmd:-$cmd}" "${cwd:-}" "$SKIP" \
    >> "$PROCESS_INFO_FILE"
}

# Topla
case "$COLLECTOR" in
  ss) collect_with_ss ;;
  lsof) collect_with_lsof ;;
esac

# Indexleri ver ve filtrele (whitelist SKIP=1 olanları listede gri göstereceğiz)
if [[ ! -s "$PROCESS_INFO_FILE" ]]; then
  echo -e "${GREEN}✅ Açık geliştirme/test sunucusu bulunamadı.${NC}"
  log_action "İşlem bulunamadı"
  exit 0
fi

# Sırala PID'e göre, index ata
TMP_SORTED="$(mktemp)"
nl -ba -s'|' "$PROCESS_INFO_FILE" \
|| awk -F'|' '{printf "%s|%s|%s|%s|%s|%s|%s|%s|%s|%s\n",$1,$3,$4,$5,$6,$7,$8,$9,$10,$11}' \
> "$TMP_SORTED"
mv "$TMP_SORTED" "$PROCESS_INFO_FILE"

# ── Liste yazdır ───────────────────────────────────────────────────────────────
echo -e "${YELLOW}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}${BOLD}🧩 Bulunan İşlemler:${NC}"
echo -e "${YELLOW}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

TOTAL=0
while IFS='|' read -r idx pid port cmd etime pcpu pmem full_cmd cwd skip; do
  TOTAL=$((TOTAL+1))
  if [[ "$skip" == "1" && $FORCE -eq 0 ]]; then
    # Whitelist nedeniyle atlanacak
    WL="${YELLOW}(whitelist)${NC}"
  else
    WL=""
  fi
  echo -e "${BOLD}[$idx]${NC} ${BLUE}PID:${NC} ${CYAN}$pid${NC} ${BLUE}Port:${NC} ${GREEN}$port${NC} $WL"
  echo -e "    ${BLUE}Komut:${NC} $full_cmd"
  echo -e "    ${BLUE}Çalışma Süresi:${NC} ${etime:-?}  ${BLUE}CPU:${NC} ${pcpu:-0}%  ${BLUE}Bellek:${NC} ${pmem:-0}%"
  [[ -n "$cwd" ]] && echo -e "    ${BLUE}Dizin:${NC} $cwd"
  echo ""
done < "$PROCESS_INFO_FILE"

echo -e "${YELLOW}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}Toplam: ${TOTAL} işlem bulundu${NC}"
echo ""

if [[ $SHOW_LIST_ONLY -eq 1 ]]; then
  exit 0
fi

# ── Kullanıcıdan devam onayı bekle ───────────────────────────────────────────
echo -e "${YELLOW}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${CYAN}${BOLD}📋 Detaylı liste yukarıda gösterildi.${NC}"
echo -e "${CYAN}${BOLD}   Listeyi inceleyin ve seçim yapmak için Enter'a basın.${NC}"
echo -e "${YELLOW}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
read -rp "➤ Seçim yapmak için Enter'a basın (veya 'n/q' ile iptal): " CONTINUE
[[ "$CONTINUE" =~ ^[nNqQ]$ ]] && { echo -e "${RED}🚫 İptal edildi.${NC}"; log_action "Kullanıcı seçim öncesi iptal etti"; exit 0; }
echo ""

# ── Seçim ─────────────────────────────────────────────────────────────────────
PIDS_TO_KILL=()

fzf_multi_select() {
  # Basit format: [numara] Port:xxxx - komut_adı
  local fzf_output=$(mktemp)
  
  awk -F'|' '{
    cmd_line = $8
    n = split(cmd_line, path_parts, "/")
    if (n > 1) { cmd_line = path_parts[n] }
    split(cmd_line, parts, " ")
    if (length(parts) >= 2) {
      cmd_display = parts[1] " " parts[2]
      if (length(parts) >= 3 && length(cmd_display) < 30) {
        cmd_display = cmd_display " " parts[3]
      }
    } else {
      cmd_display = parts[1]
    }
    if (length(cmd_display) > 35) {
      cmd_display = substr(cmd_display, 1, 32) "..."
    }
    wl_tag = ($10 == "1" ? " [whitelist]" : "")
    printf "[%s] Port %s - %s%s\n", $1, $3, cmd_display, wl_tag
  }' "$PROCESS_INFO_FILE" \
    | fzf --multi --reverse --prompt="Seç (TAB=çoklu, ESC=iptal): " --height=80% 2>/dev/null > "$fzf_output"
  
  if [[ ! -s "$fzf_output" ]]; then
    rm -f "$fzf_output"
    return 1
  fi
  
  while IFS= read -r line; do
    num=$(sed -E 's/^\[([0-9]+)\].*/\1/' <<<"$line")
    pid=$(awk -F'|' -v n="$num" '$1==n{print $2}' "$PROCESS_INFO_FILE")
    PIDS_TO_KILL+=("$pid")
  done < "$fzf_output"
  
  rm -f "$fzf_output"
  return 0
}

if command -v fzf >/dev/null 2>&1; then
  echo -e "${CYAN}ℹ${NC} ${YELLOW}FZF ile seçim yapılıyor...${NC}"
  echo ""
  if ! fzf_multi_select; then
    echo ""
    echo -e "${YELLOW}→ Manuel seçim moduna geçiliyor${NC}"
    echo ""
  fi
fi

if [[ ${#PIDS_TO_KILL[@]} -eq 0 ]]; then
  echo -e "${CYAN}${BOLD}Seçim yapın:${NC}"
  echo -e "  ${GREEN}all${NC} = Tümü | ${GREEN}1,3,5${NC} = Seçili | ${GREEN}1-5${NC} = Aralık | ${RED}n${NC} = İptal"
  echo ""
  read -rp "➤ Numara/Seçenek: " SELECTION
  [[ -z "$SELECTION" || "$SELECTION" =~ ^[nNqQ]$ ]] && { echo -e "${RED}🚫 İptal edildi.${NC}"; log_action "Kullanıcı iptal etti"; exit 0; }

  if [[ "$SELECTION" =~ ^(all|ALL)$ ]]; then
    while IFS='|' read -r idx pid _; do PIDS_TO_KILL+=("$pid"); done < <(awk -F'|' '{print $1"|"$2}' "$PROCESS_INFO_FILE")
  else
    IFS=',' read -ra parts <<<"$SELECTION"
    for sel in "${parts[@]}"; do
      sel="$(echo "$sel" | xargs)"
      if [[ "$sel" =~ ^([0-9]+)-([0-9]+)$ ]]; then
        start="${BASH_REMATCH[1]}"; end="${BASH_REMATCH[2]}"
        for i in $(seq "$start" "$end"); do
          pid=$(awk -F'|' -v n="$i" '$1==n{print $2}' "$PROCESS_INFO_FILE")
          [[ -n "$pid" ]] && PIDS_TO_KILL+=("$pid")
        done
      elif [[ "$sel" =~ ^[0-9]+$ ]]; then
        pid=$(awk -F'|' -v n="$sel" '$1==n{print $2}' "$PROCESS_INFO_FILE")
        [[ -n "$pid" ]] && PIDS_TO_KILL+=("$pid")
      else
        echo -e "${RED}⚠️ Geçersiz: $sel${NC}"
      fi
    done
  fi
fi

# Tekilleştir
UNIQ_FILE="$(mktemp)"
uniq_pids=()
for p in "${PIDS_TO_KILL[@]}"; do
  [[ -n "$p" ]] && grep -q "^${p}$" "$UNIQ_FILE" 2>/dev/null || { echo "$p" >> "$UNIQ_FILE"; uniq_pids+=("$p"); }
done
PIDS_TO_KILL=("${uniq_pids[@]}")
rm -f "$UNIQ_FILE"

if [[ ${#PIDS_TO_KILL[@]} -eq 0 ]]; then
  echo -e "${RED}🚫 Seçim boş.${NC}"
  log_action "İşlem seçilmedi"
  exit 0
fi

# ── Whitelist uyarısı & onay ──────────────────────────────────────────────────
echo ""
echo -e "${YELLOW}Kapatılacak işlemler:${NC}"
for PID in "${PIDS_TO_KILL[@]}"; do
  row=$(awk -F'|' -v p="$PID" '$2==p{print}' "$PROCESS_INFO_FILE")
  port=$(awk -F'|' '{print $3}' <<<"$row")
  full_cmd=$(awk -F'|' '{print $8}' <<<"$row")
  skip=$(awk -F'|' '{print $10}' <<<"$row")
  tag=""
  if [[ "$skip" == "1" && $FORCE -eq 0 ]]; then tag=" ${YELLOW}(whitelist — atlanacak)${NC}"; fi
  echo -e "  ${CYAN}PID $PID${NC} (Port: ${GREEN}$port${NC}) - $full_cmd$tag"
  log_action "Kapatılmak üzere seçildi: PID $PID, Port $port, CMD: $full_cmd"
done

if [[ $DRY_RUN -eq 1 ]]; then
  echo -e "${BLUE}Dry-run: Her şey hazır, kapatma sinyalleri gönderilmeyecek.${NC}"
  exit 0
fi

read -rp "❓ Onaylıyor musunuz? (e/h): " FINAL_CONFIRM
[[ ! "$FINAL_CONFIRM" =~ ^[EeYy]$ ]] && { echo -e "${RED}🚫 İptal edildi.${NC}"; log_action "Kullanıcı onayda iptal etti"; exit 0; }

# ── Safe kill ─────────────────────────────────────────────────────────────────
safe_kill() {
  local pid="$1" wait_after="${2:-3}"

  # Whitelist ise ve --force yoksa atla
  local row skip full_cmd
  row=$(awk -F'|' -v p="$pid" '$2==p{print}' "$PROCESS_INFO_FILE")
  skip=$(awk -F'|' '{print $10}' <<<"$row")
  full_cmd=$(awk -F'|' '{print $8}' <<<"$row")
  if [[ "$skip" == "1" && $FORCE -eq 0 ]]; then
    echo -e "${YELLOW}⏭  Whitelist nedeniyle atlandı: PID $pid${NC}"
    log_action "Atlandı (whitelist) PID $pid | $full_cmd"
    return 0
  fi

  if ! ps -p "$pid" >/dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Zaten kapanmış: PID $pid${NC}"
    log_action "Zaten kapanmış PID $pid"
    return 0
  fi

  echo -e "${YELLOW}⏳ PID $pid → SIGTERM${NC}"
  kill -15 "$pid" 2>/dev/null || true
  for _ in 1 2 3; do
    sleep 1
    ps -p "$pid" >/dev/null 2>&1 || { echo -e "${GREEN}✅ PID $pid kapandı (TERM)${NC}"; log_action "Kapatıldı (TERM) $pid"; return 0; }
  done

  echo -e "${YELLOW}⏳ PID $pid hala yaşıyor → SIGINT${NC}"
  kill -2 "$pid" 2>/dev/null || true
  sleep 1
  ps -p "$pid" >/dev/null 2>&1 || { echo -e "${GREEN}✅ PID $pid kapandı (INT)${NC}"; log_action "Kapatıldı (INT) $pid"; return 0; }

  echo -e "${RED}${BOLD}🛑 Son çare: SIGKILL → PID $pid${NC}"
  kill -9 "$pid" 2>/dev/null || true
  sleep 1
  if ps -p "$pid" >/dev/null 2>&1; then
    echo -e "${RED}❌ PID $pid kapatılamadı.${NC}"
    log_action "Kapatılamadı $pid"
    return 1
  else
    echo -e "${GREEN}✅ PID $pid kapandı (KILL)${NC}"
    log_action "Kapatıldı (KILL) $pid"
    return 0
  fi
}

echo ""
echo -e "${RED}${BOLD}🛑 Kapatma işlemi başlıyor...${NC}"
SUCCESS=0; FAIL=0
for PID in "${PIDS_TO_KILL[@]}"; do
  if safe_kill "$PID"; then
    SUCCESS=$((SUCCESS+1))
  else
    FAIL=$((FAIL+1))
  fi
done

echo ""
echo -e "${YELLOW}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}${BOLD}✅ Bitti${NC}"
echo -e "${GREEN}   Başarılı: $SUCCESS${NC}"
[[ $FAIL -gt 0 ]] && echo -e "${RED}   Başarısız: $FAIL${NC}"
echo -e "${BLUE}   Günlük: $LOG_FILE${NC}"
echo -e "${YELLOW}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
log_action "Script tamamlandı - Başarılı: $SUCCESS, Başarısız: $FAIL"

