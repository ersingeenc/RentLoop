# RentLoop UI Yenilemesi

## Tasarım yönü

RentLoop, açık hava ekipman paylaşımı ve komşular arası kiralama deneyimini sıcak, güvenilir ve düzenli bir görsel dille sunar. Orman yeşili, adaçayı, kum ve kırık beyaz paleti; çadır/halka amblemli marka işareti ve düşük kontrastlı arka plan desenleri tüm ekranlarda ortak kullanılır.

## Ekran bileşenleri

- Uygulama genelinde başlık hiyerarşisi, kart köşeleri, boşluklar, form alanları ve gezinme çubuğu tema üzerinden yönetilir.
- `PageIntro`, `SectionHeading` ve `BrandPill` tekrar kullanılabilir başlık ve durum bileşenleridir.
- İlan görselleri kartlarda ve detay ekranında daha geniş alan kaplar; konum ve günlük ücret hiyerarşik biçimde gösterilir.
- Profil kartı marka amblemi ve koyu yeşil geçiş kullanır.
- Yükleniyor, hata ve boş durumları mevcut backend akışlarını korur.

## Uygulama kapsamı

Tema değişiklikleri: `mobile/lib/core/theme/app_theme.dart`.
Paylaşılan bileşenler: `mobile/lib/widgets/common.dart`.
Ekran iyileştirmeleri: ana sayfa, arama, kategori/ilan listesi, ilan detayı, favoriler, kiralamalar, profil ve bildirimler.
Marka işareti, duvar kâğıdı ve fotoğraf varlıkları: `mobile/lib/widgets/brand/` ve `mobile/assets/images/`.

Bu yenileme veri modeli, API uç noktaları, kullanıcı rolleri veya rezervasyon kurallarını değiştirmez.

## Ürün iletişim bilgileri

Ürün detay API yanıtı, ilanın sahibi için kayıtlı telefon numarasını ve ilanın bağlı olduğu adres satırını döndürür. Ürün ekranı sahibi, telefon ve açık adresi gösterir; kayıtlı telefon boşsa “Belirtilmemiş” yazar. Ana ekranda kullanıcıya yönelik backend bağlantı durumu kartı kaldırılmıştır.
