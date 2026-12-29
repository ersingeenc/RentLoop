# 04 — PostgreSQL veri modeli (20 tablo)

**Ortak kurallar:** id alanları bigint generated PK (20 tablo içinde iki rol bağlantısında bileşik PK tercih edilir); FK'ler aksi belirtilmedikçe NOT NULL, silme RESTRICT; '?' nullable; UQ benzersiz; created_at/updated_at timestamptz gereken tablolarda. SQL adları snake_case. DTO'lar camelCase. Enumlar varchar + CHECK; migration ile tanımlanır. Salt okunur geçmiş kayıtlar hizmet katmanı tarafından oluşturulur. Kullanıcı ve ilan arşivlenir, geçmişi silinmez.

| No | Tablo | Alanlar (tip ve kısıtlar) | İlişki/amaç |
|---:|---|---|---|
| 1 | users | id; email varchar(254) UQ NOT NULL (normalize); password_hash varchar(255); full_name varchar(100); phone varchar(25)?; status varchar(20) ACTIVE/INACTIVE; created_at; updated_at | Hesap; rol, ilan, rezervasyon sahibi |
| 2 | roles | id; code varchar(30) UQ; name varchar(80); description varchar(255)? | ADMIN, MODERATOR, URUN_SAHIBI, KIRACI |
| 3 | permissions | id; code varchar(60) UQ; description varchar(255) | Yetki kataloğu |
| 4 | user_roles | user_id FK users; role_id FK roles; assigned_at; PK(user_id,role_id) | N:N kullanıcı-rol |
| 5 | role_permissions | role_id FK roles; permission_id FK permissions; PK(role_id,permission_id) | N:N rol-yetki |
| 6 | addresses | id; user_id FK users; label varchar(80); city varchar(80); district varchar(80); address_line varchar(300); active boolean; created_at; updated_at | Kullanıcı teslim noktası |
| 7 | categories | id; name varchar(100) UQ; description varchar(255)?; active boolean; created_at; updated_at | 1:N ürün |
| 8 | products | id; owner_id FK users; category_id FK categories; address_id FK addresses; title varchar(120); description text; daily_price numeric(12,2) CHECK >0; status varchar(20) DRAFT/ACTIVE/HIDDEN/ARCHIVED; created_at; updated_at | Tek fiziksel ekipman, adres aynı sahibin |
| 9 | product_images | id; product_id FK products; storage_key varchar(300) UQ; mime_type varchar(30); size_bytes bigint CHECK >0 and <=5242880; sort_order int CHECK 0..4; created_at; UQ(product_id,sort_order) | 1:N fotoğraf; en fazla 5 |
| 10 | availability_blocks | id; product_id FK products; start_date date; end_date date CHECK end_date>start_date; reason varchar(255)?; created_at | Müsait olmayan dönem |
| 11 | favorites | id; user_id FK users; product_id FK products; created_at; UQ(user_id,product_id) | Kullanıcının favori ilanı |
| 12 | reservations | id; product_id FK products; renter_id FK users; owner_id FK users; start_date date; end_date date CHECK end_date>start_date; daily_price_snapshot numeric(12,2)>0; total_price numeric(14,2)>0; city_snapshot varchar(80); district_snapshot varchar(80); address_snapshot varchar(300); status varchar(20); created_at; updated_at; CHECK(owner_id<>renter_id); CHECK(end_date-start_date<=30) | Ürün ile kiracı ve sahip; fiyat/adres snapshot |
| 13 | reservation_status_history | id; reservation_id FK reservations; from_status varchar(20)?; to_status varchar(20); changed_by FK users? (sistem NULL); reason varchar(255)?; created_at | Append-only durum geçmişi |
| 14 | handovers | id; reservation_id FK reservations; type varchar(10) PICKUP/RETURN; token_hash varchar(64) UQ; expires_at timestamptz; status varchar(20) ISSUED/REVOKED/CONSUMED; issued_by FK users; confirmed_by FK users?; confirmed_at timestamptz?; created_at | QR oluşturma/iptal/tüketme kaydı |
| 15 | reviews | id; reservation_id FK reservations; reviewer_id FK users; target_user_id FK users; rating smallint CHECK 1..5; comment varchar(500)?; created_at; UQ(reservation_id,reviewer_id); CHECK(reviewer_id<>target_user_id) | Karşı taraf değerlendirmesi |
| 16 | damage_reports | id; reservation_id FK reservations; reporter_id FK users; description varchar(1500); status varchar(20) OPEN/RESOLVED/REJECTED; created_at; updated_at | Hasar kaydı, taraf ilişkisi |
| 17 | disputes | id; reservation_id FK reservations; damage_report_id FK damage_reports?; opened_by FK users; assigned_moderator_id FK users?; subject varchar(120); description varchar(1500); status varchar(20) OPEN/IN_REVIEW/RESOLVED/REJECTED; resolution varchar(1500)?; created_at; updated_at; resolved_at timestamptz? | İtiraz ve moderasyon dosyası |
| 18 | dispute_messages | id; dispute_id FK disputes; sender_id FK users; body varchar(1000); created_at | Dosya tarafları ve moderatör mesajları |
| 19 | notifications | id; user_id FK users; reservation_id FK reservations?; dispute_id FK disputes?; type varchar(40); title varchar(120); body varchar(500); read_at timestamptz?; created_at | Uygulama içi bildirim |
| 20 | refresh_tokens | id; user_id FK users; token_hash varchar(64) UQ; expires_at timestamptz; revoked_at timestamptz?; created_at | Hash saklanan oturum yenileme kaydı |

