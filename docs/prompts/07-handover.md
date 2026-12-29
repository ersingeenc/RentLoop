# PROMPT-07 — QR ile teslim ve iade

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
- [Modül handover](../modules/handover.md)

### Görev
Sunucu rastgele tek kullanımlık QR token üretir, hash saklar; süre/durum/tür/taraf kontrol, atomik tüketim, yenileme ile iptal; history ve notifications oluştur. Flutter UI-10 kiracı göster/sahip kamera taraması, izin hatası ve süre gösterimi.

### Gereksinim / iş kuralı / veri / UI / doğrulama
- REQ-014: Kiracı rezervasyon ve işlem türüne özel 5 dk QR üretir; sahibi okutabilir, teslim durumuna geçilir. (BR-08, BR-09); ekran: UI-10, UI-09; veri: handovers, reservations, reservation_status_history; kabul: Doğru token başlama gününde IN_USE; süresi dolmuş/yanlış rol/yanlış tür/replay reddedilir; yeniden üret eskiyi iptal eder.
- REQ-015: İade QR onayı kiralamayı tamamlar; aynı token en fazla bir kez tüketilir. (BR-08, BR-09); ekran: UI-10, UI-09; veri: handovers, reservations, reservation_status_history; kabul: RETURN yalnız IN_USE; eşzamanlı iki onay tek başarı; RETURNED+COMPLETED geçmişi; başarısız doğrulamada durum değişmez.

### Sınırlar ve standartlar
İlgili modül harici kodu gereksiz değiştirme. Backend controller/service/repository/entity/DTO; Flutter screen/provider/repository/API service; DTO validasyonu, rol & sahiplik kontrolü, transaction, 400/401/403/404/409 error handling. Şifre ve gizli değerler repoya eklenmez. UI'da loading/error/empty ve retry gerektiği yerde. API için 08'deki endpoint/DTO'lara sadık kal. Belirsiz gereksinimi uydurma; gerekli değişiklikleri gerekçe ve doküman güncellemesi ile belirt.

### Tamamlandığında
TEST-014, TEST-015; replay, yanlış tür, expiry, iki eşzamanlı onay, fiziksel cihaz kamera.
1. Değişen/oluşturulan dosyaları ve ilgili REQ kodlarını listele.
2. Test komutları ve gerçek sonuçlarını yaz; çalıştırılamadıysa nedenini ve kalan adımı belirt.
3. İlgili doküman değişikliklerini, traceability-matrix.md ve development-log.md'de prompt sürümü, test ve gerçek commit ile güncelle. Commit yoksa bekliyor olarak işaretle.
4. Kod üretildiğini veya testlerin geçtiğini ancak gerçekten gerçekleştiyse bildir.
