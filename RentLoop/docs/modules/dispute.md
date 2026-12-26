# Hasar ve uyuşmazlık

Durum: Tasarım (v0.1).

## Amaç ve kapsam
Hasar, uyuşmazlık, mesaj, üstlenme ve çözüm; kapalı dosya değişmez.

## Gereksinimler ve kabul
- **REQ-017**: Taraf hasar ve uyuşmazlık kaydı açar; yalnız izinli süre/durum, bir açık dosya.
  - Kural: BR-11, BR-12; Ekran: UI-19; Veri: damage_reports, disputes, reservations.
  - **TEST-017**: Geçerli hasar ve dosya açılır; ikinci açık dosya 409; 7 gün sonrası 409; farklı rezervasyon damageReportId reddedilir.
- **REQ-018**: Moderatör dosyayı üstlenir ve gerekçeli çözüme ulaştırır; dosya mesajları erişim kurallarına tabidir.
  - Kural: BR-11, BR-12; Ekran: UI-19, UI-23; Veri: disputes, dispute_messages, damage_reports.
  - **TEST-018**: Atanmamış moderatör çözemez; taraf ve atanmış moderatör mesaj yazabilir; kapanmış dosyaya yazma 409; çözüm hasar durumunu günceller.

## API ve veri erişimi
/reservations/{id}/damage-reports, /reservations/{id}/disputes, /disputes/*, /moderation/disputes/*. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
Taraflar kayıt açar; moderatör üstlenip çözer; admin denetler. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
reservation, notification, role-management. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
