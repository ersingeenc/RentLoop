# PROMPT-06 — Müsaitlik, rezervasyon ve geçmiş

Sürüm: 0.1 | Durum: Hazırlandı, geliştirme için henüz kullanılmadı.
Ön koşul: Önceki prompt'ların ilgili bağımlılıkları gözden geçirilmiş ve başarılı test sonuçları kaydedilmiş olmalı. PROMPT-01 için gereksinim temeli onaylanmalı. PROMPT-02, ürün/rezervasyon ve auth modüllerinin veri modelini temel alır.

## Yapay zekâya verilecek prompt

RentLoop'un mevcut repo yapısını ve kök AGENTS.md'yi incele. Aşağıdaki dokümanları kod yazmadan önce oku:
- [Proje kapsamı](../01-project-overview.md)
- [Gereksinimler](../02-functional-requirements.md)
- [Mimari](../03-technical-architecture.md)
- [Veri tasarımı](../04-database-design.md)
- [UI/UX](../05-ui-ux-guidelines.md)
- [Auth ve permission](../06-authentication-authorization.md)
- [İş kuralları](../07-business-rules.md)
- [API sözleşmesi](../08-api-design.md)
- [Test stratejisi](../09-testing-strategy.md)
- [Dağıtım](../10-deployment.md)
- [Modül reservation](../modules/reservation.md)

### Görev
Block CRUD, rezervasyon hesaplama ve snapshot, onay/ret/iptal/expire. Ürün satırı kilidi ve transaction içindeki çakışma/overdue kontrolü; durum geçmişi ve bildirim kaydı (bildirim liste UI daha sonra). UI-07–09, UI-17–18.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-010: Ürün sahibi tarih blokları ekler/listeler/siler; onaylı rezervasyonla çakışan blok reddedilir. (BR-05, BR-06, BR-19); ekran: UI-17; veri: availability_blocks, reservations, products; kabul: Blok eklenir; çakışan blok 409; diğer sahip 404; blok silinince uygunluk güncellenir.
- REQ-011: Kiracı uygun tarih seçerek talep oluşturur; sunucu fiyatı ve adres snapshotlarını hesaplar. (BR-04, BR-05, BR-06, BR-07, BR-15, BR-20); ekran: UI-07, UI-09; veri: reservations, products, reservation_status_history, addresses; kabul: 3 gün × 300=900.00; aynı ürün sahibi kiralayamaz; ters/geçmiş tarih 400; fiyat değişse de snapshot sabit.
- REQ-012: Sahip talebi onaylar/reddeder; iki eşzamanlı çakışan talep aynı anda onaylanamaz. (BR-06, BR-07); ekran: UI-09, UI-18; veri: reservations, products, availability_blocks, reservation_status_history; kabul: Eşzamanlı çakışan onaydan yalnız biri başarılı; bitiş=başlangıç çakışma sayılmaz; geçersiz durum 409.
- REQ-013: Taraflar kayıt ve geçmişe erişir, teslim öncesi iptal edebilir; zaman aşımı otomatik işlenir. (BR-07, BR-08, BR-13, BR-15); ekran: UI-08, UI-09, UI-18; veri: reservations, reservation_status_history; kabul: Sadece taraf okuyabilir; IN_USE iptal 409; PENDING ve gelinmeyen APPROVED süre sonu kapanır; geçmiş oluşur.

### Sınırlar ve standartlar
İlgili modül harici kodu gereksiz değiştirme. Backend controller/service/repository/entity/DTO; Flutter screen/provider/repository/API service; DTO validasyonu, rol & sahiplik kontrolü, transaction, 400/401/403/404/409 error handling. Şifre ve gizli değerler repoya eklenmez. UI'da loading/error/empty ve retry gerektiği yerde. API için 08'deki endpoint/DTO'lara sadık kal. Belirsiz gereksinimi uydurma; gerekli değişiklikleri gerekçe ve doküman güncellemesi ile belirt.

### Tamamlandığında
TEST-010–013; PostgreSQL eşzamanlı onay testi, sınır tarihleri, kaynak sahipliği, geçmiş.
1. Değişen/oluşturulan dosyaları ve ilgili REQ kodlarını listele.
2. Test komutları ve gerçek sonuçlarını yaz; çalıştırılamadıysa nedenini ve kalan adımı belirt.
3. İlgili doküman değişikliklerini, traceability-matrix.md ve development-log.md'de prompt sürümü, test ve gerçek commit ile güncelle. Commit yoksa bekliyor olarak işaretle.
4. Kod üretildiğini veya testlerin geçtiğini ancak gerçekten gerçekleştiyse bildir.
