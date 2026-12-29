# PROMPT-06 — Müsaitlik, rezervasyon ve geçmiş

Sürüm: 0.2 | Durum: Basit kiralama talebi ve karar akışı için güncellendi.
Değişiklik notu: v0.1 müsaitlik blokları, iptal, zaman aşımı ve geçmişi de içeriyordu. v0.2 temel uçtan uca talep ve ürün sahibi kararıyla sınırlandırır; kalanları sonraki alt aşamalara bırakır.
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
Temel kiralama talebi akışını geliştir: Flutter tarih seçimi, kiralama özeti, talep gönderimi, kiracı/ürün sahibi kiralama listesi ve ürün sahibinin onay/red işlemi. Backend tarih doğrulama, sunucu fiyatı ve kayıt snapshotları, rol/kaynak kontrolü, ürün satırı kilidi ve onay anında çakışma denetimi yapar. Eski `availability_blocks` tablosu varsa çakışmayı kontrol et; blok yönetimi ekranı bu prompt kapsamı dışıdır. UI-07–09.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-011: Kiracı uygun tarih seçerek talep oluşturur; sunucu fiyatı ve adres snapshotlarını hesaplar. (BR-04, BR-05, BR-06, BR-07, BR-15, BR-20); ekran: UI-07, UI-08; veri: reservations, products, reservation_status_history, addresses; kabul: 3 gün × 300=900.00; aynı ürün sahibi kiralayamaz; geçmiş tarih/geçersiz aralık 400; snapshot kayıtlı kalır.
- REQ-012: Sahip talebi onaylar/reddeder; çakışan istekler aynı anda onaylanamaz. (BR-06, BR-07); ekran: UI-08, UI-09; veri: reservations, availability_blocks, reservation_status_history; kabul: çakışan onaylardan biri reddedilir; bitiş=başlangıç çakışma sayılmaz; yalnız kendi talebi karara bağlanır.

Bu sürümde REQ-010 (blok CRUD), REQ-013 (iptal/zaman aşımı), QR teslim, bildirim ve gelişmiş rezervasyon geçmişi uygulanmaz; ayrı prompt değişikliğiyle ele alınır.

### Sınırlar ve standartlar
İlgili modül harici kodu gereksiz değiştirme. Backend controller/service/repository/entity/DTO; Flutter screen/provider/repository/API service; DTO validasyonu, rol & sahiplik kontrolü, transaction, 400/401/403/404/409 error handling. Şifre ve gizli değerler repoya eklenmez. UI'da loading/error/empty ve retry gerektiği yerde. API için 08'deki endpoint/DTO'lara sadık kal. Belirsiz gereksinimi uydurma; gerekli değişiklikleri gerekçe ve doküman güncellemesi ile belirt.

### Tamamlandığında
TEST-011–012; tarih sınırları, taraf yetkisi, fiyat snapshotı ve eşzamanlı onay.
1. Değişen/oluşturulan dosyaları ve ilgili REQ kodlarını listele.
2. Test komutları ve gerçek sonuçlarını yaz; çalıştırılamadıysa nedenini ve kalan adımı belirt.
3. İlgili doküman değişikliklerini, traceability-matrix.md ve development-log.md'de prompt sürümü, test ve gerçek commit ile güncelle. Commit yoksa bekliyor olarak işaretle.
4. Kod üretildiğini veya testlerin geçtiğini ancak gerçekten gerçekleştiyse bildir.
