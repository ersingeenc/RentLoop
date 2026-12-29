# 08 — REST API sözleşmesi

28.12.2026 güncellemesi • PROMPT-13 v1.0

Tablolarda “Plan” ile başlayan satırlar ileri kapsamı gösterir. Temel sürümde id ve para alanları JSON sayısıdır. Ürün, favori ve bildirimler sayfalıdır. Kullanıcı yönetimi 20 kişilik sayfalar döndürür. Kategoriler, adresler, rezervasyonlar ve bloklar doğrudan dizidir. İstek sınırlandırma ve uzak HTTPS kurulumu teslim aşamasında doğrulanmalıdır.

Base: /api/v1, HTTPS, JSON; görsel yükleme multipart/form-data. Tüm korumalı rotalar Bearer access token ister. Tarihler YYYY-MM-DD, zamanlar ISO-8601 UTC, para birimi TRY ve tutarlar 300.00. ID bigint JSON number (Flutter Android); listeler varsayılan page=0,size=20, max 100, stabil sort. Yetki detayı için 06, kurallar 07.

## Ortak yanıtlar
- 200 OK (okuma/güncelleme), 201 Created (oluşturma), 204 No Content (silme/iptal bildirimi gibi gövdesiz işlem).
- 400 doğrulama; 401 geçersiz oturum; 403 permission eksik; 404 kayıt yok veya kaynak sahipliğini gizle; 409 çatışma/durum; 413 fazla dosya; 415 geçersiz içerik; 429 tekrar limitine ulaşıldı; 500 genel sunucu hatası.
- Hata örneği: `{"code":"RESERVATION_CONFLICT","message":"Seçilen tarihler uygun değil.","fieldErrors":{},"requestId":"..."}`
- Liste: `{"items":[],"page":0,"size":20,"totalElements":0,"totalPages":0}`
- DTO'larda parola hash'i, token hash'i, özel adres ve gereksiz kişisel veri bulunmaz. ID ve kullanıcı ilişkileri sunucu kontrolünde. İsteklerde bilinmeyen güvenlik alanlarını reddet.
- Sensitive endpoint (login, refresh, QR issue/confirm) istek sınırlandırması; hata logları gizli veri içermez.

## Auth, kullanıcı ve rol
| Yöntem/rota | İstek | Başarılı yanıt / yetki |
|---|---|---|
| POST /auth/register | fullName,email,password | 201 UserSummary; açık |
| POST /auth/login | email,password | 200 AuthTokens; açık |
| POST /auth/refresh | refreshToken | 200 AuthTokens; geçerli refresh |
| POST /auth/logout | refreshToken | 204; oturum kendi tokenı; access süresi dolduysa geçerli refresh ile iptal edilebilir |
| GET /me | — | UserProfile; PROFILE_SELF |
| PATCH /me | fullName,phone | UserProfile; PROFILE_SELF |
| Plan · POST /me/owner-role | — | UserProfile; OWNER_ACTIVATE |
| GET/POST /me/addresses | label,city,district,addressLine (POST) | Address list/Address; ADDRESS_SELF |
| PATCH/DELETE /me/addresses/{id} | yukarıdaki alanlar (PATCH) | Address/204 (pasifleştir); sahip |
| GET /admin/users | q,page | items[{id,fullName,email,admin,moderator}], hasMore · USER_ADMIN |
| Plan · PATCH /admin/users/{id}/status | status | UserSummary; USER_ADMIN |
| Plan · GET /admin/roles | — | Role list; ROLE_ADMIN |
| Plan · GET /admin/permissions | — | Permission list; ROLE_ADMIN |
| PUT /admin/users/{id}/roles | admin,moderator (iki boolean zorunlu) | 204 · ROLE_ADMIN ve aktif yönetici, yalnız başka kullanıcı |
| Plan · PUT /admin/roles/{id}/permissions | permissionCodes[] | Role; ROLE_ADMIN, kritik sınırlar |

AuthTokens: accessToken,refreshToken,expiresIn, user(UserSummary). UserSummary: id,fullName,email,status,roles[],permissions[] (admin/self veya oturum için; ürün detayında yalnız public id ve isim). UserProfile ayrıca phone; Address: id,label,city,district,addressLine,active.

