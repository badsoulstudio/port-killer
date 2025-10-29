# PortKiller'a Katkıda Bulunma

PortKiller'a katkıda bulunmayı düşündüğünüz için teşekkürler! Bu belge katkıda bulunma için rehberler ve talimatlar sağlar.

## Davranış Kuralları

- Saygılı ve kapsayıcı olun
- Yeni gelenleri karşılayın ve öğrenmelerine yardımcı olun
- Yapıcı geri bildirime odaklanın
- Farklı bakış açılarına ve deneyimlere saygı gösterin

## Nasıl Katkıda Bulunulur

### Hata Bildirme

Bir hata bulursanız, lütfen şunlarla bir issue açın:

1. **Net Başlık** - Sorunun kısa özeti
2. **Açıklama** - Problemin detaylı açıklaması
3. **Yeniden Oluşturma Adımları** - Hatayı nasıl tetikleyeceksiniz
4. **Beklenen Davranış** - Ne olması gerekir
5. **Gerçek Davranış** - Gerçekte ne oluyor
6. **Ortam** - İşletim Sistemi, Bash versiyonu, diğer araçlar
7. **Günlük Dosyası** - `~/.process_killer.log` dosyasının ilgili kısımları

Örnek:

```
Başlık: macOS'ta whitelist çalışmıyor
Açıklama: Özel whitelist desenleri yok sayılıyor

Adımlar:
1. ~/.ppk_whitelist dosyasını "node" ile oluştur
2. ./s.sh --list çalıştır
3. Node işlemleri hala gösteriliyor

Beklenen: Node işlemleri (whitelist) olarak işaretlenmeli
Gerçek: Node işlemleri whitelist işareti olmadan gösteriliyor
Ortam: macOS 12.0, Bash 3.2
```

### Özellik Önerme

Özellik istekleri şunları içermelidir:

1. **Net Başlık** - Özelliğin kısa özeti
2. **Problem** - Ne sorunu çözüyor?
3. **Önerilen Çözüm** - Nasıl çalışmalı?
4. **Alternatifler** - Düşündüğünüz diğer çözümler
5. **Ek Bağlam** - Ekran görüntüleri, örnekler, vb.

### Pull Request'ler

Pull request'ler hoş karşılanır! Lütfen şu rehberleri takip edin:

1. **Repository'yi fork'layın**
2. **Bir feature branch oluşturun**:
   ```bash
   git checkout -b feature/my-feature
   ```
3. **Kodlama standartlarına uygun değişikliklerinizi yapın**
4. **Değişikliklerinizi kapsamlı şekilde test edin**
5. **Net mesajlarla commit yapın**:
   ```bash
   git commit -m "UDP port desteği ekle"
   ```
6. **Fork'unuza push edin**:
   ```bash
   git push origin feature/my-feature
   ```
7. **Net bir açıklama ile Pull Request açın**

## Kodlama Standartları

### Bash Stili

- Anlamlı değişken isimleri kullanın
- Karmaşık mantığı yorumlayın
- Mevcut kod stilini takip edin
- Fonksiyonları odaklı ve küçük tutun
- Fonksiyonlarda local değişkenler kullanın

```bash
# İyi
local process_count=0
declare -r max_retries=3

# Kötü
pc=0
retries=3  # Sabit değil
```

### Uyumluluk

**Kritik:** Bash 3+ uyumluluğunu koruyun:

```bash
# İyi - Bash 3 uyumlu
declare -a my_array
my_array=(item1 item2 item3)

# Kötü - Yalnızca Bash 4+
declare -A my_assoc  # Associative arrays Bash 3'te yok
mapfile my_array      # Bash 3'te yok
```

### Hata Yönetimi

Her zaman hataları yönetin:

```bash
# İyi
if ! command -v tool >/dev/null 2>&1; then
    print_error "Araç bulunamadı"
    exit 1
fi

# Kötü
tool --help  # Başarısız olabilir
```

### Dokümantasyon

