# PROMPT-11 — Admin dashboard ve ilan moderasyonu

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
- [Modül reporting](../modules/reporting.md)

### Görev
DB kaynaklı kullanıcı/ilan/rezervasyon/dosya özetleri, sözleşme tutarı. UI-21 dashboard, UI-23 ilan kontrolü. Moderatör/ADMIN HIDDEN ve uygun ACTIVE dönüşü; permission kontrolü.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-020: Admin gerçek veriden durum dağılımı ve sözleşme tutarını görebilir; moderator ilan denetimi yapar. (BR-14, BR-18); ekran: UI-21, UI-23; veri: users, products, reservations, disputes; kabul: Bilinen test verisine göre sayılar doğru; kiracı dashboard 403; moderatör ilanı gizler, keşifte yok.

### Sınırlar ve standartlar
İlgili modül harici kodu gereksiz değiştirme. Backend controller/service/repository/entity/DTO; Flutter screen/provider/repository/API service; DTO validasyonu, rol & sahiplik kontrolü, transaction, 400/401/403/404/409 error handling. Şifre ve gizli değerler repoya eklenmez. UI'da loading/error/empty ve retry gerektiği yerde. API için 08'deki endpoint/DTO'lara sadık kal. Belirsiz gereksinimi uydurma; gerekli değişiklikleri gerekçe ve doküman güncellemesi ile belirt.

### Tamamlandığında
TEST-020; bilinen test verisiyle sayılar, KIRACI 403, gizlenen ilan keşifte yok.
1. Değişen/oluşturulan dosyaları ve ilgili REQ kodlarını listele.
2. Test komutları ve gerçek sonuçlarını yaz; çalıştırılamadıysa nedenini ve kalan adımı belirt.
3. İlgili doküman değişikliklerini, traceability-matrix.md ve development-log.md'de prompt sürümü, test ve gerçek commit ile güncelle. Commit yoksa bekliyor olarak işaretle.
4. Kod üretildiğini veya testlerin geçtiğini ancak gerçekten gerçekleştiyse bildir.
