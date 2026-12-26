# İlan, kategori, görsel, keşif, favori

Durum: Tasarım (v0.1).

## Amaç ve kapsam
Draft→görsel→ACTIVE; arama, fiyat/kategori/tarih filtreleri; favori; arşiv kısıtı.

## Gereksinimler ve kabul
- **REQ-005**: Admin kategorileri oluşturur, düzenler, pasifleştirir; ilan sahibi aktif kategoriden seçer.
  - Kural: BR-16; Ekran: UI-15, UI-16, UI-21; Veri: categories, products.
  - **TEST-005**: Admin kategori oluşturur; pasif kategori ilanda reddedilir; bağlı aktif ilanla kategori pasifleştirme 409.
- **REQ-006**: Sahip kendi draft ilanını oluşturur, görsel ekleyerek yayınlar, fiyat/metin günceller, arşivler.
  - Kural: BR-03, BR-04, BR-14, BR-20; Ekran: UI-14, UI-15, UI-16; Veri: products, addresses, categories.
  - **TEST-006**: Geçerli draft→ACTIVE; başka sahibin ilanı 404; negatif fiyat 400; açık kiralamalı ilan arşiv 409.
- **REQ-007**: Ürün başına 1–5 geçerli görsel yayımlanır, backend kalıcı depoda saklar.
  - Kural: BR-16; Ekran: UI-05, UI-15, UI-16; Veri: product_images, products.
  - **TEST-007**: Geçerli PNG yüklenir; altıncı/yanlış MIME reddedilir; >5MB 413; aktif ilanda son görsel silinemez; restart sonrası görsel erişilir.
- **REQ-008**: Keşfet/arama aktif ilanları sayfalı listeler; kategori, şehir, fiyat ve tarih filtreleri uygulanabilir.
  - Kural: BR-03, BR-05, BR-06, BR-15; Ekran: UI-03, UI-04, UI-05; Veri: products, categories, product_images, availability_blocks, reservations.
  - **TEST-008**: Aktif ilan bulunur, HIDDEN görünmez; kombinasyon filtreleri uygulanır; boş sonuç ve API hata durumları; tam adres sızmaz.
- **REQ-009**: Kullanıcı favoriye ekler, listeler ve çıkarır.
  - Kural: BR-16; Ekran: UI-05, UI-06; Veri: favorites, products.
  - **TEST-009**: Aynı ürün iki kez eklenince tek kayıt; sadece kendi favorileri; çıkarınca listede görünmez.

## API ve veri erişimi
/products/*, /owner/products/*, /admin/categories/*, /me/favorites/*. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
Sahip sadece kendi ilanı; admin kategori; oturumlu kullanıcı aktif ilanları okur; favori kendine ait. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
user-management, reservation (müsaitlik sorgusu), role-management. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
