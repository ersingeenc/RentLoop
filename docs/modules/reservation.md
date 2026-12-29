# Müsaitlik ve rezervasyon

PROMPT-13 v1.0 — Kişisel listeler, talep, onay, ret, iptal, müsaitlik ve bildirimler uygulandı. QR ile teslim ve iade ileri kapsamdadır.

## Amaç ve kapsam
Kiracı bir aktif ilan için tarih aralığı seçip kiralama talebi gönderir. Backend tarihleri ve toplam fiyatı doğrular, ürün/adres/fiyat bilgilerini kayıt anında snapshot olarak saklar. Ürün sahibi gelen talebi onaylar veya reddeder. Kiralamalar bölümü üç ayrı görünüm sunar: kullanıcının kendi ilanları, başka kullanıcılardan kiraladığı ürünler ve kendi ilanlarına gelen talepler. PENDING talepler çakışabilir; onay anında ürün satırı kilitlenir ve uygunluk yeniden denetlenir.

## Gereksinimler ve kabul
- **REQ-010**: Ürün sahibi tarih blokları ekler/listeler/siler; onaylı rezervasyonla çakışan blok reddedilir.
  - Kural: BR-05, BR-06, BR-19; Ekran: UI-17; Veri: availability_blocks, reservations, products.
  - **TEST-010**: Blok eklenir; çakışan blok 409; diğer sahip 404; blok silinince uygunluk güncellenir.
- **REQ-011**: Kiracı uygun tarih seçerek talep oluşturur; sunucu fiyatı ve adres snapshotlarını hesaplar.
  - Kural: BR-04, BR-05, BR-06, BR-07, BR-15, BR-20; Ekran: UI-07, UI-09; Veri: reservations, products, reservation_status_history, addresses.
  - **TEST-011**: 3 gün × 300=900.00; aynı ürün sahibi kiralayamaz; ters/geçmiş tarih 400; fiyat değişse de snapshot sabit.
- **REQ-012**: Sahip talebi onaylar/reddeder; iki eşzamanlı çakışan talep aynı anda onaylanamaz.
  - Kural: BR-06, BR-07; Ekran: UI-09, UI-18; Veri: reservations, products, availability_blocks, reservation_status_history.
  - **TEST-012**: Eşzamanlı çakışan onaydan yalnız biri başarılı; bitiş=başlangıç çakışma sayılmaz; geçersiz durum 409.
- **REQ-013**: Taraflar kayıt ve geçmişe erişir, teslim öncesi iptal edebilir; zaman aşımı otomatik işlenir.
  - Kural: BR-07, BR-08, BR-13, BR-15; Ekran: UI-08, UI-09, UI-18; Veri: reservations, reservation_status_history.
  - **TEST-013**: Sadece taraf okuyabilir; IN_USE iptal 409; PENDING ve gelinmeyen APPROVED süre sonu kapanır; geçmiş oluşur.

## Bu sürümde uygulanan kapsam
- REQ-011: tarih seçerek PENDING talep oluşturma; sunucu fiyatı ve snapshot; kiracı kendi ilanını kiralayamaz.
- REQ-012: ürün sahibinin PENDING talebi onaylaması/reddetmesi; onayda tarih çakışması kontrolü.
- REQ-010 kapsamında sahip 1–30 günlük kapalı dönem ekleyip silebilir. Bitiş günü hariçtir. Diğer hesaplar yalnız kapalı aralığı görür.
- REQ-013 kapsamında iki taraf da PENDING veya APPROVED kaydı teslimden önce iptal edebilir. Geçmiş ve karşı tarafın bildirimi aynı işlemde yazılır. Açık adres yalnız APPROVED ve IN_USE detayındadır.
- Başlangıç günü geçmiş PENDING kayıtlar İstanbul saatine göre dakikada bir, en fazla 100 kayıtlık gruplarla kapatılır. APPROVED kayıtlar otomatik kapanmaz. Teslim teyidi ve gelinmeyen işlem kuralı bu sürümde yoktur.
- Kendi ilanları `GET /owner/products` ile ayrı listelenir; bu liste gelen rezervasyon talepleriyle karıştırılmaz.

## API ve veri erişimi
`POST /reservations`, `GET /me/reservations`, `GET /owner/reservations`, `POST /reservations/{id}/approve` ve `/reject`. Kimlik access token'dan alınır. Tam endpoint/DTO ve hata sözleşmesi için [08](../08-api-design.md), tablo alanları/ilişkiler için [04](../04-database-design.md). Entity değil DTO kullan.

## Yetkilendirme ve validasyon
KIRACI talep oluşturur; ilgili sahip onay/ret; taraflar teslim öncesi iptal. Ayrıntılı permission matrisi [06](../06-authentication-authorization.md), değişiklik kuralları [07](../07-business-rules.md). İstemciden gelen kullanıcı/rol bilgisine güvenme. 400 validasyon, 401 oturum, 403 izin, 404 sahiplik/gizlilik, 409 durum/çakışma; hata durumunda kısmi veri yazılmamalı.

## UI davranışı
[05](../05-ui-ux-guidelines.md) kapsamındaki ekranları gerçek API, provider ve repository ile bağla. Loading, empty, error/retry ve form validasyonu sun. Başarılı değişiklikte ilgili liste/detail state'i yenile. Rol/sahiplik görünürlüğü UX amaçlıdır; güvenlik backend'de.

## Modül bağımlılıkları
product-management, authentication, notification (event kaydı). DTO ve servis kontratları ile bağlan; başka modülün sorumluluğunu kopyalama.

## Kodlama ve test
[03](../03-technical-architecture.md) ve kök AGENTS.md kurallarını uygula. İlgili TEST kayıtlarını JUnit/API ve Flutter widget/integration olarak çalıştır. Değişiklikler izlenebilirlik matrisine ve geliştirme günlüğüne gerçek sonuçla yazılır.
