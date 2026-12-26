# 08 — REST API sözleşmesi (v0.1)

Base: /api/v1, HTTPS, JSON; görsel yükleme multipart/form-data. Tüm korumalı rotalar Bearer access token ister. Tarihler YYYY-MM-DD, zamanlar ISO-8601 UTC, para birimi TRY ve tutarlar "300.00". ID bigint JSON number (Flutter Android); listeler varsayılan page=0,size=20, max 100, stabil sort. Yetki detayı için 06, kurallar 07.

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
| POST /me/owner-role | — | UserProfile; OWNER_ACTIVATE |
| GET/POST /me/addresses | label,city,district,addressLine (POST) | Address list/Address; ADDRESS_SELF |
| PATCH/DELETE /me/addresses/{id} | yukarıdaki alanlar (PATCH) | Address/204 (pasifleştir); sahip |
| GET /admin/users | q,status,page,size | UserSummary liste; USER_ADMIN |
| PATCH /admin/users/{id}/status | status | UserSummary; USER_ADMIN |
| GET /admin/roles | — | Role list; ROLE_ADMIN |
| GET /admin/permissions | — | Permission list; ROLE_ADMIN |
| PUT /admin/users/{id}/roles | roleCodes[] | UserSummary; ROLE_ADMIN |
| PUT /admin/roles/{id}/permissions | permissionCodes[] | Role; ROLE_ADMIN, kritik sınırlar |

AuthTokens: accessToken,refreshToken,expiresIn, user(UserSummary). UserSummary: id,fullName,email,status,roles[],permissions[] (admin/self veya oturum için; ürün detayında yalnız public id ve isim). UserProfile ayrıca phone; Address: id,label,city,district,addressLine,active.

## Katalog ve müsaitlik
| Yöntem/rota | İstek | Yanıt / yetki |
|---|---|---|
| GET /categories | — | aktif kategori listesi; CATALOG_READ |
| GET /admin/categories | — | tüm kategoriler; CATEGORY_ADMIN |
| POST /admin/categories | name,description | 201 Category; CATEGORY_ADMIN |
| PATCH /admin/categories/{id} | name,description,active | Category; CATEGORY_ADMIN |
| DELETE /admin/categories/{id} | — | 204, pasifleştir; CATEGORY_ADMIN |
| GET /products | q,categoryId,city,minPrice,maxPrice,startDate,endDate,page,size | ProductSummary liste; CATALOG_READ |
| GET /products/{id} | — | ProductDetail; aktif herkes, pasif sahip/moderatör/admin |
| GET /owner/products | status,page,size | kendi ProductSummary listesi; PRODUCT_OWN_WRITE |
| POST /owner/products | categoryId,addressId,title,description,dailyPrice | 201 ProductDetail (DRAFT); PRODUCT_OWN_WRITE |
| PATCH /owner/products/{id} | categoryId,addressId,title,description,dailyPrice | ProductDetail; sahip |
| POST /owner/products/{id}/publish | — | ProductDetail ACTIVE; sahip, DRAFT |
| DELETE /owner/products/{id} | — | 204 (ARCHIVED); sahip |
| POST /owner/products/{id}/images | file,sortOrder | 201 Image; sahip |
| DELETE /owner/products/{id}/images/{imageId} | — | 204; sahip, ACTIVE'deki son görsel silinemez |
| GET /products/{id}/images/{imageId} | — | görsel stream; ilan erişim koşulu |
| GET /products/{id}/availability | startDate,endDate | blockedRanges[{startDate,endDate}]; CATALOG_READ (özel taraf bilgisi yok) |
| GET /owner/products/{id}/blocks | — | Block list; sahip |
| POST /owner/products/{id}/blocks | startDate,endDate,reason | 201 Block; sahip |
| DELETE /owner/products/{id}/blocks/{blockId} | — | 204; sahip |
| GET /me/favorites | page,size | ProductSummary liste; FAVORITE_SELF |
| PUT /me/favorites/{productId} | — | 204 idempotent; FAVORITE_SELF |
| DELETE /me/favorites/{productId} | — | 204 idempotent; FAVORITE_SELF |
| GET /moderation/products | status,page,size | ProductSummary liste; PRODUCT_MODERATE |
| PATCH /moderation/products/{id}/status | status HIDDEN/ACTIVE | ProductDetail; PRODUCT_MODERATE (ACTIVE geri açma, kurallar yeniden doğrulanır) |

ProductSummary: id,title,dailyPrice,city,district,categoryId,coverImageId,status,ownerId. ProductDetail: summary + description,ownerDisplayName,images[{id,sortOrder}],favorite (current user), addressId yalnız sahibi ve izin verilen yönetim bağlamı. Category: id,name,description,active. Block: id,startDate,endDate,reason (sahip).

