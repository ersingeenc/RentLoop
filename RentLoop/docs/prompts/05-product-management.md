# PROMPT-05 — Kategori, ilan, fotoğraf, arama, favori

Sürüm: 0.1 | Durum: Hazırlandı, geliştirme için henüz kullanılmadı.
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
Katalog API/DTO, ilan draft/publish/archive, owner guards, kalıcı görsel storage, boyut/içerik validasyonu, arama ve filtre, sayfalama, favori idempotency. Kategori yönetimi UI-21 bölümünde. UI-03–06 ve UI-14–16. Tarih filtreleri migration edilmiş rezervasyon/blok tablosuyla sorgulanır.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-005: Admin kategorileri oluşturur, düzenler, pasifleştirir; ilan sahibi aktif kategoriden seçer. (BR-16); ekran: UI-15, UI-16, UI-21; veri: categories, products; kabul: Admin kategori oluşturur; pasif kategori ilanda reddedilir; bağlı aktif ilanla kategori pasifleştirme 409.
- REQ-006: Sahip kendi draft ilanını oluşturur, görsel ekleyerek yayınlar, fiyat/metin günceller, arşivler. (BR-03, BR-04, BR-14, BR-20); ekran: UI-14, UI-15, UI-16; veri: products, addresses, categories; kabul: Geçerli draft→ACTIVE; başka sahibin ilanı 404; negatif fiyat 400; açık kiralamalı ilan arşiv 409.
- REQ-007: Ürün başına 1–5 geçerli görsel yayımlanır, backend kalıcı depoda saklar. (BR-16); ekran: UI-05, UI-15, UI-16; veri: product_images, products; kabul: Geçerli PNG yüklenir; altıncı/yanlış MIME reddedilir; >5MB 413; aktif ilanda son görsel silinemez; restart sonrası görsel erişilir.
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