- Kullanıcıya yönelik değişiklikler için README.md'yi güncelleyin
- Karmaşık fonksiyonlar için yorum ekleyin
- Önemli değişiklikler için CHANGELOG.md'yi güncelleyin
- Dokümantasyon yorumlarını İngilizce tutun

### Test Etme

Değişikliklerinizi test edin:

```bash
# Temel işlevselliği test et
./s.sh --help
./s.sh --list

# Gerçek işlemlerle test et
python3 -m http.server 8000 &
./s.sh --list
./s.sh --dry-run
# Kapat
./s.sh

# Farklı işletim sistemlerinde test et
# macOS
./s.sh --list

# Linux
./s.sh --list
```

## Geliştirme Kurulumu

1. **Repository'yi klonlayın**:
   ```bash
   git clone https://github.com/badsoulstudio/port-killer.git
   cd port-killer
   ```

2. **Scripti çalıştırılabilir yapın**:
   ```bash
   chmod +x s.sh
   ```

3. **Scripti test edin**:
   ```bash
   ./s.sh --help
   ./s.sh --list
   ```

4. **Debug modunu etkinleştirin** (geliştirme için):
   ```bash
   # s.sh'nin en üstüne ekleyin
   set -x  # debug için
   ```

## Proje Yapısı

```
portkiller/
├── s.sh              # Ana script
├── README.md         # Kullanıcı dokümantasyonu
├── CHANGELOG.md      # Versiyon geçmişi
├── INSTALL.md        # Kurulum rehberi
├── LICENSE           # MIT Lisansı
├── CONTRIBUTING.md   # Bu dosya
└── .gitignore        # Git ignore kuralları
```

## Commit Mesajları

Net, açıklayıcı commit mesajları yazın:

```
UDP port filtreleme desteği ekle

- UDP portlarını filtrelemek için --udp bayrağı eklendi
- İşlem toplama UDP'yi içerecek şekilde değiştirildi
- Yardım metni güncellendi
- Test durumları eklendi
```

## İnceleme Süreci

1. Tüm PR'lar maintainer'lar tarafından incelenecek
2. Geri bildirimleri ve istenen değişiklikleri ele alın
3. Tüm testlerin geçtiğinden emin olun
4. Birleştirmeden önce maintainer onayı gerekir

## Katkıda Bulunulabilecek Alanlar

### Kod
- Hata düzeltmeleri
- Performans iyileştirmeleri
- Yeni özellikler
- Refactoring

### Dokümantasyon
- README'yi iyileştirme
- Örnek ekleme
- Çeviri (gerekirse)
- Eğitimler

### Test Etme
- Test durumları
- Edge case yönetimi
- Uyumluluk testi

### Kullanıcı Deneyimi
- Daha iyi hata mesajları
- Geliştirilmiş UI/UX
- Daha bilgilendirici çıktı
- Daha iyi yardım metni

## Hızlı Katkı Fikirleri

- [ ] İşlem ağaçlarını kapatma desteği ekle
- [ ] JSON/CSV'ye aktarma ekle
- [ ] Hata mesajlarını iyileştir
- [ ] Daha fazla örnek yapılandırma ekle
- [ ] README'yi başka dillere çevir
- [ ] CI/CD pipeline'ları ekle
- [ ] Performans optimizasyonları
- [ ] Birim testleri ekle

## Sorularınız mı var?

Katkıda bulunma hakkında sorularınız varsa:

1. Mevcut issue'ları ve PR'ları kontrol edin
2. Kodu ve dokümantasyonu gözden geçirin
3. Sorunuzla bir issue açın
4. Maintainer'lar ile iletişime geçin

## Tanınma

Katkıda bulunanlar şunlardan yararlanacaktır:
- contributors.md'de listelenecek (oluşturulduğunda)
- Release notlarında kredilendirilecek
- Proje iletişimlerinde teşekkür edilecek

PortKiller'a katkıda bulunduğunuz için teşekkürler! 🎉

