# Değerlendirme

Durum: Tasarım (v0.1).

## Amaç ve kapsam
1–5 puan; public review summary; tek değerlendirme.

## Gereksinimler ve kabul
- **REQ-016**: Tamamlanan kiralamanın her tarafı karşı tarafı bir kez değerlendirir; puan 1–5.
  - Kural: BR-10; Ekran: UI-11, UI-05; Veri: reviews, reservations, users.
  - **TEST-016**: COMPLETED review 201; ikinci review 409; puan 6 reddedilir; taraf olmayan 404; public yorumda rezervasyon detayı yok.

## API ve veri erişimi
/reservations/{id}/reviews, /users/{id}/reviews. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
Kiralamanın tarafları tamamlandıktan sonra karşı tarafa bir kez puan verir. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
reservation, user-management. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
