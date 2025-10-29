# Değişiklik Geçmişi

Bu projede yapılan tüm önemli değişiklikler bu dosyada belgelenmiştir.

Format [Keep a Changelog](https://keepachangelog.com/tr/1.0.0/)'a dayanmaktadır ve bu proje [Semantic Versioning](https://semver.org/spec/v2.0.0.html)'e uygundur.

## [1.1.0] - 2025-01-20

### Eklendi
- İlk genel yayın
- `ss` (Linux) ve `lsof` (macOS/Linux) kullanarak işlem keşfi
- `fzf` ile interaktif seçim (mevcut olduğunda)
- Aralık ve virgülle ayrılmış indeksleri destekleyen manuel seçim modu
- Varsayılan ve özel desenlerle kapsamlı whitelist sistemi
- Güvenli kapatma sırası: SIGTERM → SIGINT → SIGKILL
- Detaylı işlem bilgisi görüntüleme:
  - PID ve dinleme portu
  - İnsan okunabilir formatta çalışma süresi
  - CPU ve bellek kullanımı
  - Tam komut satırı
  - Çalışma dizini
- CLI bayrakları: `--list`, `--dry-run`, `--force`, `--help`
- `~/.process_killer.log` dosyasına kapsamlı günlükleme
- `NO_COLOR` ortam değişkeni desteği ile renk kodlu çıktı
- Bash 3 uyumluluğu (macOS varsayılan bash ile çalışır)
- İşlem tekilleştirme (aynı PID birden fazla portta)
- İşlem sahipliği kontrolü (yalnızca mevcut kullanıcının işlemlerini kapat)
- İşlemleri kapatmadan önce iki adımlı onay

### Güvenlik
- Yalnızca mevcut kullanıcıya ait işlemler gösterilir
- Kritik servisler için whitelist koruması
- Kapatma işlemlerinden önce manuel onay gerekir
- Uygun gecikmelerle güvenli kapatma sırası

### Performans
- Mevcut olduğunda `ss` kullanarak hızlı işlem keşfi
- Verimli geçici dosya yönetimi
- Trap temizliği ile temiz çıkış işleyicileri

### Dokümantasyon
- Örnekler ve sorun giderme ile eksiksiz README
- Kurulum rehberi (INSTALL.md)
- Katkıda bulunma rehberleri (CONTRIBUTING.md)
- MIT Lisansı

## [Yayınlanmamış]

### Planlanan
- UDP portları desteği (isteğe bağlı)
- Tüm işlem ağaçlarını kapatma (`killpg`)
- Port aralığına göre işlem filtreleme
- İşlem listesini JSON/CSV'ye aktarma
- Özel kapatma sinyalleri desteği
- Komut adına göre işlem gruplama
- SSH uzak port kapatma (deneysel)
- Web UI arayüzü (deneysel)

---

### Versiyon Geçmişi

- **1.1.0** (2025-01-20): Temel işlevsellik ile ilk yayın

### Notlar

- Versiyon numaraları [Semantic Versioning](https://semver.org/)'i takip eder
- Büyük versiyon (x.0.0) uyumsuz API değişiklikleri için
- Küçük versiyon (0.x.0) geriye dönük uyumlu işlevsellik eklemeleri için
- Patch versiyon (0.0.x) geriye dönük uyumlu hata düzeltmeleri için

