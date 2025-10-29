# Sürüm v1.1.0 - PortKiller

## 🎉 Yeni Sürüm!

**PortKiller v1.1.0** artık kullanılabilir! Local TCP portlarında dinleyen tüm işlemleri bulup kapatabilen güçlü bir bash scripti.

## ✨ Özellikler

- 🔍 **Akıllı İşlem Keşfi** - Linux'ta `ss` kullanır (daha hızlı) veya `lsof` yedek olarak
- 🎯 **İnteraktif Seçim** - Güzel fzf arayüzü (mevcut olduğunda) veya manuel giriş
- 🛡️ **Whitelist Koruması** - Kritik servisleri yanlışlıkla sonlandırmadan korur
- 🔄 **Güvenli Kapatma Sırası** - SIGTERM → SIGINT → SIGKILL uygun gecikmelerle
- 📊 **Detaylı Bilgi** - PID, Port, Çalışma Süresi, CPU%, Bellek%, Çalışma Dizini, Tam Komut
- 🚀 **Hızlı ve Güvenilir** - Bash 3+ ile çalışır (macOS varsayılan bash)
- 📝 **Kapsamlı Günlükleme** - Tüm işlemler `~/.process_killer.log` dosyasına kaydedilir
- 🎨 **Renkli Çıktı** - Daha iyi okunabilirlik için isteğe bağlı renkler

## 🆕 v1.1.0'da Yeni Olanlar

- ✅ "Enter'a basın" akışı ile geliştirilmiş kullanıcı arayüzü
- ✅ Basitleştirilmiş FZF seçim formatı (`Port 3000 - node server` gösterir)
- ✅ Daha iyi komut adı görüntüleme (tam komut bağlamını gösterir)
- ✅ Tüm mesajlar İngilizce'ye dönüştürüldü
- ✅ GitHub badge'leri ile kapsamlı README
- ✅ Masaüstü kısayolu talimatları ile kurulum rehberi
- ✅ Modern geliştirme sunucuları için whitelist örnekleri (React, Vue, Next.js, Flutter)

## 🚀 Hızlı Başlangıç

```bash
# Repository'yi klonla
git clone https://github.com/badsoulstudio/port-killer.git
cd port-killer

# Scripti çalıştırılabilir yap
chmod +x s.sh

# Çalıştır
./s.sh
```

## 📋 Desteklenen Framework'ler

PortKiller **tüm local geliştirme sunucuları** ile çalışır:
- React, Vue, Angular, Next.js
- Express, Flask, Django, Spring Boot
- Flutter, React Native
- Ve TCP portlarında dinleyen diğer tüm işlemler

## 📦 Kurulum Seçenekleri

1. **Repository Klonla** - Geliştirme için önerilir
2. **Sistem Komutu** - `ppk` komutu olarak kur
3. **Masaüstü Kısayolu** - macOS tek tıkla erişim

Detaylı talimatlar için [INSTALL.md](../INSTALL.md) dosyasına bakın.

## 🔗 Bağlantılar

- **Repository**: https://github.com/badsoulstudio/port-killer
- **Issues**: https://github.com/badsoulstudio/port-killer/issues
- **Dokümantasyon**: [README.md](../README.md) dosyasına bakın

## 📄 Lisans

MIT Lisansı - detaylar için [LICENSE](../LICENSE) dosyasına bakın.

## 👨‍💻 Yazar

**BadSoul Studio** © 2025

---

**İndir**: [Kaynak kod (zip)](https://github.com/badsoulstudio/port-killer/archive/refs/tags/v1.1.0.zip) | [Kaynak kod (tar.gz)](https://github.com/badsoulstudio/port-killer/archive/refs/tags/v1.1.0.tar.gz)

