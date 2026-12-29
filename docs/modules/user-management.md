# Profil ve adres yönetimi

PROMPT-13 v1.0 — Profilde ad ve isteğe bağlı telefon düzenlenir. Adresler oturuma özeldir. Etkin bir ilanın adresi kaldırılamaz. Açık bir kiralama varsa o adres değiştirilemez. Kayıtlı adres yeni ilanda seçilebilir.

Aşağıdaki kabul ölçütleri ilk tasarımı da kapsar. Güncel sonuçlar için [matrise](../traceability-matrix.md) bak.

## Amaç ve kapsam
Profil düzenle, adres oluştur/güncelle/pasifleştir; açık rezervasyon kısıtı.

## Gereksinimler ve kabul
- **REQ-003**: Kullanıcı kendi profilini ve adreslerini yönetebilir; tam adres gizliliği korunur.
  - Kural: BR-15, BR-20; Ekran: UI-12; Veri: users, addresses.
  - **TEST-003**: Profil düzenlenir; başka kullanıcının adresi 404; onay öncesi tam adres yok; bağlı açık rezervasyon adresi pasifleştirme 409.

## API ve veri erişimi
/me, /me/addresses/*. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
Kendi profil/adresi; e-posta salt okunur; kiralama tarafı adres görünürlüğü. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
auth, catalog, reservation. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
