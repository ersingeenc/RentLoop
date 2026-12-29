# Rol ve yetki yönetimi

PROMPT-13 v1.0 — İlk başarılı ilan sahip rolünü otomatik ekler. Yönetici kullanıcı arayabilir ve diğer aktif hesapların yönetim rollerini değiştirebilir. İzin eşleştirmeleri V2 ile yönetilir. Mobil uygulamada izin matrisi düzenleme kapsam dışıdır.

Aşağıdaki kabul ölçütleri ilk tasarımı da kapsar. Güncel sonuçlar için [matrise](../traceability-matrix.md) bak.

## Amaç ve kapsam
Rol aktifleştirme, admin rol matrisi, son admin ve pasif hesap koruması.

## Gereksinimler ve kabul
- **REQ-004**: KIRACI ürün sahibi rolünü etkinleştirebilir; yönetim rolleri ve permission merkezi admin kontrolüyle atanır.
  - Kural: BR-02, BR-14, BR-17; Ekran: UI-12, UI-22; Veri: users, roles, permissions, user_roles, role_permissions.
  - **TEST-004**: Sahip rolü etkinleşir, kiracı rolü korunur; KIRACI admin atayamaz (403); son admin korunur; rol kaldırınca ilgili eski JWT isteği reddedilir.

## API ve veri erişimi
POST /owner/products, GET /admin/users ve PUT /admin/users/{id}/roles kullanılır. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
KIRACI kendi sahip rolünü etkinleştirebilir; ADMIN diğer rol ve permission değişikliklerini yönetir. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
authentication, user-management. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
