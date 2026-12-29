# 01 — Proje kapsamı

## Problem
Günlük hayatta kısa süre ihtiyaç duyulan matkap, kamera, kamp malzemesi gibi ürünleri satın almak maliyetli olabilir; sahip olunan eşyanın kullanılmadığı dönemler de verimsizdir. İlan, müsaitlik, kiralama ve teslimat süreçlerinin tek noktadan yönetilmesi amaçlanır.

## Hedef
İki taraflı, çevrim içi çalışan bir mobil kiralama platformu. Kiracı ürünü bulur, tarih seçip talep oluşturur; ürün sahibi onaylar, teslim ve iadeyi QR ile doğrular. Taraflar işlem geçmişini görür, tamamlanan kiralamayı değerlendirir; sorunları moderatör inceler.

## Aktörler
- KIRACI: ürün arar, talep oluşturur, rezervasyonlarını takip eder.
- URUN_SAHIBI: ilan ve müsaitlik yönetir, gelen talepleri yönetir ve QR doğrular. KIRACI ile aynı hesapta bulunabilir.
- MODERATOR: ilanları ve uyuşmazlıkları denetler.
- ADMIN: kullanıcı, rol, yetki ve kategori yönetimi; özet raporlar.

## MVP kapsamı
Hesap, rol, ilan ve görsel, kategori, adres, arama, favori, müsaitlik, rezervasyon, QR teslim/iade, değerlendirme, hasar, uyuşmazlık, bildirim ve yönetici raporları. Fiziksel elden teslim; ilanlarda günlük ücret TL cinsinden gösterilir.

## Kapsam dışı
Gerçek ödeme tahsilatı, depozito, banka/kredi kartı, kargo, sigorta, gerçek zamanlı genel sohbet, GPS haritaları, push bildirimi ve iOS mağaza yayını. Bildirimler uygulama içi; uyuşmazlık mesajları yalnızca ilgili dosya için.

## Başarı ölçütleri
- 20 gerçek PostgreSQL tablosu ve ilişkili iş akışları.
- 23 ayrı Flutter ekranı; yükleniyor/hata/boş durumları ve navigasyon.
- Android cihaz/emülatör; HTTPS ile uzak backend; gerçek CRUD.
- Dört rol; backend'de rol, permission ve kaynak sahipliği.
- İlan, rezervasyon, teslimat, iade, değerlendirme ve uyuşmazlık akışının iki farklı hesapla uçtan uca gösterilmesi.
- Gereksinim → prompt → kod → test → commit izlenebilirliğinin güncel tutulması.

## Tasarım kararları (v0.1)
Android öncelikli; Java 21 ve modüler monolit; günlük kiralama, tarih aralığı bitiş hariç; ürün başına tek fiziksel ekipman; ürün sahibi rolü başlangıçta kendisi etkinleştirebilir, yönetici rolleri asla kendi kendine alınamaz; ürün görselleri backend aracılığıyla erişilen kalıcı depoda; ödeme yok. Bunlar ilk tasarım önerileridir, Aşama 2 öncesi kullanıcı tarafından gözden geçirilecek.
