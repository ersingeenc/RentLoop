# 07 — İş kuralları

| ID | Kural |
|---|---|
| BR-01 | E-posta trim ve lowercase ile benzersiz; şifre sunucuda güçlü adaptif özetle saklanır. Yeni kullanıcıya KIRACI otomatik atanır. |
| BR-02 | Kullanıcı kendisi için yalnız URUN_SAHIBI rolünü etkinleştirebilir. ADMIN ve MODERATOR ataması yalnız yetkili ADMIN. Son aktif ADMIN kaldırılamaz/pasifleştirilemez. Devam eden ilgili kiralama varsa tarafın gerekli KIRACI/URUN_SAHIBI rolü kaldırılamaz. |
| BR-03 | İlan sahibi yalnız kendi ilanını değiştirir. Sadece ACTIVE ilanlar keşifte gözükür. Arşivlenen ilan yeni rezervasyon alamaz, geçmiş korunur. Açık/aktif kiralamaları olan ilan arşivlenemez. |
| BR-04 | Günlük ücret >0, para birimi TRY; fiyatlar iki ondalıklı. Ürün tek fiziksel eşyadır. Kategori aktif olmalı; kendi ilanı kiralanamaz. |
| BR-05 | Tarih aralığı [startDate,endDate), startDate < endDate; başlangıç geçmişte olamaz; en fazla 30 takvim günü. Gün = endDate − startDate; toplam = gün × rezervasyon anındaki günlük ücret. Sonraki ilan fiyatı değişiklikleri geçmişi etkilemez. |
| BR-06 | APPROVED ve IN_USE kayıtlar aynı ürünün örtüşen aralıklarını bloke eder. Ürün overdue IN_USE ise yeni onay/teslim engellenir, mevcut onaylı gelecek rezervasyonlarda çakışma taraflara bildirilir; UI uyarısı ve iptal yolu vardır. Müsaitlik blokları ile kesişim de yasak. PENDING istekler çakışabilir; onay anında tekrar kontrol. Çakışma: a.start < b.end AND b.start < a.end. Ürün satırı kilitlenir; kontrol ve değişiklik tek transaction. |
| BR-07 | Yalnız ilgili kiracı oluşturur; sahibi PENDING talebi APPROVED/REJECTED yapar; taraflardan biri PENDING veya teslim edilmemiş APPROVED kaydı iptal edebilir. Ret/iptal nedeni kaydedilir. Tarihi geçmiş PENDING istekler EXPIRED olur; onay verilmez. |
| BR-08 | APPROVED → IN_USE yalnız başarılı PICKUP QR doğrulamasıyla; IN_USE → RETURNED yalnız başarılı RETURN doğrulamasıyla; RETURNED sonrası COMPLETED kiralama otomatik tamamlanır (aynı transaction, hasar kaydı ayrıca incelenebilir). |
| BR-09 | QR: Kiracı yalnız kendi APPROVED rezervasyonu için PICKUP, IN_USE için RETURN tokenı talep eder. PICKUP yalnız başlangıç gününde; RETURN teslim alındıktan sonra. Sunucu rastgele, tek kullanımlık 5 dk token üretir; veritabanında hash saklar. Ürün sahibi tarar; taraf, rezervasyon, tür, süre ve durum atomik kontrol edilir. Yeni token eski geçici tokenı geçersiz kılar; başarıdan sonra tekrar kullanım reddedilir. |
| BR-10 | Yalnız kiralama tarafları tamamlanan kayıt için karşı tarafı 1–5 puanla bir kez değerlendirir. Başka kullanıcı adına yorum yapılamaz. |
| BR-11 | Taraflar IN_USE veya COMPLETED rezervasyon için hasar kaydı/uyuşmazlık açabilir (COMPLETED sonrası 7 gün). Ücret tahsilatı yapılmaz. Moderatör dosyayı inceler, gerekçeli karar verir. Bir rezervasyon için bir açık uyuşmazlık; kapanmış dosyalar değişmez. |
| BR-12 | Dosya mesajlarını yalnız taraflar ve atanmış moderatör görebilir; ADMIN denetim amaçlı okuyabilir. Açık dosyada mesaj yazılır. |
| BR-13 | Durum değişiminde geçmiş ve ilgili kullanıcıların uygulama içi bildirimi aynı transaction'da yazılır; bildirimleri yalnız alıcı görür/okundu olarak işaretler. |
| BR-14 | Kullanıcı ve rol silme yerine kontrollü pasifleştirme; devam eden kiralama tarafları normal akışı bitirmeden kalıcı pasifleştirilemez. Moderasyon gerektiğinde ilan HIDDEN, geçmiş korunur. HIDDEN durumundaki ilan yeni onay kabul etmez. |
| BR-15 | Adres tam metni yalnız sahibine ve onaylanmış/IN_USE rezervasyonun taraflarına ilgili teslim noktası olarak görünür; keşifte yalnız il/ilçe. Açık rezervasyonun teslim adresi değiştirilemez/silinemez. |
| BR-16 | Favori (user, product) benzersiz; kategori silme yerine pasif (bağlı ilan varsa önce uygun kategoriye taşı veya ilanı arşivle). Görsel sayısı 1–5, JPG/PNG/WebP, en fazla 5 MB, güvenli dosya doğrulaması; ACTIVE ilan en az bir görsel. |
| BR-17 | Pasif kullanıcı API'ye erişemez. Rol/sahiplik ihlali reddedilir. Kayıt varsayılan rol dışında yetki girdisi içeremez. Refresh token rotasyonu ve iptal uygulanır. |
| BR-18 | Uyuşmazlık bir ödeme sistemi değildir; yönetici raporundaki toplam kiralama bedeli kayıtlı sözleşme tutarıdır, tahsil edilmiş gelir değildir. |
| BR-19 | Ürün sahibi müsaitlik bloğu ekler/siler; onaylı rezervasyonla çakışan blok eklenemez. Aktif rezervasyonda ürünün teslim adresi ve sahibi değişmez. |
| BR-20 | Kullanıcı ilan oluşturduğunda kendi hesabına bağlı aktif adres seçer; ilan düzenlemede adres/fiyat değişikliği geçmiş kayıtların snapshot alanlarını değiştirmez. |

