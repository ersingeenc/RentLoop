# RentLoop Veri Modeli ve İlişkiler

## Tasarım durumu

Proje geliştirme günlüğünde PostgreSQL/Flyway şeması 20 tablo olarak kaydedilmiştir. Kullanıcı da migration sonrasında tabloların pgAdmin'de göründüğünü doğrulamıştır. Bu envanter 15 tablo alt sınırını karşılar. Gerçek kolon, constraint ve indeks tanımı için `backend/src/main/resources/db/migration/V2__create_rentloop_schema.sql` tek doğruluk kaynağıdır; bu dosya mevcut çalışma paketinde olmadığı için aşağıdaki alanlar iş modelinin temel alanlarını gösterir ve SQL ile eşleştirilmelidir.

## Tablolar

| Tablo | Amaç / temel alanlar | İlişki |
|---|---|---|
| `users` | id, full_name, email, password_hash, phone, status | Kullanıcı; adres, ilan, kiralama, bildirim ve rollerin sahibi |
| `roles` | id, code, name | `user_roles` ve `role_permissions` üzerinden bağlanır |
| `permissions` | id, code, name | `role_permissions` üzerinden rollere bağlanır |
| `user_roles` | user_id, role_id | users ↔ roles çoktan çoğa |
| `role_permissions` | role_id, permission_id | roles ↔ permissions çoktan çoğa |
| `refresh_tokens` | user_id, token_hash, expires_at, revoked_at | Bir kullanıcıya ait oturum yenileme kayıtları |
| `categories` | id, name, description, active | Bir kategori birçok ürüne bağlanır |
| `addresses` | id, user_id, label, city, district, address_line, active | Her adres bir kullanıcıya; ürünler bir teslim adresine bağlanır |
| `products` | id, owner_id, category_id, address_id, title, daily_price, status | Sahip, kategori ve adres ilişkileri; fotoğraf ve kiralama kayıtları |
| `product_images` | product_id, storage_key, mime_type, size_bytes, sort_order | Bir ürüne ait fotoğraflar |
| `favorites` | user_id, product_id | Kullanıcı ↔ ürün; ikili benzersiz olmalı |
| `availability_blocks` | product_id, start_date, end_date | Ürünün kapalı tarih aralıkları |
| `reservations` | product_id, renter_id, owner_id, dates, price snapshot, status | Ürün ve iki tarafla ilişkilidir |
| `reservation_status_history` | reservation_id, actor_id, from_status, to_status, changed_at | Rezervasyon durum geçmişi |
| `handovers` | reservation_id, type, token_hash, expires_at, used_at | Teslim/iade QR doğrulama kayıtları; temel sürümde kullanılmıyor |
| `reviews` | reservation_id, reviewer_id, reviewee_id, rating | Tamamlanan kiralamalara bağlı değerlendirme; temel sürümde kullanılmıyor |
| `damage_reports` | reservation_id, reporter_id, description, status | Kiralama taraflarının hasar kaydı; temel sürümde kullanılmıyor |
| `disputes` | reservation_id, damage_report_id, assigned_moderator_id, status | Uyuşmazlık takibi; temel sürümde kullanılmıyor |
| `dispute_messages` | dispute_id, sender_id, body, created_at | Uyuşmazlık yazışmaları; temel sürümde kullanılmıyor |
| `notifications` | recipient_id, type, title, body, read_at | Alıcı kullanıcıya bağlı uygulama içi bildirim |

## Temel ilişki özeti

- `users 1—N addresses`, `users 1—N products` (sahip), `categories 1—N products`.
- `products 1—N product_images`, `products 1—N availability_blocks`, `products 1—N reservations`.
- `users N—N roles` ve `roles N—N permissions` bağlantı tabloları üzerinden kurulur.
- `users N—N products` favori ilişkisi `favorites` ile kurulur.
- `reservations 1—N reservation_status_history`; rezervasyonun kiracı ve ilan sahibi ayrı kullanıcı ilişkileridir.
- Bildirim, değerlendirme ve uyuşmazlık tabloları kullanıcı/rezervasyon ilişkilerine bağlıdır.

## İş kuralları

- E-posta benzersiz; fiyat pozitif; favori kullanıcı-ürün çifti benzersiz olmalıdır.
- İlan sahibinin ürün adresi kendi hesabına bağlı olmalıdır.
- Rezervasyon tarih aralığı geçerli olmalı; toplam tutar oluşturulurken günlük ücret snapshot'ı alınmalıdır.
- Onaylı/aktif rezervasyon çakışmaları backend transaction'ında engellenmelidir.
- Kullanıcı/rol/ilan erişimi backend permission ve sahiplik kontrolleriyle sınırlandırılır.

## Kapsam notu

RentLoop'un sadeleştirilmiş çalışan akışında auth, roller, kategori, adres, ilan, fotoğraf, favori, kiralama ve bildirim kullanılır. QR teslim, değerlendirme ve uyuşmazlık tabloları ilk sürümdeki geniş tasarımın parçasıdır; uygulama akışında kullanılmıyor. Hocanın en az 15 tablo şartı için sayım yapılırken migration dosyası ve canlı PostgreSQL `information_schema` çıktısı birlikte saklanmalıdır.
