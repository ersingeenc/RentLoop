# Uygulama içi bildirim

PROMPT-13 v1.0 — Yeni talep, onay, ret, iptal ve bekleyen talebin süresinin dolması veritabanına bildirim ekler. Uygulama içi liste, okunmadı filtresi, okundu işareti ve kiralama detayına geçiş uygulanır. Sayaç ekran açılışında ve yenilemede güncellenir. Cihaz bildirimi gönderilmez.

Aşağıdaki kabul ölçütleri ilk tasarımı da kapsar. Güncel sonuçlar için [matrise](../traceability-matrix.md) bak.

## Amaç ve kapsam
İlgili durum değişikliği aynı transaction ile bildirim yazar; deep link.

## Gereksinimler ve kabul
- **REQ-019**: İşlem değişiklikleri ilgili kullanıcıya uygulama içi bildirim oluşturur; okunma durumu yönetilir.
  - Kural: BR-13; Ekran: UI-20; Veri: notifications, reservations, disputes.
  - **TEST-019**: Onay/ret/teslim/iade/dosya değişiminde ilgili alıcıya bildirim; diğer alıcı erişimi 404; okundu işareti kalıcı.

## API ve veri erişimi
/me/notifications/*. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
Yalnız alıcı görüntüler ve okundu işaretler. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
reservation, handover, dispute. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
