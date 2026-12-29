# PROMPT-13 v1.0 — Kiralama, profil ve yetkiler

28.12.2026 • PROMPT-03, 04, 05, 06 ve 10'un bu sürümde uygulanacak bölümleri

Kullanıcının isteği

> ben hepsini tek seferde istiyorum bunu yaparken kodları dikkatlice incele olabildiğince hata çıkma ihtimalini minimuma indir ve bana zip halinde yaptığın değişiklikleri ver

Önceki karar gereği 1–7. adımları aynı sürümde birleştir. Kaynak olarak Kiralamalar ekranının üç sekmeli sürümünü kullan. Sınıfları mevcut controller, service, repository ve DTO yapısına, Flutter katmanlarını 03'e göre düzenle. 04'teki V2 şemasını kullan. 06'daki izinler her istekte yeniden denetlensin. 07'deki tarih ve adres kurallarını koru. Kullanıcı kimliği yalnız doğrulanmış oturumdan alınsın.

| Adım | Görev ve kabul senaryosu | Bağlantı |
|---|---|---|
| 1 | A'nın ilanını B kiralasın. A yalnız kendi ilanını ve gelen talebi, B yalnız kendi gönderdiği talebi görsün. Aynı cihazda hesap değişince kişisel listeler yenilensin. | REQ-006/011/012, TEST-011/012 |
| 2 | Profilde ad ve telefon değişsin, e-posta sabit kalsın. Adres ekle, düzenle, pasifleştir, ilanda seç. Başka hesaba ait adres 404, açık işlemde adres değişikliği 409. | REQ-002/003, BR-15/20, TEST-003 |
| 3 | Bekleyen veya teslim alınmamış onaylı kaydı yalnız taraflardan biri iptal edebilsin. Onay, ret ve iptal geçmişi iki tarafta aynı olsun. Kapanan kayıtta işlem 409 olsun. | REQ-013, BR-07/13/15, TEST-013 |
| 4 | Sahip kiralamaya kapalı aralık ekleyip kaldırsın. Aynı ürünün satır kilidini kullan. Onaylı kiralama ile kesişim 409, ardışık günler serbest. | REQ-010/011/012, BR-05/06/19, TEST-010/012 |
| 5 | Yeni talep ve kararda karşı tarafa bildirim yaz. Okundu işareti kalıcı olsun. Bildirimden ilgili detaya git. Başka hesabın bildirimi 404 olsun. | REQ-019, BR-13, TEST-019 |
| 6 | Kiracı, sahip ve yönetici menüleri, rotaları ve API işlemlerini izinle sınırla. Yönetici kategori oluşturup düzenlesin. Aktif ilan varken pasifleştirme 409, normal kullanıcıya yönetim 403 olsun. | REQ-004/005/021, TEST-004/005/021 |
| 7 | En az 15 anlamlı mobil ekranı rota ve işleviyle kaydet. Sekme ve diyalogları ayrıca sayma. Hata, boş ve yükleme durumlarını göster. | REQ-022/024, TEST-022/024 |

8. aşamadaki genel teslim testleri, dağıtım ve APK hazırlığı bu paketin dışında. QR, değerlendirme, uyuşmazlık ve ileri yönetim ekranları ilk tasarımda kalır. Önceki prompt sürümlerini sakla. Geliştirme günlüğü ve izlenebilirlik tablosunda yalnız yapılan kontrolleri doğrulanmış göster.
