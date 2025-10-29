# Kurulum Rehberi

Bu rehber PortKiller'ı sisteminize kurmanıza ve yapılandırmanıza yardımcı olacaktır.

## Gereksinimler

Kurulumdan önce şunlara sahip olduğunuzdan emin olun:

- **Bash 3+** (macOS varsayılanı Bash 3, çoğu Linux sisteminde Bash 4+ var)
- **lsof** - macOS'ta varsayılan olarak mevcut, Linux'ta gerekirse kurun
- **Temel Unix araçları**: `ps`, `awk`, `grep` (genellikle önceden yüklü)

İsteğe bağlı ama önerilen:
- **fzf** - İnteraktif fuzzy seçim için (çok daha iyi kullanıcı deneyimi)

## Kurulum Yöntemleri

### Yöntem 1: Doğrudan İndirme (Önerilen)

1. Scripti indirin:

```bash
curl -O https://raw.githubusercontent.com/badsoulstudio/port-killer/main/s.sh
```

Veya repository'yi klonladıysanız:

```bash
git clone https://github.com/badsoulstudio/port-killer.git
cd port-killer
```

2. Scripti çalıştırılabilir yapın:

```bash
chmod +x s.sh
```

3. (İsteğe bağlı) Her yerden erişim için PATH'teki bir dizine taşıyın:

```bash
sudo mv s.sh /usr/local/bin/ppk
```

Artık her yerden çalıştırabilirsiniz:

```bash
ppk
```

### Yöntem 2: Kaynaktan

Kaynak kodunuz varsa:

```bash
cd port-killer
chmod +x s.sh
./s.sh --help
```

## Bağımlılıkları Kurma

### macOS

Tüm bağımlılıklar önceden yüklü. İsteğe bağlı geliştirme:

```bash
# Daha iyi kullanıcı deneyimi için fzf kurun
brew install fzf
```

### Linux (Ubuntu/Debian)

Henüz yoksa `lsof` kurun:

```bash
sudo apt-get update
sudo apt-get install lsof
```

İsteğe bağlı `fzf`:

```bash
# Seçenek 1: apt'den
sudo apt-get install fzf

# Seçenek 2: GitHub'dan (en son sürüm)
git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
~/.fzf/install
```

### Linux (Fedora/RHEL/CentOS)

`lsof` kurun:

```bash
sudo dnf install lsof
```

İsteğe bağlı `fzf`:

```bash
sudo dnf install fzf
```

### Linux (Arch)

AUR'dan kurun:

```bash
yay -S lsof fzf
```

## Kurulum Sonrası Yapılandırma

### 1. Özel Whitelist Oluştur (İsteğe Bağlı)

Özel işlemlerinizi korumak için bir whitelist dosyası oluşturun:

```bash
nano ~/.ppk_whitelist
```

Desenler ekleyin (her satır bir, regex desteklenir):

```
# Geliştirme sunucularım
node
python.*django
# API sunucularım
gunicorn
uvicorn
```

### 2. Kurulumu Test Et

Her şeyin çalıştığını doğrulamak için scripti çalıştırın:

```bash
./s.sh --help
```

Yardım mesajını görmelisiniz.

### 3. İşlem Listesini Test Et

Tüm dinleme TCP portlarınızı listeleyin:

```bash
./s.sh --list
```

Bir işlem listesi görmelisiniz (veya hiçbiri çalışmıyorsa boş bir liste).

### 4. Dry Run Test Et

Hiçbir şeyi gerçekten kapatmadan ne kapatılacağını görün:

```bash
./s.sh --dry-run
```

## Kurulum Doğrulama

Kurulumunuzu doğrulamak için şu kontrolleri çalıştırın:

```bash
# Scriptin çalıştırılabilir olduğunu kontrol et
ls -la s.sh

# Bağımlılıkları kontrol et
which lsof
which ps
which awk
which grep

# İsteğe bağlı fzf'yi kontrol et
which fzf || echo "fzf yüklü değil (isteğe bağlı)"

# Scripti test et
./s.sh --help

# Günlükleme test et
./s.sh --list
cat ~/.process_killer.log
```

