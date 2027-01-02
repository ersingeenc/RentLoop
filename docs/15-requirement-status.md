# RentLoop Ödev Gereksinimleri Durum Tablosu

| Gereksinim | Durum | Kanıt / kalan iş |
|---|---|---|
| Flutter ve Dart | Karşılanıyor | Flutter uygulaması ve katmanlı `lib/` yapısı mevcut. |
| Android/iOS platformu | Android hedefi karşılanıyor | Kullanıcı Android API 37 emülatöründe uygulamanın açıldığını bildirdi. Güncel tasarım paketi sonrası tekrar çalıştırılmalı. |
| En az 15 tablo/koleksiyon | Sayı karşılanıyor | PDD geliştirme günlüğü V2 migration'ında 20 tablo olduğunu kaydediyor; kullanıcı pgAdmin'de tabloları gördüğünü doğruladı. Yerel migration dosyası teslim edilen çalışma kopyasında yok, kesin alan/constraint denetimi o dosyayla yapılmalı. |
| En az 15 ekran | Karşılanıyor | Kodda 19 ayrı ekran widget'ı görülebiliyor (kayıt/giriş, keşfet, arama, ürün liste/detay/oluşturma, favoriler, kiralamalar, rezervasyon detay/oluşturma, müsaitlik, profil/düzenleme, adres/liste-formu, bildirim, admin kategori/kullanıcı). |
| Online backend ve merkezi veri | Yerel geliştirme karşılanıyor; canlı dağıtım bekliyor | Spring Boot + PostgreSQL ve emülatör bağlantısı kullanıcı tarafından doğrulandı. Render'a HTTPS dağıtımı yapılmadı. |
| Authentication/authorization | Karşılanıyor | Kayıt/giriş/oturum ve backend tarafı permission/sahiplik kuralları uygulanmış. |
| Çoklu rol | Karşılanıyor | KIRACI, URUN_SAHIBI, ADMIN, MODERATOR rolleri ve yönetim akışları tanımlı. |
| Temel CRUD | Kısmi | Kategori ve adres yönetiminde create/read/delete; profil update; ilan create/read mevcut. İlan update/delete ekran ve API'si görünmüyor. |
| Loading/error/empty state | Karşılanıyor | Ortak UI bileşenleri ve ekranlarda retry/empty halleri var. |
| Responsive doğrulama | Bekliyor | Dar Android emülatörde ve daha geniş viewport'ta taşma kontrolü/test kaydı eklenmeli. |
| PDD dokümantasyonu | Büyük ölçüde var; senkron denetimi bekliyor | Gereksinim, iş kuralı, API, modül, prompt ve geliştirme günlüğü belgeleri oluşturulmuş. Kod ile güncel sade kapsam eşleştirilmeli. |
| Testler | Plan mevcut; otomatik çalışma sonucu yok | Temel kapsam kabul senaryoları `09-testing-strategy.md` içinde. Test komutları kullanıcının tam projesinde çalıştırılıp sonuç kaydedilmeli. |

## Bilinçli kapsam dışı örnekler

Ayarlar ve raporlama ekranları duyurudaki örneklerdir; 15 ekran şartı değildir. RentLoop'un sadeleştirilmiş tesliminde QR teslim, değerlendirme ve uyuşmazlık akışları kullanılmıyor. İlk veritabanı tasarımında yer alan bu tablolar, uygulama akışında kullanılmayan veri yapıları olarak not edilmelidir.

## Kapanış sırası

1. Gerçek V2 migration ile 20 tablo ve kolon/ilişkileri karşılaştır.
2. İlan update/delete ihtiyacını temel CRUD kapsamında tamamla veya kapsam kararını PDD dokümanında açıkça kaydet.
3. Kullanıcının Windows ortamında backend ve Flutter testlerini/analizini çalıştırıp gerçek sonucu günlüğe ekle.
4. Render'da backend + PostgreSQL kur; ücretsiz servisin kalıcılık ve uyku kısıtları için görsel depolama seçimini yap.
5. Render HTTPS adresi ile Android emülatörde uçtan uca demo akışını doğrula.
