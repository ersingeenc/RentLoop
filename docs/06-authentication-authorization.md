# 06 — Authentication & Authorization

## Temel sürümde erişim

Kayıt KIRACI rolünü verir. İlk başarılı ilan aynı işlemde URUN_SAHIBI ekler. Eski oturumun yetkilerini sunucu her istekte veritabanından okur. Mobilde profil yenileme veya yeniden giriş menüleri günceller. Hesap değişiminde önceki kullanıcının istekleri ve kişisel listeleri geçersizleşir.

İlk yönetici sunucuda, mevcut aktif bir hesap numarasıyla bir kez atanır. [Kurulum adımları](11-guncelleme.md) bu işlemi açıklar. Sonraki atamalarda yönetici yalnız başka bir aktif hesabın ADMIN ve MODERATOR rollerini değiştirebilir. Yönetim rolleri kiracı ve sahip rollerini silmez. Kendi yönetici yetkisini kaldırma engellenir. Moderasyon ekranları ilk tasarımda kalır.

## Kimlik doğrulama
- Kayıt: ad, email, password; normalized email unique; min 8, max 72 UTF-8 byte (BCrypt sınırı), parola mobilde saklanmaz. İstek role alanı kabul etmez.
- Giriş: Spring Security doğrular; BCrypt hash; aynı genel hata geçersiz e-posta/parola. Başarılı giriş: 15 dk access JWT, 7 gün refresh (rastgele opaque token, SHA-256 hash DB'de); süreler başlangıç önerisi.
- Access token subject=userId, exp/iat, jti; imza ve süre doğrulanır, güncel user status ve permission seti sunucuda yüklenir. Rol değişikliği eski token üzerinden ayrıcalık vermez.
- Refresh: token hash lookup, aktif kullanıcı ve süre denetimi, transaction ile eski token iptal ve yenisi oluşturma. Tek token için eşzamanlı refresh'te yalnız biri başarılı; Flutter tek refresh istek koordinasyonu.
- Logout: refresh iptal edilir ve cihaz tokenları silinir. Access token çalınmışsa kısa süre sonuna kadar geçerli olabilir; pasif hesap/rol güncelliği her istekte denetlenir. Bu MVP sınırı dokümante edilir.
- Flutter güvenli token deposu; API 401: bir kez refresh, başarısızsa login; 403: yetki mesajı, refresh yapılmaz. Access token header Authorization: Bearer.
- İlk ADMIN yalnız güvenli bootstrap ortam değişkeniyle yaratılır; genel kayıt ile ADMIN/MODERATOR alınamaz. Kimlik bilgileri kodda yok.

## Rol ve permission matrisi
Bir hesabın yetkileri sahip olduğu rollerin permission birleşimidir; '*kendisi/tarafı*' kuralları her zaman geçerli. ADMIN otomatik kiracı veya ürün sahibi olmaz; moderatör dosyayı üstlenmeden çözemez.

| Permission | KIRACI | URUN_SAHIBI | MODERATOR | ADMIN |
|---|---|---|---|---|
| PROFILE_SELF | ✓ | ✓ | ✓ | ✓ |
| OWNER_ACTIVATE | ✓ | ✓ | — | — |
| CATALOG_READ | ✓ | ✓ | ✓ | ✓ |
| FAVORITE_SELF | ✓ | ✓ | — | — |
| PRODUCT_OWN_WRITE | — | ✓ | — | — |
| RESERVATION_CREATE | ✓ | — | — | — |
| RESERVATION_PARTY_READ | ✓ | ✓ | — | — |
| RESERVATION_DECIDE | — | ✓ | — | — |
| RESERVATION_CANCEL | ✓ | ✓ | — | — |
| HANDOVER_ISSUE | ✓ | — | — | — |
| HANDOVER_CONFIRM | — | ✓ | — | — |
| REVIEW_PARTY | ✓ | ✓ | — | — |
| DISPUTE_PARTY | ✓ | ✓ | — | — |
| NOTIFICATION_SELF | ✓ | ✓ | ✓ | ✓ |
| DISPUTE_MODERATE | — | — | ✓ | — |
| DISPUTE_AUDIT | — | — | — | ✓ |
| PRODUCT_MODERATE | — | — | ✓ | ✓ |
| USER_ADMIN | — | — | — | ✓ |
| ROLE_ADMIN | — | — | — | ✓ |
| CATEGORY_ADMIN | — | — | — | ✓ |
| REPORT_READ | — | — | — | ✓ |
| ADDRESS_SELF | ✓ | ✓ | ✓ | ✓ |

Yönetilen rollerin permission atamaları merkezi tablolarda tutulur; kritik permission (USER_ADMIN, ROLE_ADMIN) sadece ADMIN rolüne, DISPUTE_MODERATE sadece MODERATOR'a, işlem türü için rol sınırı yine uygulanır. ROLE_ADMIN değişiminde son aktif admin, yönetim izinleri ve açık kiralamaların taraf rolleri korunur. Katalog permission'ları seed; yönetici matrisi düzenleyebilir ama güvenlik sınırlarını aşamaz.

## Uygulama
Her korumalı endpoint permission denetler. Service, userId'yi güvenlik bağlamından alır; request'teki ownerId/renterId gibi alanlarla kimlik belirlenmez. ID tahmin edilerek başka hesabın kaydı görülmemeli. Public endpoint yalnız register/login/refresh/logout (refresh doğrulaması) ve health (minimal). UI menü/rota kontrolü ek UX önlemidir; güvenlik sınırı değildir.

## CRUD özeti
Admin kullanıcı/rol/kategori yönetir; normal kullanıcı sadece kendi profil/adres/favori; sahip kendi ürün/görsel/blok; rezervasyon tarafı ilgili kaydı okur ve rolüne göre durum geçişi yapar. Moderatör sadece moderasyon kapsamındaki ilan/dosya verilerini kullanır. Kayıt geçmişi ve token tabloları doğrudan CRUD API açmaz. Yetkisiz erişime 401/403, sahiplik bilgisi sızmasını önlemek için belirli kaynaklar 404; bu seçim API'de tutarlı.
