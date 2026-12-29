# PROMPT-04 — Profil, adres ve rol yönetimi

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
- [Modül user-management](../modules/user-management.md)
- [Modül role-management](../modules/role-management.md)

### Görev
Profil ve adres API/ekranları, ürün sahibi rol aktivasyonu, admin kullanıcı/rol/permission yönetimi. Admin kritik izinleri ve son aktif admin korunumu; diğer kullanıcının adresi erişilemez. UI-12, UI-22.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-003: Kullanıcı kendi profilini ve adreslerini yönetebilir; tam adres gizliliği korunur. (BR-15, BR-20); ekran: UI-12; veri: users, addresses; kabul: Profil düzenlenir; başka kullanıcının adresi 404; onay öncesi tam adres yok; bağlı açık rezervasyon adresi pasifleştirme 409.
- REQ-004: KIRACI ürün sahibi rolünü etkinleştirebilir; yönetim rolleri ve permission merkezi admin kontrolüyle atanır. (BR-02, BR-14, BR-17); ekran: UI-12, UI-22; veri: users, roles, permissions, user_roles, role_permissions; kabul: Sahip rolü etkinleşir, kiracı rolü korunur; KIRACI admin atayamaz (403); son admin korunur; rol kaldırınca ilgili eski JWT isteği reddedilir.

### Sınırlar ve standartlar
İlgili modül harici kodu gereksiz değiştirme. Backend controller/service/repository/entity/DTO; Flutter screen/provider/repository/API service; DTO validasyonu, rol & sahiplik kontrolü, transaction, 400/401/403/404/409 error handling. Şifre ve gizli değerler repoya eklenmez. UI'da loading/error/empty ve retry gerektiği yerde. API için 08'deki endpoint/DTO'lara sadık kal. Belirsiz gereksinimi uydurma; gerekli değişiklikleri gerekçe ve doküman güncellemesi ile belirt.

### Tamamlandığında
TEST-003, TEST-004; UI role değişiminden sonra menüyü güncelle.
1. Değişen/oluşturulan dosyaları ve ilgili REQ kodlarını listele.
2. Test komutları ve gerçek sonuçlarını yaz; çalıştırılamadıysa nedenini ve kalan adımı belirt.
3. İlgili doküman değişikliklerini, traceability-matrix.md ve development-log.md'de prompt sürümü, test ve gerçek commit ile güncelle. Commit yoksa bekliyor olarak işaretle.
4. Kod üretildiğini veya testlerin geçtiğini ancak gerçekten gerçekleştiyse bildir.
