# QR teslimat ve iade

Durum: Tasarım (v0.1).

## Amaç ve kapsam
QR süresi, tek kullanım, yeniden üretim ve kameradan okuma; APPROVED→IN_USE→COMPLETED.

## Gereksinimler ve kabul
- **REQ-014**: Kiracı rezervasyon ve işlem türüne özel 5 dk QR üretir; sahibi okutabilir, teslim durumuna geçilir.
  - Kural: BR-08, BR-09; Ekran: UI-10, UI-09; Veri: handovers, reservations, reservation_status_history.
  - **TEST-014**: Doğru token başlama gününde IN_USE; süresi dolmuş/yanlış rol/yanlış tür/replay reddedilir; yeniden üret eskiyi iptal eder.
- **REQ-015**: İade QR onayı kiralamayı tamamlar; aynı token en fazla bir kez tüketilir.
  - Kural: BR-08, BR-09; Ekran: UI-10, UI-09; Veri: handovers, reservations, reservation_status_history.
  - **TEST-015**: RETURN yalnız IN_USE; eşzamanlı iki onay tek başarı; RETURNED+COMPLETED geçmişi; başarısız doğrulamada durum değişmez.

## API ve veri erişimi
/reservations/{id}/handover/{issue|confirm}. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
Kiracı token üretir; sahip tarar, işlem ve taraf doğrulanır. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
reservation, notification. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