## Katalog ve müsaitlik
| Yöntem/rota | İstek | Yanıt / yetki |
|---|---|---|
| GET /categories | — | aktif kategori listesi; CATALOG_READ |
| GET /admin/categories | — | tüm kategoriler; CATEGORY_ADMIN |
| POST /admin/categories | name,description | 201 Category; CATEGORY_ADMIN |
| PATCH /admin/categories/{id} | name,description,active | Category; CATEGORY_ADMIN |
| DELETE /admin/categories/{id} | — | 204, pasifleştir; CATEGORY_ADMIN |
| GET /products | q,categoryId,page,size | Aktif ProductSummary sayfası; katalog okuma yetkisi |
| GET /products/{id} | — | Aktif ProductDetail; katalog okuma yetkisi; bulunamazsa 404 |
| GET /owner/products | page,size | kendi ProductSummary sayfası · PRODUCT_OWN_WRITE veya OWNER_ACTIVATE |
| POST /owner/products | multipart: categoryId,title,description,dailyPrice,city,district,addressLine,image,addressId? | 201 ProductDetail (ACTIVE); JPG/PNG, en fazla 5 MB; PRODUCT_OWN_WRITE veya ilk ilan için OWNER_ACTIVATE; ilk ilanda URUN_SAHIBI rolü atanır |
| Plan · PATCH /owner/products/{id} | categoryId,addressId,title,description,dailyPrice | ProductDetail; sahip |
| Plan · POST /owner/products/{id}/publish | — | ProductDetail ACTIVE; sahip, DRAFT |
| Plan · DELETE /owner/products/{id} | — | 204 (ARCHIVED); sahip |
| Plan · POST /owner/products/{id}/images | file,sortOrder | 201 Image; sahip |
| Plan · DELETE /owner/products/{id}/images/{imageId} | — | 204; sahip, ACTIVE'deki son görsel silinemez |
| GET /products/{id}/images/{imageId} | — | JPG/PNG stream; yalnız aktif ilan ve aktif teslim adresi |
| GET /products/{id}/availability | startDate,endDate | blockedRanges[{startDate,endDate}]; CATALOG_READ (özel taraf bilgisi yok) |
| GET /owner/products/{id}/blocks | — | Block list; sahip |
| POST /owner/products/{id}/blocks | startDate,endDate,reason | 201 Block; sahip |
| DELETE /owner/products/{id}/blocks/{blockId} | — | 204; sahip |
| GET /me/favorites | page,size | ProductSummary liste; FAVORITE_SELF |
| PUT /me/favorites/{productId} | — | 204 idempotent; FAVORITE_SELF |
| DELETE /me/favorites/{productId} | — | 204 idempotent; FAVORITE_SELF |
| Plan · GET /moderation/products | status,page,size | ProductSummary liste; PRODUCT_MODERATE |
| Plan · PATCH /moderation/products/{id}/status | status HIDDEN/ACTIVE | ProductDetail; PRODUCT_MODERATE (ACTIVE geri açma, kurallar yeniden doğrulanır) |

ProductSummary: id,title,dailyPrice,city,district,categoryId,status,ownerId,coverImageUrl. ProductDetail: summary + description,ownerDisplayName,images[{id,imageUrl,sortOrder}],favorite (current user), alanlar kök JSON nesnesindedir. İlan oluştururken addressId varsa sunucu o hesabın kayıtlı aktif adresini kullanır. Category: id,name,description,active. Block: id,startDate,endDate,reason (sahip).

