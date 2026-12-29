# Kimlik doğrulama ve oturum

PROMPT-13 v1.0 — Oturum açma ve kapatma, tek seferlik eşzamanlı token yenileme, izinli rotalar ve hesap değişiminde veri ayrımı uygulandı. Uygulama başlatıldığında giriş ekranı açılır.

Aşağıdaki kabul ölçütleri ilk tasarımı da kapsar. Güncel sonuçlar için [matrise](../traceability-matrix.md) bak.

## Amaç ve kapsam
Kayıt → giriş → ana sayfa → çıkış; yanlış ve pasif kullanıcıda genel hata.

## Gereksinimler ve kabul
- **REQ-001**: Kullanıcı kayıt olabilir; normalize e-posta benzersiz ve varsayılan rol KIRACI olmalıdır.
  - Kural: BR-01, BR-17; Ekran: UI-02; Veri: users, roles, user_roles.
  - **TEST-001**: Geçerli kayıt 201; aynı e-posta (büyük/küçük harf farkıyla) 409; role=ADMIN girdisi 400; kısa parola 400.
- **REQ-002**: Giriş, token yenileme ve çıkış güvenli olmalı; oturum sona erdiğinde giriş ekranına dönülmeli.
  - Kural: BR-17; Ekran: UI-01, UI-13; Veri: users, user_roles, role_permissions, refresh_tokens.
  - **TEST-002**: Doğru parola giriş 200; yanlış parola 401; refresh rotasyonu, eski token 401; logout sonrası refresh 401; eşzamanlı refresh tek başarı.
- **REQ-021**: Korumalı API endpointleri permission ve kaynak sahipliği kontrolü yapar, mobil rota koruması backend ile tutarlıdır.
  - Kural: BR-02, BR-12, BR-15, BR-17; Ekran: UI-01, UI-03, UI-22, UI-23; Veri: users, roles, permissions, user_roles, role_permissions.
  - **TEST-021**: Token yok 401; yanlış permission 403; diğer kullanıcının kaydı 404; role bağlı deep link güvenli yönlenir.

## API ve veri erişimi
/auth/*, /me (session). Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
Misafir kayıt/giriş; aktif oturum logout; backend permission denetimi; güvenli token storage. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
auth, user, role; ortak Security yapılandırması. DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
