# Yönetici ve moderasyon özetleri

Durum: Tasarım (v0.1).

## Amaç ve kapsam
Sayılar gerçek DB’den, sözleşme toplamı tahsilat olarak adlandırılmaz; ilan gizlenince keşifte yok.

## Gereksinimler ve kabul
- **REQ-020**: Admin gerçek veriden durum dağılımı ve sözleşme tutarını görebilir; moderator ilan denetimi yapar.
  - Kural: BR-14, BR-18; Ekran: UI-21, UI-23; Veri: users, products, reservations, disputes.
  - **TEST-020**: Bilinen test verisine göre sayılar doğru; kiracı dashboard 403; moderatör ilanı gizler, keşifte yok.

## API ve veri erişimi
/admin/dashboard, /moderation/products/*. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
ADMIN rapor; MODERATOR/ADMIN ilan denetimi. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
product-management, reservation, dispute, user-management. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