## Rezervasyon, teslimat ve değerlendirme
| Yöntem/rota | İstek | Yanıt / yetki |
|---|---|---|
| POST /reservations | productId,startDate,endDate | 201 ReservationResponse PENDING; RESERVATION_CREATE |
| GET /me/reservations | — | Oturum sahibinin kiracı olduğu ReservationResponse listesi; RESERVATION_PARTY_READ |
| GET /owner/reservations | — | Oturum sahibinin ilanları için gelen ReservationResponse listesi · RESERVATION_DECIDE |
| GET /reservations/{id} | — | ReservationDetail; taraf |
| POST /reservations/{id}/approve | — | ReservationResponse; RESERVATION_DECIDE (sahip) |
| POST /reservations/{id}/reject | reason (gövde isteğe bağlı) | ReservationResponse; RESERVATION_DECIDE (sahip) |
| POST /reservations/{id}/cancel | reason (1–255 karakter) | ReservationResponse · RESERVATION_CANCEL (taraf) |
| Plan · POST /reservations/{id}/handover/issue | type PICKUP/RETURN | HandoverToken {token,type,expiresAt}; HANDOVER_ISSUE (kiracı) |
| Plan · POST /reservations/{id}/handover/confirm | type,token | ReservationDetail; HANDOVER_CONFIRM (sahip) |
| Plan · POST /reservations/{id}/reviews | rating,comment | 201 Review; REVIEW_PARTY, hedef sunucu belirler |
| Plan · GET /reservations/{id}/reviews | — | Review list; taraf |
| Plan · GET /users/{id}/reviews | page,size | herkese değil oturuma açık public ReviewSummary list; CATALOG_READ, özel rezervasyon detayları yok |

ReservationResponse (uygulanan temel akış): id,productId,productTitle,renterId,ownerId,startDate,endDate,dailyPrice,totalPrice,city,district,status. Listeler tam adres içermez. ReservationDetail yanıtı reservation, addressLine ve history[{fromStatus,toStatus,reason,createdAt}] alanlarından oluşur. Yalnız iki taraf erişir. APPROVED ve IN_USE dışındaki durumlarda addressLine null döner. Review: id,rating,comment,targetUserId,reviewerDisplayName,createdAt; public liste reservationId içermez.

## Hasar, uyuşmazlık, bildirim, rapor
| Yöntem/rota | İstek | Yanıt / yetki |
|---|---|---|
| Plan · POST /reservations/{id}/damage-reports | description | 201 DamageReport; DISPUTE_PARTY |
| Plan · GET /reservations/{id}/damage-reports | — | DamageReport list; taraf |
| Plan · POST /reservations/{id}/disputes | damageReportId?,subject,description | 201 Dispute; DISPUTE_PARTY |
| Plan · GET /reservations/{id}/disputes | — | Dispute list; taraf |
| Plan · GET /disputes/{id} | — | Dispute; taraf/atanmış moderatör/admin audit |
| Plan · GET /disputes/{id}/messages | page,size | Message list; taraf/atanmış moderatör/admin audit |
| Plan · POST /disputes/{id}/messages | body | 201 Message; taraf/atanmış moderatör, açık dosya |
| Plan · GET /moderation/disputes | status,page,size | DisputeSummary list; DISPUTE_MODERATE veya DISPUTE_AUDIT |
| Plan · POST /moderation/disputes/{id}/claim | — | Dispute IN_REVIEW; DISPUTE_MODERATE |
| Plan · POST /moderation/disputes/{id}/resolve | status RESOLVED/REJECTED,resolution | Dispute; atanmış moderatör; ilgili hasar durumu da güncellenir |
| GET /me/notifications | unread,page,size | Bildirim sayfası ve unreadCount · NOTIFICATION_SELF |
| PATCH /me/notifications/{id}/read | — | Notification; NOTIFICATION_SELF, alıcı |
| Plan · GET /admin/dashboard | — | Dashboard; REPORT_READ |

DisputeSummary: id,reservationId,subject,status,assignedModeratorId,createdAt; Dispute ayrıca description,damageReportId,resolution,resolvedAt. Message: id,senderId,body,createdAt. DamageReport: id,reservationId,reporterId,description,status. Notification: id,type,title,body,reservationId?,readAt?,createdAt. Dashboard: activeUsers,activeProducts, reservationCountsByStatus,completedRentalAmount (TRY sözleşme tutarı; tahsilat değil),openDisputes.

## API kabul örnekleri
```json
{"productId":12,"startDate":"2027-01-14","endDate":"2027-01-17"}
```
Günlük fiyat 300.00 ise backend PENDING kaydını 900.00 toplamla döndürür. Başka bir tarafın kaydına erişme isteği 404, çakışan onay 409. QR token yalnız anlık yanıtla gösterilir; loga yazılmaz.
