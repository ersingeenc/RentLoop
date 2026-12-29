# PROMPT-05 — Kategori, ilan, fotoğraf, arama, favori

Sürüm: 0.3 | Durum: Fotoğraflı ilan ve temel favori akışı için güncellendi.
Değişiklik notu: v0.1 temel ilan formunu, v0.2 JPG/PNG yükleme ve gösterimini kapsıyordu; v0.3 kullanıcıya özel favori ekleme, listeleme ve çıkarma işlemlerini ekler.
Ön koşul: Önceki prompt'ların ilgili bağımlılıkları gözden geçirilmiş ve başarılı test sonuçları kaydedilmiş olmalı. PROMPT-01 için gereksinim temeli onaylanmalı. PROMPT-02, ürün/rezervasyon ve auth modüllerinin veri modelini temel alır.

## Yapay zekâya verilecek prompt

RentLoop'un mevcut repo yapısını ve kök AGENTS.md'yi incele. Aşağıdaki dokümanları kod yazmadan önce oku:
- [Proje kapsamı](../01-project-overview.md)
- [Gereksinimler](../02-functional-requirements.md)
- [Mimari](../03-technical-architecture.md)
- [Veri tasarımı](../04-database-design.md)
- [UI/UX](../05-ui-ux-guidelines.md)
- [Auth ve permission](../06-authentication-authorization.md)
- [İş kuralları](../07-business-rules.md)
- [API sözleşmesi](../08-api-design.md)
- [Test stratejisi](../09-testing-strategy.md)
- [Dağıtım](../10-deployment.md)
- [Modül product-management](../modules/product-management.md)

### Görev
Katalog API/DTO, JPG/PNG fotoğraflı ilan oluşturma, backend kalıcı fotoğraf depolama ve owner guards, arama ve sayfalama. Fotoğraf boyutu en fazla 5 MB; aktif ilanda en az bir fotoğraf olmalı. Ürün detayından favori ekleme/çıkarma ve kullanıcının kendi favori listesini gösterme bu sürüm kapsamındadır. İlan düzenleme/arşiv ve fiyat/tarih filtreleri kapsam dışıdır. Kategori yönetimi UI-21 bölümünde. UI-03–06 ve UI-15.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-005: Admin kategorileri oluşturur, düzenler, pasifleştirir; ilan sahibi aktif kategoriden seçer. (BR-16); ekran: UI-15, UI-16, UI-21; veri: categories, products; kabul: Admin kategori oluşturur; pasif kategori ilanda reddedilir; bağlı aktif ilanla kategori pasifleştirme 409.
- REQ-006: Kullanıcı fotoğraflı ilan oluşturup yayınlar. İlk ilanında URUN_SAHIBI rolü etkinleşir. (BR-02, BR-03, BR-04, BR-15, BR-16, BR-20); ekran: UI-15; veri: products, addresses, categories, product_images, user_roles; kabul: İlan ACTIVE oluşturulur ve fotoğrafıyla keşfette görünür; geçersiz kategori/fiyat/fotoğraf reddedilir; tam adres keşif API'sinden dönmez.
- REQ-007: JPG/PNG fotoğrafı backend kalıcı depoda saklanır. (BR-16); ekran: UI-05, UI-15, UI-16; veri: product_images, products; kabul: 5 MB üzeri, bozuk veya desteklenmeyen dosya reddedilir; restart sonrası fotoğraf erişilir.
- REQ-008: Keşfet/arama aktif ilanları sayfalı listeler; kategori, şehir, fiyat ve tarih filtreleri uygulanabilir. (BR-03, BR-05, BR-06, BR-15); ekran: UI-03, UI-04, UI-05; veri: products, categories, product_images, availability_blocks, reservations; kabul: Aktif ilan bulunur, HIDDEN görünmez; kombinasyon filtreleri uygulanır; boş sonuç ve API hata durumları; tam adres sızmaz.
- REQ-009: Kullanıcı favoriye ekler, listeler ve çıkarır. (BR-16); ekran: UI-05, UI-06; veri: favorites, products; kabul: Aynı ürün iki kez eklenince tek kayıt; sadece kendi favorileri; çıkarınca listede görünmez.

### Sınırlar ve standartlar
İlgili modül harici kodu gereksiz değiştirme. Backend controller/service/repository/entity/DTO; Flutter screen/provider/repository/API service; DTO validasyonu, rol & sahiplik kontrolü, transaction, 400/401/403/404/409 error handling. Şifre ve gizli değerler repoya eklenmez. UI'da loading/error/empty ve retry gerektiği yerde. API için 08'deki endpoint/DTO'lara sadık kal. Belirsiz gereksinimi uydurma; gerekli değişiklikleri gerekçe ve doküman güncellemesi ile belirt.

### Tamamlandığında
TEST-005–009; mock değil DB ve görsellerden çalışmalı; başkasının ilanını değiştirme reddedilir.
1. Değişen/oluşturulan dosyaları ve ilgili REQ kodlarını listele.
2. Test komutları ve gerçek sonuçlarını yaz; çalıştırılamadıysa nedenini ve kalan adımı belirt.
3. İlgili doküman değişikliklerini, traceability-matrix.md ve development-log.md'de prompt sürümü, test ve gerçek commit ile güncelle. Commit yoksa bekliyor olarak işaretle.
4. Kod üretildiğini veya testlerin geçtiğini ancak gerçekten gerçekleştiyse bildir.