## Kurulum Sorun Giderme

### "İzin reddedildi"

Scripti çalıştırılabilir yapın:

```bash
chmod +x s.sh
```

### "Gerekli araçlar eksik"

Eksik araçları kurun:

```bash
# macOS
brew install lsof

# Ubuntu/Debian
sudo apt-get install lsof

# Fedora
sudo dnf install lsof
```

### "Komut bulunamadı"

Scripti özel bir konuma taşıdıysanız, PATH'te olduğundan emin olun veya tam yolu kullanın:

```bash
# PATH'te olup olmadığını kontrol et
which ppk

# PATH'te değilse tam yolu kullan
/path/to/s.sh
```

### "Script çalışıyor ama işlem göstermiyor"

TCP portlarında dinleyen işlem yoksa bu normaldir:

1. Doğrulamak için bir test sunucusu başlatın:
```bash
python3 -m http.server 8000 &
./s.sh --list
```

2. Listedeki Python sunucusunu görmelisiniz.

3. Kapatın:
```bash
./s.sh
# İşlemi seçin ve onaylayın
```

## PATH Yapılandırması (İsteğe Bağlı)

Tam yol olmadan scripti her yerden kullanmak için:

### Seçenek 1: PATH'e Ekle

1. Shell yapılandırma dosyanıza ekleyin:

```bash
# bash için
echo 'export PATH="$PATH:/path/to/portkiller"' >> ~/.bashrc

# zsh için
echo 'export PATH="$PATH:/path/to/portkiller"' >> ~/.zshrc
```

2. Symlink veya alias oluşturun:

```bash
# /usr/local/bin içinde symlink oluştur
sudo ln -s /path/to/portkiller/s.sh /usr/local/bin/ppk

# Veya alias oluştur
echo 'alias ppk="/path/to/portkiller/s.sh"' >> ~/.bashrc
source ~/.bashrc
```

### Seçenek 2: Sistem Komutu Olarak Kur

```bash
sudo cp s.sh /usr/local/bin/ppk
sudo chmod +x /usr/local/bin/ppk

# Artık her yerden kullanabilirsiniz
ppk --help
```

## Güncelleme

En son sürüme güncellemek için:

```bash
# Repository'yi klonladıysanız
cd port-killer
git pull

# Doğrudan indirdiyseniz
curl -O https://raw.githubusercontent.com/badsoulstudio/port-killer/main/s.sh
chmod +x s.sh
```

## Kaldırma

PortKiller'ı kaldırmak için:

1. Scripti kaldırın:
```bash
rm /usr/local/bin/ppk  # taşıdıysanız
# veya
rm /path/to/s.sh
```

2. (İsteğe bağlı) Whitelist'i kaldırın:
```bash
rm ~/.ppk_whitelist
```

3. (İsteğe bağlı) Günlük dosyasını kaldırın:
```bash
rm ~/.process_killer.log
```

## Sonraki Adımlar

- Kullanım talimatları için [README.md](../README.md) dosyasını okuyun
- Katkıda bulunmak istiyorsanız [CONTRIBUTING.md](../CONTRIBUTING.md) dosyasına bakın
- Versiyon geçmişi için [CHANGELOG.md](../CHANGELOG.md) dosyasına bakın

## Yardım Alma

Sorunlarla karşılaşırsanız:

1. [README.md](../README.md) dosyasındaki sorun giderme bölümüne bakın
2. Günlük dosyasını gözden geçirin: `~/.process_killer.log`
3. `--help` bayrağı ile çalıştırın: `./s.sh --help`
4. GitHub'da bir issue açın (uygunsa)

## Destek

Sorular, hata raporları veya özellik istekleri için lütfen GitHub'da bir issue açın veya maintainer'lar ile iletişime geçin.