## Rezervasyon durum diyagramı
```mermaid
stateDiagram-v2
  [*] --> PENDING
  PENDING --> APPROVED: Sahip onayı
  PENDING --> REJECTED: Sahip reddi
  PENDING --> CANCELLED: Taraf iptali
  PENDING --> EXPIRED: Başlangıç günü geçti
  APPROVED --> CANCELLED: Teslim öncesi
  APPROVED --> IN_USE: PICKUP QR
  IN_USE --> RETURNED: RETURN QR
  RETURNED --> COMPLETED: Tamamlama
  COMPLETED --> [*]
  REJECTED --> [*]
  CANCELLED --> [*]
  EXPIRED --> [*]
```
APPROVED olup başlangıç sonunda teslim alınmamış kayıt otomatik CANCELLED (neden NO_PICKUP); bu geçiş geçmişe işlenir. Zamanlayıcı ve gerektiğinde API durum kontrolü tutarlı çalışmalı. Uyuşmazlık kendi durum alanına sahiptir (OPEN, IN_REVIEW, RESOLVED, REJECTED); kiralama tamamlanmış olsa da açılabilir.

## Örnek senaryo
Kiracı kamera için 14–17 Ocak seçer (3 gün); günlük 300 TL ise toplam 900 TL. Sahip onaylayınca bu tarihler bloklanır. 14 Ocak'ta QR ile teslim, 17 Ocak'ta iade; taraflar değerlendirme yapabilir. Örnek yalnız iş kuralını göstermek içindir; canlı veri değildir.