## Rezervasyon, teslimat ve değerlendirme
| Yöntem/rota | İstek | Yanıt / yetki |
|---|---|---|
| POST /reservations | productId,startDate,endDate | 201 ReservationDetail PENDING; RESERVATION_CREATE |
| GET /me/reservations | status,page,size | ReservationSummary list; RESERVATION_PARTY_READ (kiracı) |
| GET /owner/reservations | status,page,size | ReservationSummary list; RESERVATION_PARTY_READ (sahip) |
| GET /reservations/{id} | — | ReservationDetail; taraf |
| POST /reservations/{id}/approve | — | ReservationDetail; RESERVATION_DECIDE (sahip) |
| POST /reservations/{id}/reject | reason | ReservationDetail; sahip |
| POST /reservations/{id}/cancel | reason | ReservationDetail; RESERVATION_CANCEL (taraf) |
| POST /reservations/{id}/handover/issue | type PICKUP/RETURN | HandoverToken {token,type,expiresAt}; HANDOVER_ISSUE (kiracı) |
| POST /reservations/{id}/handover/confirm | type,token | ReservationDetail; HANDOVER_CONFIRM (sahip) |
| POST /reservations/{id}/reviews | rating,comment | 201 Review; REVIEW_PARTY, hedef sunucu belirler |
| GET /reservations/{id}/reviews | — | Review list; taraf |
| GET /users/{id}/reviews | page,size | herkese değil oturuma açık public ReviewSummary list; CATALOG_READ, özel rezervasyon detayları yok |

ReservationSummary: id,productId,productTitle,renterId,ownerId,startDate,endDate,totalPrice,status. ReservationDetail: summary + dailyPrice,city,district,addressLine (yalnız onay ve sonrası yetkili taraflar; iptal/ret/expired'da yok),history[{fromStatus,toStatus,reason,createdAt}],availableActions (UX, güvenlik değil). Review: id,rating,comment,targetUserId,reviewerDisplayName,createdAt; public liste reservationId içermez.

## Hasar, uyuşmazlık, bildirim, rapor
| Yöntem/rota | İstek | Yanıt / yetki |
|---|---|---|
| POST /reservations/{id}/damage-reports | description | 201 DamageReport; DISPUTE_PARTY |
| GET /reservations/{id}/damage-reports | — | DamageReport list; taraf |
| POST /reservations/{id}/disputes | damageReportId?,subject,description | 201 Dispute; DISPUTE_PARTY |
| GET /reservations/{id}/disputes | — | Dispute list; taraf |
| GET /disputes/{id} | — | Dispute; taraf/atanmış moderatör/admin audit |
| GET /disputes/{id}/messages | page,size | Message list; taraf/atanmış moderatör/admin audit |
| POST /disputes/{id}/messages | body | 201 Message; taraf/atanmış moderatör, açık dosya |
| GET /moderation/disputes | status,page,size | DisputeSummary list; DISPUTE_MODERATE veya DISPUTE_AUDIT |
| POST /moderation/disputes/{id}/claim | — | Dispute IN_REVIEW; DISPUTE_MODERATE |
| POST /moderation/disputes/{id}/resolve | status RESOLVED/REJECTED,resolution | Dispute; atanmış moderatör; ilgili hasar durumu da güncellenir |
| GET /me/notifications | unread,page,size | Notification list; NOTIFICATION_SELF |
| PATCH /me/notifications/{id}/read | — | Notification; NOTIFICATION_SELF, alıcı |
| GET /admin/dashboard | — | Dashboard; REPORT_READ |

DisputeSummary: id,reservationId,subject,status,assignedModeratorId,createdAt; Dispute ayrıca description,damageReportId,resolution,resolvedAt. Message: id,senderId,body,createdAt. DamageReport: id,reservationId,reporterId,description,status. Notification: id,type,title,body,reservationId?,disputeId?,readAt?,createdAt. Dashboard: activeUsers,activeProducts, reservationCountsByStatus,completedRentalAmount (TRY sözleşme tutarı; tahsilat değil),openDisputes.

## API kabul örnekleri
```json
{"productId":12,"startDate":"2027-01-14","endDate":"2027-01-17"}
```
Günlük fiyat 300.00 ise backend PENDING kaydını 900.00 toplamla döndürür. Başka bir tarafın kaydına erişme isteği 404, çakışan onay 409. QR token yalnız anlık yanıtla gösterilir; loga yazılmaz.
