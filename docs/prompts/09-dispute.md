# PROMPT-09 — Hasar ve uyuşmazlık yönetimi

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
- [Modül dispute](../modules/dispute.md)

### Görev
Hasar ve uyuşmazlık API, geçerli dönem, bir açık dosya, mesajlar, moderator claim ve resolve; hasar sonucu ayrıca güncellenir. Dispute audit yalnız okunur. UI-19, UI-23 dosya kısmı. Bildirim kaydı.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-017: Taraf hasar ve uyuşmazlık kaydı açar; yalnız izinli süre/durum, bir açık dosya. (BR-11, BR-12); ekran: UI-19; veri: damage_reports, disputes, reservations; kabul: Geçerli hasar ve dosya açılır; ikinci açık dosya 409; 7 gün sonrası 409; farklı rezervasyon damageReportId reddedilir.
- REQ-018: Moderatör dosyayı üstlenir ve gerekçeli çözüme ulaştırır; dosya mesajları erişim kurallarına tabidir. (BR-11, BR-12); ekran: UI-19, UI-23; veri: disputes, dispute_messages, damage_reports; kabul: Atanmamış moderatör çözemez; taraf ve atanmış moderatör mesaj yazabilir; kapanmış dosyaya yazma 409; çözüm hasar durumunu günceller.

### Sınırlar ve standartlar
İlgili modül harici kodu gereksiz değiştirme. Backend controller/service/repository/entity/DTO; Flutter screen/provider/repository/API service; DTO validasyonu, rol & sahiplik kontrolü, transaction, 400/401/403/404/409 error handling. Şifre ve gizli değerler repoya eklenmez. UI'da loading/error/empty ve retry gerektiği yerde. API için 08'deki endpoint/DTO'lara sadık kal. Belirsiz gereksinimi uydurma; gerekli değişiklikleri gerekçe ve doküman güncellemesi ile belirt.

### Tamamlandığında
TEST-017, TEST-018; atanmış olmayan moderator ve kapalı dosya denemeleri reddedilir.
1. Değişen/oluşturulan dosyaları ve ilgili REQ kodlarını listele.
2. Test komutları ve gerçek sonuçlarını yaz; çalıştırılamadıysa nedenini ve kalan adımı belirt.
3. İlgili doküman değişikliklerini, traceability-matrix.md ve development-log.md'de prompt sürümü, test ve gerçek commit ile güncelle. Commit yoksa bekliyor olarak işaretle.
4. Kod üretildiğini veya testlerin geçtiğini ancak gerçekten gerçekleştiyse bildir.
