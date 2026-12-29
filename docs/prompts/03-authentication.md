# PROMPT-03 — Kimlik doğrulama ve erişim temeli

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
- [Modül authentication](../modules/authentication.md)

### Görev
Kayıt/login/refresh/logout, BCrypt, access JWT ve hash refresh rotasyonu; Security filter, permission check, aktif user doğrulaması, common error DTO, güvenli Flutter token deposu, 401 tek refresh ve protected routes. UI-01, UI-02, UI-13 temelini bağla.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-001: Kullanıcı kayıt olabilir; normalize e-posta benzersiz ve varsayılan rol KIRACI olmalıdır. (BR-01, BR-17); ekran: UI-02; veri: users, roles, user_roles; kabul: Geçerli kayıt 201; aynı e-posta (büyük/küçük harf farkıyla) 409; role=ADMIN girdisi 400; kısa parola 400.
- REQ-002: Giriş, token yenileme ve çıkış güvenli olmalı; oturum sona erdiğinde giriş ekranına dönülmeli. (BR-17); ekran: UI-01, UI-13; veri: users, user_roles, role_permissions, refresh_tokens; kabul: Doğru parola giriş 200; yanlış parola 401; refresh rotasyonu, eski token 401; logout sonrası refresh 401; eşzamanlı refresh tek başarı.
- REQ-021: Korumalı API endpointleri permission ve kaynak sahipliği kontrolü yapar, mobil rota koruması backend ile tutarlıdır. (BR-02, BR-12, BR-15, BR-17); ekran: UI-01, UI-03, UI-22, UI-23; veri: users, roles, permissions, user_roles, role_permissions; kabul: Token yok 401; yanlış permission 403; diğer kullanıcının kaydı 404; role bağlı deep link güvenli yönlenir.

### Sınırlar ve standartlar
İlgili modül harici kodu gereksiz değiştirme. Backend controller/service/repository/entity/DTO; Flutter screen/provider/repository/API service; DTO validasyonu, rol & sahiplik kontrolü, transaction, 400/401/403/404/409 error handling. Şifre ve gizli değerler repoya eklenmez. UI'da loading/error/empty ve retry gerektiği yerde. API için 08'deki endpoint/DTO'lara sadık kal. Belirsiz gereksinimi uydurma; gerekli değişiklikleri gerekçe ve doküman güncellemesi ile belirt.

### Tamamlandığında
TEST-001, TEST-002, TEST-021. Yetkisiz token/permission ve eski refresh reddedilmeli; güvenlik testlerini kaydet.
1. Değişen/oluşturulan dosyaları ve ilgili REQ kodlarını listele.
2. Test komutları ve gerçek sonuçlarını yaz; çalıştırılamadıysa nedenini ve kalan adımı belirt.
3. İlgili doküman değişikliklerini, traceability-matrix.md ve development-log.md'de prompt sürümü, test ve gerçek commit ile güncelle. Commit yoksa bekliyor olarak işaretle.
4. Kod üretildiğini veya testlerin geçtiğini ancak gerçekten gerçekleştiyse bildir.