## Veri bütünlüğü ve indeksler
- FK alanlarına sorgu gereksinimine göre indeks. products(status,category_id), products(owner_id), reservations(product_id,status,start_date,end_date), reservations(renter_id,created_at), reservations(owner_id,status), notifications(user_id,read_at,created_at).
- Kısıt: handovers üzerinde reservation_id,type için yalnız bir ISSUED kaydı ve yalnız bir CONSUMED kaydı (ayrı partial unique index); expired ISSUED yeni token öncesi REVOKED yapılır.
- Kısıt: disputes(reservation_id) için status IN (OPEN,IN_REVIEW) partial unique index.
- Rezervasyon ve blok çakışması ürün satırını transaction ile kilitleyerek kontrol edilir; ayrıca APPROVED/IN_USE rezervasyonlarda PostgreSQL exclusion constraint (daterange [), ürün eşitliği) migration'da değerlendirilecek; sağlayıcı btree_gist destekliyorsa ek savunma. Temel transaction koruması her durumda zorunlu.
- İlanın sahibi sabittir, adresin sahibiyle aynı kullanıcı olmalıdır; service ve test. Snapshot sahibi/ücret/adres yalnız oluşturma anında atanır.
- Hasar raporu rezervasyonla uyuşmalı; mesaj ve inceleme yetkisi service kontrolü. QR ve refresh token hash'leri loglanmaz.
- Açık dosya ve rezervasyonlar nedeniyle ilişkili veriler korunur. Favori/uygunluk bloğu fiziksel silinebilir; ilan görseli kaldırma kontrollü. Diğer geçmiş tablolar append-only veya kontrollü durum güncellemesi.
- CATEGORY ve rol seed'leri migration ile; demo veri yalnız demo profili. Öntanımlı gerçek admin parolası yok.

## ER diyagramı
```mermaid
erDiagram
  USERS ||--o{ USER_ROLES : has
  ROLES ||--o{ USER_ROLES : assigned
  ROLES ||--o{ ROLE_PERMISSIONS : contains
  PERMISSIONS ||--o{ ROLE_PERMISSIONS : grants
  USERS ||--o{ ADDRESSES : owns
  USERS ||--o{ PRODUCTS : lists
  ADDRESSES ||--o{ PRODUCTS : pickup
  CATEGORIES ||--o{ PRODUCTS : groups
  PRODUCTS ||--o{ PRODUCT_IMAGES : shows
  PRODUCTS ||--o{ AVAILABILITY_BLOCKS : blocks
  USERS ||--o{ FAVORITES : saves
  PRODUCTS ||--o{ FAVORITES : saved
  PRODUCTS ||--o{ RESERVATIONS : booked
  USERS ||--o{ RESERVATIONS : renter
  USERS ||--o{ RESERVATIONS : owner
  RESERVATIONS ||--o{ RESERVATION_STATUS_HISTORY : logs
  USERS o|--o{ RESERVATION_STATUS_HISTORY : changes
  RESERVATIONS ||--o{ HANDOVERS : verifies
  USERS ||--o{ HANDOVERS : issues
  USERS o|--o{ HANDOVERS : confirms
  RESERVATIONS ||--o{ REVIEWS : receives
  USERS ||--o{ REVIEWS : reviewer
  USERS ||--o{ REVIEWS : target
  RESERVATIONS ||--o{ DAMAGE_REPORTS : reports
  USERS ||--o{ DAMAGE_REPORTS : reports
  RESERVATIONS ||--o{ DISPUTES : disputes
  DAMAGE_REPORTS o|--o{ DISPUTES : references
  USERS ||--o{ DISPUTES : opens
  USERS o|--o{ DISPUTES : assigned
  DISPUTES ||--o{ DISPUTE_MESSAGES : contains
  USERS ||--o{ DISPUTE_MESSAGES : sends
  USERS ||--o{ NOTIFICATIONS : receives
  RESERVATIONS o|--o{ NOTIFICATIONS : refers
  DISPUTES o|--o{ NOTIFICATIONS : refers
  USERS ||--o{ REFRESH_TOKENS : sessions
```

## CRUD
Users: kayıt, profil okuma/güncelleme, pasifleştirme. Rol/permission: katalog okunur, admin atama/kaldırma. Adres/kategori/ilan: oluştur, listele, düzenle, kontrollü arşiv/pasifleştir. Görsel, favori ve blok: ekle, oku, sil (blok düzenleme sil+ekle). Rezervasyon: oluştur, oku, durum geçişi; silme yok. QR, geçmiş, review: oluştur, ilgili kişiye oku; review sonradan değişmez. Hasar ve uyuşmazlık: oluştur, oku, yetkili durum güncellemesi. Dosya mesajları: gönder ve listele. Bildirim: listele, okundu işaretle. Refresh: sunucu oluşturur, doğrular, döndürür ve iptal eder.
