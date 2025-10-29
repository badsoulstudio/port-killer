# 🚀 PortKiller - Process Port Killer

<div align="center">

[![GitHub stars](https://img.shields.io/github/stars/badsoulstudio/port-killer?style=for-the-badge&logo=github)](https://github.com/badsoulstudio/port-killer/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/badsoulstudio/port-killer?style=for-the-badge&logo=github)](https://github.com/badsoulstudio/port-killer/network)
[![GitHub issues](https://img.shields.io/github/issues/badsoulstudio/port-killer?style=for-the-badge&logo=github)](https://github.com/badsoulstudio/port-killer/issues)
[![GitHub release](https://img.shields.io/github/v/release/badsoulstudio/port-killer?style=for-the-badge&logo=github)](https://github.com/badsoulstudio/port-killer/releases)
[![License](https://img.shields.io/github/license/badsoulstudio/port-killer?style=for-the-badge)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-10.14+-blue?style=for-the-badge&logo=apple)](https://www.apple.com/macos)
[![Linux](https://img.shields.io/badge/Linux-Ubuntu%20%7C%20Fedora-orange?style=for-the-badge&logo=linux)](https://www.linux.org/)

**Local TCP portlarında dinleyen tüm işlemleri bulup kapatabilen güçlü bir bash scripti**  
Geliştirme sunucuları, API uç noktaları ve makinanızda çalışan tüm local servisleri kapatmak için mükemmel.

[Özellikler](#-özellikler) • [Kurulum](#-kurulum) • [Kullanım](#-kullanım) • [Katkıda Bulunma](../CONTRIBUTING.md) • [Değişiklik Geçmişi](../CHANGELOG.md)

</div>

---

Local TCP portlarında dinleyen **tüm işlemleri bulup kapatabilen** güçlü bir bash scripti. Geliştirme sunucuları, API uç noktaları ve makinanızda çalışan tüm local servisleri kapatmak için mükemmel. React, Vue, Next.js, Angular, Express, Flask, Django, Spring Boot, Flutter ve diğer tüm geliştirme framework'lerini destekler.

macOS ve Linux için Bash 3+ uyumluluğu ile geliştirilmiştir.

## ✨ Özellikler

- 🔍 **Akıllı İşlem Keşfi** - Linux'ta `ss` kullanır (daha hızlı) veya `lsof` yedek olarak
- 🎯 **İnteraktif Seçim** - Güzel fzf arayüzü (mevcut olduğunda) veya manuel giriş
- 🛡️ **Whitelist Koruması** - Kritik servisleri yanlışlıkla sonlandırmadan korur
- 🔄 **Güvenli Kapatma Sırası** - SIGTERM → SIGINT → SIGKILL uygun gecikmelerle
- 📊 **Detaylı Bilgi** - PID, Port, Çalışma Süresi, CPU%, Bellek%, Çalışma Dizini, Tam Komut
- 🚀 **Hızlı ve Güvenilir** - Bash 3+ ile çalışır (macOS varsayılan bash)
- 📝 **Kapsamlı Günlükleme** - Tüm işlemler `~/.process_killer.log` dosyasına kaydedilir
- 🎨 **Renkli Çıktı** - Daha iyi okunabilirlik için isteğe bağlı renkler

## 📋 Gereksinimler

- Bash 3+ (macOS varsayılanı Bash 3)
- `lsof` (macOS'ta varsayılan olarak yüklü, Linux'ta package manager'dan kurulabilir)
- `ps`, `awk`, `grep` (standart Unix araçları)
- İsteğe bağlı: `fzf` interaktif seçim için (otomatik algılanır)

## 🚀 Kurulum

### Yöntem 1: Repository'yi Klonla (Önerilen)

```bash
# Repository'yi klonla
git clone https://github.com/badsoulstudio/port-killer.git
cd port-killer

# Scripti çalıştırılabilir yap
chmod +x s.sh

# Çalıştır
./s.sh
```

### Yöntem 2: Sistem Komutu Olarak Kur

Her yerden `ppk` komutunu kullanmak için:

```bash
# Seçenek A: Symlink oluştur
sudo ln -s $(pwd)/s.sh /usr/local/bin/ppk
sudo chmod +x /usr/local/bin/ppk

# Seçenek B: Sistem yoluna kopyala
sudo cp s.sh /usr/local/bin/ppk
sudo chmod +x /usr/local/bin/ppk

# Artık her yerden kullanabilirsin
ppk
```

### Yöntem 3: Masaüstü Kısayolu Oluştur (macOS)

1. **Masaüstünde bir komut dosyası oluştur:**

```bash
# Komut dosyasını oluştur
cat > ~/Desktop/PortKiller.command << 'EOF'
#!/bin/bash
export PATH="$HOME/bin:$PATH"
cd /path/to/port-killer
exec ./s.sh
EOF

# Çalıştırılabilir yap
chmod +x ~/Desktop/PortKiller.command
```

2. **Dosyadaki yolu** gerçek kurulum dizininize işaret edecek şekilde güncelleyin.

3. Masaüstündeki `PortKiller.command` dosyasına **çift tıklayın** çalıştırmak için.

**Not:** İlk çalıştırmada macOS izin isteyebilir. Sistem Tercihleri → Güvenlik ve Gizlilik → Genel → "Yine de Aç"a tıklayın.

## ⚡ Hızlı Başlangıç

```bash
# İnteraktif modda çalıştır
./s.sh

# Veya ppk olarak kurulduysa
ppk

# Tüm işlemleri listele (kapatma istemi yok)
./s.sh --list

# Ne kapatılacağını gör (dry run)
./s.sh --dry-run

# Whitelist'i yok say (tehlikeli!)
./s.sh --force
```

## 📖 Kullanım

### Temel Kullanım

Scripti argüman olmadan çalıştırın (interaktif mod):

```bash
./s.sh
```

Script, TCP portlarında çalışan **herhangi bir local geliştirme sunucusunu veya servisi** bulup kapatmanıza yardımcı olur:
- React, Vue, Angular, Next.js geliştirme sunucuları
- Express, Flask, Django, Spring Boot API'leri
- Flutter, React Native geliştirme örnekleri
- Local bir portta dinleyen diğer tüm işlemler

**Script şunları yapacak:**
1. Size ait tüm TCP dinleme işlemlerini bulur
2. Her işlem hakkında detaylı bilgi gösterir (Port, Komut, Çalışma Süresi, CPU, Bellek)
3. **Listeyi incelemenizi bekler** - Hazır olduğunuzda Enter'a basın
4. Hangi işlemleri kapatacağınızı seçmenize izin verir (fzf veya manuel seçim)
5. Kapatmadan önce son onay ister

### fzf ile

`fzf` yüklüyse, basitleştirilmiş formatta interaktif bir fuzzy finder görürsünüz:

```
[1] Port 3000 - node server
[2] Port 8000 - python manage
[3] Port 4000 - next dev [whitelist]
[4] Port 6379 - redis-server [whitelist]
```

- **Port numarası ve komut adını** gösterir (ör: "node server", "flutter serve")
- `Tab` ile birden fazla işlem seçin
- `Enter` ile seçimi onaylayın
- Ok tuşlarıyla gezinebilirsiniz
- `ESC` ile iptal edin

### fzf olmadan

`fzf` mevcut değilse, basitleştirilmiş bir seçim istemi görürsünüz:

```
Seçim yapın:
  all = Tümü | 1,3,5 = Seçili | 1-5 = Aralık | n = İptal

➤ Numara/Seçenek:
```

**Örnekler:**
- `all` - Tüm whitelist dışı işlemleri kapat
- `1,3,5` - 1, 3 ve 5 numaralı işlemleri kapat
- `1-5` - 1'den 5'e kadar işlemleri kapat
- `2` - Sadece 2 numaralı işlemi kapat
- `n` veya `q` - İptal

### Komut Satırı Seçenekleri

#### `--list` veya `-l`
Kapatma istemi olmadan tüm işlemleri listele:

```bash
./s.sh --list
```

#### `--dry-run` veya `-d`
Sinyal göndermeden ne kapatılacağını göster:

```bash
./s.sh --dry-run
```

#### `--force` veya `-f`
Whitelist korumasını yok say (tehlikeli!):

```bash
./s.sh --force
```

#### `--help` veya `-h`
Yardım mesajını göster:

```bash
./s.sh --help
```

## 🛡️ Whitelist Sistemi

Script varsayılan olarak kritik servisleri korur. Korunan servisler:
- Veritabanı sunucuları (mysqld, postgres, mongod, redis-server)
- Container runtime'ları (dockerd, containerd)
- Sistem servisleri (systemd, launchd, sshd)
- Web sunucuları (nginx, apache2, httpd)
- DNS servisleri (mdnsresponder)

### Özel Whitelist

Kendi geliştirme sunucularınızı korumak için `~/.ppk_whitelist` dosyası oluşturun:

```bash
# React/Next.js Geliştirme Sunucuları
npm.*start
npm.*dev
next.*dev
vite
react-scripts

# Vue Geliştirme
vue.*serve
npm.*run.*dev

# Flutter Geliştirme
flutter.*run
flutter.*serve

# Python Geliştirme (korumak istiyorsanız)
python.*manage.*runserver
python.*flask.*run
gunicorn
uvicorn

# Node.js Geliştirme
nodemon
pm2

# Hot reload araçları
watchman
hot-reload
```

Her satır bir düzenli ifade (regex) desenidir. `#` ile başlayan satırlar yorum olarak görülür ve yok sayılır.

**Örnekler:**
- `node` - "node" içeren herhangi bir komutla eşleşir
- `npm.*start` - "start" içeren npm komutlarıyla eşleşir (ör: `npm start`)
- `next.*dev` - Next.js dev sunucu komutlarıyla eşleşir
- `flutter.*run` - Flutter run komutlarıyla eşleşir
- `^gunicorn$` - Tam olarak "gunicorn" ile eşleşir (anchors kullanın)
- `vite` - Vite geliştirme sunucusuyla eşleşir

**Yaygın Kullanım Senaryoları:**
- Ana React/Next.js dev sunucunuzu koruyun: `next.*dev`
- Flutter geliştirmesini koruyun: `flutter.*run`
- Tüm npm script'lerini koruyun: `npm.*`
- Belirli port aralığını koruyun: Doğrudan değil, ancak komut adına göre koruyabilirsiniz

## 📊 Görüntüleme Formatı

Script işlemleri açık, düzenli bir formatta gösterir:

```
╔══════════════════════════════════════════════════════════════╗
║                   PROCESS PORT KILLER v1.1.0                 ║
║                   by BadSoul Studio © 2025                   ║
╚══════════════════════════════════════════════════════════════╝

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🧩 Bulunan İşlemler:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[1] PID: 12345 Port: 3000
    Komut: /usr/local/bin/node /path/to/server.js
    Çalışma Süresi: 1:23:45  CPU: 2.5%  Bellek: 1.8%
    Dizin: /Users/dev/myproject

[2] PID: 67890 Port: 8000 (whitelist)
    Komut: /usr/local/bin/python /path/to/django app
    Çalışma Süresi: 0:45:12  CPU: 1.2%  Bellek: 3.4%
    Dizin: /Users/dev/api

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Toplam: 2 işlem bulundu

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 Detaylı liste yukarıda gösterildi.
   Listeyi inceleyin ve seçim yapmak için Enter'a basın.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

➤ Seçim yapmak için Enter'a basın (veya 'n/q' ile iptal):
```

## 🔄 Kapatma Sırası

Güvenliğiniz için script üç adımlı bir kapatma sırası kullanır:

1. **SIGTERM** - Zarif sonlandırma sinyali (en fazla 2 saniye bekler)
2. **SIGINT** - Kesme sinyali (0.5 saniye bekler)
3. **SIGKILL** - Zorla kapatma (son çare, işlem tarafından durdurulamaz)

Bu, işlemin temizlenip zarif bir şekilde çıkması için zaman verir.

## 📝 Günlükleme

Tüm script aktiviteleri `~/.process_killer.log` dosyasına kaydedilir:

```
[2025-01-20 14:30:15] === PortKiller v1.1.0 başlatıldı ===
[2025-01-20 14:30:15] Geçici dizin oluşturuldu: /tmp/PortKiller.ABC123
[2025-01-20 14:30:16] lsof kullanılarak işlemler toplandı
[2025-01-20 14:30:20] PID 12345 (node) kapatılmaya çalışılıyor
[2025-01-20 14:30:20] PID 12345 SIGTERM ile başarıyla kapatıldı
[2025-01-20 14:30:20] 1 işlem başarıyla kapatıldı
[2025-01-20 14:30:20] Script başarıyla tamamlandı
```

## 🔧 Sorun Giderme

### "Gerekli araçlar eksik"
Eksik aracı package manager'ınızla kurun:

```bash
# macOS
brew install lsof

# Ubuntu/Debian
sudo apt-get install lsof

# Fedora/RHEL
sudo dnf install lsof
```

### "İzin reddedildi"
Script sadece size ait işlemleri kapatır. Sistem işlemlerini kapatmak için yükseltilmiş ayrıcalıklarla çalıştırın:

```bash
sudo ./s.sh
```

**Uyarı:** Root olarak çalıştırmak sistemdeki tüm işlemleri gösterir, sadece sizinkileri değil.

### "SIGKILL'den sonra işlem hala çalışıyor"
Bu son derece nadirdir. İşlemin kesintisiz uyku durumunda olup olmadığını kontrol edin:

```bash
ps aux | grep <PID>
```

STAT sütununa bakın. 'D' veya 'Z' gösteriyorsa, işlem özel bir durumdadır.

## 💡 Örnekler

### Local Geliştirme Sunucularını Kapat

Local'de çalışan herhangi bir geliştirme sunucusunu kapat:
- **React/Vue/Next.js**: `npm start`, `npm run dev`, `yarn dev`
- **Express/Node.js**: `node server.js`, `nodemon`
- **Python**: Flask, Django (`python manage.py runserver`)
- **Flutter**: `flutter run`, `flutter serve`
- **Spring Boot/Java**: Herhangi bir Java uygulaması
- **Diğer tüm local portlar**: TCP portunda dinleyen herhangi bir işlem

```bash
./s.sh
# Hangi portları kapatacağınızı seçin veya "all" kullanarak hepsini kapatın
```

### Tüm Dinleme Portlarını Listele
```bash
./s.sh --list | grep -E "Port: [0-9]+"
```

### Ne Kapatılacağını Kontrol Et
```bash
./s.sh --dry-run
```

### Whitelist'li İşlemleri Bile Kapat
```bash
./s.sh --force  # Dikkatli kullanın!
```

## ✅ Uyumluluk

- ✅ macOS (macOS 10.14+ test edildi)
- ✅ Linux (Ubuntu 18.04+, Fedora 32+ test edildi)
- ✅ Bash 3+ (macOS varsayılan bash ile çalışır)
- ✅ Bash 4+
- ✅ Zsh (bazı ayarlamalarla)

## ⭐ Desteğinizi Gösterin

Bu proje size yardımcı olduysa, lütfen GitHub'da ⭐ verin!

<div align="center">

[![Star History Chart](https://api.star-history.com/svg?repos=badsoulstudio/port-killer&type=Date)](https://star-history.com/#badsoulstudio/port-killer&Date)

</div>

## 📄 Lisans

Bu proje MIT Lisansı altında lisanslanmıştır - detaylar için [LICENSE](../LICENSE) dosyasına bakın.

## 👨‍💻 Yazar

**BadSoul Studio**

- GitHub: [@badsoulstudio](https://github.com/badsoulstudio)
- Website: [BadSoul Studio](https://github.com/badsoulstudio)

© 2025 BadSoul Studio

## 🤝 Katkıda Bulunma

Katkılar, sorunlar ve özellik istekleri hoş karşılanır! [Katkıda bulunma rehberine](../CONTRIBUTING.md) göz atabilirsiniz.

## 📝 Değişiklik Geçmişi

Versiyon geçmişi ve güncellemeler için [CHANGELOG.md](../CHANGELOG.md) dosyasına bakın.

