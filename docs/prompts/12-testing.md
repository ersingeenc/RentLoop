# PROMPT-12 — Test, responsive kontrol, dağıtım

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


### Görev
Tüm testleri çalıştır; UI-01–23 navigation ve state kontrolü; iki cihaz/hesap E2E; Docker, Flyway, kalıcı görsel ve PostgreSQL, secret config, HTTPS, Android APK. Canlı sunucu sağlayıcısı ve erişim bilgisi yoksa deploy tamamlandı iddia etme; local smoke test ve kalan adımı kaydet. README ve izlenebilirliği güncelle.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-022: 23 ekranın tamamı gerçek API kullanır; loading/error/empty, responsive ve anlamlı navigasyon. (BR-03, BR-17); ekran: UI-01–UI-23; veri: ilgili 20 tablo; kabul: Android dar/geniş ekran testleri; boş liste gösterimi, ağ hatası ve tekrar dene; doğru rotaya geçiş.
- REQ-023: Uzak backend, PostgreSQL kalıcılığı, HTTPS ve Android çalışması uçtan uca gösterilir. (BR-17); ekran: UI-01–UI-23; veri: ilgili 20 tablo; kabul: İki cihaz farklı ağdan gerçek CRUD; restart sonrası veri/görsel kalıcı; Android APK ve HTTPS kontrolü.

### Sınırlar ve standartlar
İlgili modül harici kodu gereksiz değiştirme. Backend controller/service/repository/entity/DTO; Flutter screen/provider/repository/API service; DTO validasyonu, rol & sahiplik kontrolü, transaction, 400/401/403/404/409 error handling. Şifre ve gizli değerler repoya eklenmez. UI'da loading/error/empty ve retry gerektiği yerde. API için 08'deki endpoint/DTO'lara sadık kal. Belirsiz gereksinimi uydurma; gerekli değişiklikleri gerekçe ve doküman güncellemesi ile belirt.

### Tamamlandığında
TEST-001–024, TEST-NFR-001–006; gerçek sonuç/kanıt, çalıştırılamayanı açıkça belirt.
1. Değişen/oluşturulan dosyaları ve ilgili REQ kodlarını listele.
2. Test komutları ve gerçek sonuçlarını yaz; çalıştırılamadıysa nedenini ve kalan adımı belirt.
3. İlgili doküman değişikliklerini, traceability-matrix.md ve development-log.md'de prompt sürümü, test ve gerçek commit ile güncelle. Commit yoksa bekliyor olarak işaretle.
4. Kod üretildiğini veya testlerin geçtiğini ancak gerçekten gerçekleştiyse bildir.
