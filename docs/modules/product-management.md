# İlan, kategori, görsel, keşif, favori

PROMPT-13 v1.0 — Fotoğraflı ilan, favori, kategori, kayıtlı adres seçimi, metin araması ve kiralama bağlantısı uygulandı.

## Amaç ve kapsam
Kategori ve aktif ilanları keşfetme, ürün detayı ve fotoğraflı ilan oluşturma. İlan düzenleme ve gelişmiş filtreleme ileri kapsamdadır.

## Gereksinimler ve kabul
- **REQ-005**: Admin kategorileri oluşturur, düzenler, pasifleştirir; ilan sahibi aktif kategoriden seçer.
  - Kural: BR-16; Ekran: UI-15, UI-16, UI-21; Veri: categories, products.
  - **TEST-005**: Admin kategori oluşturur; pasif kategori ilanda reddedilir; bağlı aktif ilanla kategori pasifleştirme 409.
- **REQ-006**: Oturumlu kullanıcı fotoğraflı ilan oluşturur; ilk ilanında URUN_SAHIBI rolü etkinleşir.
  - Kural: BR-02, BR-03, BR-04, BR-15, BR-16, BR-20; Ekran: UI-15; Veri: products, addresses, categories, product_images, user_roles.
  - **TEST-006**: Geçerli fotoğraflı ilan ACTIVE kaydedilir; geçersiz kategori/fiyat/fotoğraf reddedilir; tam adres keşif cevabında dönmez.
- **REQ-007**: JPG/PNG ilan fotoğrafı 5 MB sınırıyla backend'de saklanır.
  - Kural: BR-16; Ekran: UI-05, UI-15, UI-16; Veri: product_images, products.
  - **TEST-007**: Geçerli JPG/PNG erişilir; bozuk ve 5 MB üstü dosyalar reddedilir.
- **REQ-008**: Keşfet/arama aktif ilanları sayfalı listeler; kategori, şehir, fiyat ve tarih filtreleri uygulanabilir.
  - Kural: BR-03, BR-05, BR-06, BR-15; Ekran: UI-03, UI-04, UI-05; Veri: products, categories, product_images, availability_blocks, reservations.
  - **TEST-008**: Aktif ilan bulunur, HIDDEN görünmez; kombinasyon filtreleri uygulanır; boş sonuç ve API hata durumları; tam adres sızmaz.
- **REQ-009**: Kullanıcı ürün detayından favoriye ekler/çıkarır ve kendi favori listesini görüntüler.
  - Kural: BR-16; Ekran: UI-05, UI-06; Veri: favorites, products.
  - **TEST-009**: Aynı ürün iki kez eklenince tek kayıt; sadece kendi favorileri; çıkarınca listede görünmez.

## API ve veri erişimi
/products/*, /owner/products/*, /admin/categories/*, /me/favorites/*. Favoriler `GET /api/v1/me/favorites`, `PUT /api/v1/me/favorites/{productId}` ve `DELETE /api/v1/me/favorites/{productId}` ile kullanıcı kimliği access token'dan alınarak yönetilir. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
Sahip sadece kendi ilanı; admin kategori; oturumlu kullanıcı aktif ilanları okur; favori kendine ait. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
user-management, reservation (müsaitlik sorgusu), role-management. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
