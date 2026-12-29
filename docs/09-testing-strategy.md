# 09 — Test stratejisi ve kabul kriterleri

**Durum:** Planlandı; hiçbir uygulama testi bu aşamada çalıştırılmadı.

## Katmanlar
- JUnit 5 + Mockito: service doğrulama, fiyat hesabı, rol/sahiplik ve durum geçişleri.
- Spring Boot integration: gerçek PostgreSQL (test container veya ayrı test DB); Flyway migration, REST, Security ve transactional concurrency. H2 ile PostgreSQL'e özgü testlerin ikame edilmemesi.
- Flutter unit: model dönüşümü, duration/fiyat gösterimi, state/repository; widget: formlar, hata/loading/empty, permission rotaları; integration: iki kullanıcı ana iş akışı.
- Uzak ortam ve Android smoke test: gerçek uçtan uca, token, veri kalıcılığı, QR kamera. Test hesabı ve veri sentetik.
- Her test için beklenen ve gerçekleşen sonuç, komut, tarih, commit; başarısızlık halinde issue ve tekrar test. Testler geçmeden modül tamamlandı sayılmaz.

| Test ID | REQ | Senaryo / beklenen sonuç | Tür | Durum |
|---|---|---|---|---|
| TEST-001 | REQ-001 | Geçerli kayıt 201; aynı e-posta (büyük/küçük harf farkıyla) 409; role=ADMIN girdisi 400; kısa parola 400. | Birim + API entegrasyon | Planlandı |
| TEST-002 | REQ-002 | Doğru parola giriş 200; yanlış parola 401; refresh rotasyonu, eski token 401; logout sonrası refresh 401; eşzamanlı refresh tek başarı. | Birim + API entegrasyon | Planlandı |
| TEST-003 | REQ-003 | Profil düzenlenir; başka kullanıcının adresi 404; onay öncesi tam adres yok; bağlı açık rezervasyon adresi pasifleştirme 409. | Birim + API entegrasyon | Planlandı |
| TEST-004 | REQ-004 | Sahip rolü etkinleşir, kiracı rolü korunur; KIRACI admin atayamaz (403); son admin korunur; rol kaldırınca ilgili eski JWT isteği reddedilir. | Birim + API entegrasyon | Planlandı |
| TEST-005 | REQ-005 | Admin kategori oluşturur; pasif kategori ilanda reddedilir; bağlı aktif ilanla kategori pasifleştirme 409. | Birim + API entegrasyon | Planlandı |
| TEST-006 | REQ-006 | Oturumlu kullanıcı zorunlu JPG/PNG fotoğrafla ilan oluşturur; ilk ilan owner rolünü atar; kategori/fiyat validasyonu çalışır; tam adres listede görünmez. | Birim + API entegrasyon + Flutter | Kod eklendi; kullanıcı makinesinde doğrulama bekliyor |
| TEST-007 | REQ-007 | JPG/PNG görsel yüklenir ve ürün listesi/detayında görünür; bozuk veya 5 MB üstü dosya reddedilir; backend restart sonrası saklanan görsel erişilir. | API entegrasyon + Flutter | Kod eklendi; kullanıcı makinesinde doğrulama bekliyor |
| TEST-008 | REQ-008 | Aktif ilan bulunur, HIDDEN görünmez; kombinasyon filtreleri uygulanır; boş sonuç ve API hata durumları; tam adres sızmaz. | Birim + API entegrasyon | Planlandı |
| TEST-009 | REQ-009 | Aynı ürün iki kez eklenince tek kayıt; sadece kendi favorileri; çıkarınca listede görünmez. | Birim + API entegrasyon | Kullanıcı aşamayı başarılı olarak doğruladı; test komut/ayrıntı sonucu bildirilmedi |
| TEST-010 | REQ-010 | Blok eklenir; çakışan blok 409; diğer sahip 404; blok silinince uygunluk güncellenir. | PostgreSQL eşzamanlılık + API | Planlandı |
| TEST-011 | REQ-011 | 3 gün × 300=900.00; aynı ürün sahibi kiralayamaz; ters/geçmiş tarih 400; fiyat değişse de snapshot sabit. | Birim + API entegrasyon + Flutter | Kod eklendi; kullanıcı makinesinde doğrulama bekliyor |
| TEST-012 | REQ-012 | Çakışan onaylardan yalnız biri başarılı; bitiş=başlangıç çakışma sayılmaz; geçersiz durum 409. | PostgreSQL eşzamanlılık + API | Kod eklendi; kullanıcı makinesinde doğrulama bekliyor |
| TEST-013 | REQ-013 | Sadece taraf okuyabilir; IN_USE iptal 409; PENDING ve gelinmeyen APPROVED süre sonu kapanır; geçmiş oluşur. | Birim + API entegrasyon | Planlandı |
| TEST-014 | REQ-014 | Doğru token başlama gününde IN_USE; süresi dolmuş/yanlış rol/yanlış tür/replay reddedilir; yeniden üret eskiyi iptal eder. | Birim + API entegrasyon | Planlandı |
| TEST-015 | REQ-015 | RETURN yalnız IN_USE; eşzamanlı iki onay tek başarı; RETURNED+COMPLETED geçmişi; başarısız doğrulamada durum değişmez. | PostgreSQL eşzamanlılık + API | Planlandı |
| TEST-016 | REQ-016 | COMPLETED review 201; ikinci review 409; puan 6 reddedilir; taraf olmayan 404; public yorumda rezervasyon detayı yok. | Birim + API entegrasyon | Planlandı |
| TEST-017 | REQ-017 | Geçerli hasar ve dosya açılır; ikinci açık dosya 409; 7 gün sonrası 409; farklı rezervasyon damageReportId reddedilir. | Birim + API entegrasyon | Planlandı |
| TEST-018 | REQ-018 | Atanmamış moderatör çözemez; taraf ve atanmış moderatör mesaj yazabilir; kapanmış dosyaya yazma 409; çözüm hasar durumunu günceller. | Birim + API entegrasyon | Planlandı |
| TEST-019 | REQ-019 | Onay/ret/teslim/iade/dosya değişiminde ilgili alıcıya bildirim; diğer alıcı erişimi 404; okundu işareti kalıcı. | Birim + API entegrasyon | Planlandı |
| TEST-020 | REQ-020 | Bilinen test verisine göre sayılar doğru; kiracı dashboard 403; moderatör ilanı gizler, keşifte yok. | Birim + API entegrasyon | Planlandı |
| TEST-021 | REQ-021 | Token yok 401; yanlış permission 403; diğer kullanıcının kaydı 404; role bağlı deep link güvenli yönlenir. | Birim + API entegrasyon | Planlandı |
| TEST-022 | REQ-022 | Android dar/geniş ekran testleri; boş liste gösterimi, ağ hatası ve tekrar dene; doğru rotaya geçiş. | Flutter widget/E2E + cihaz | Planlandı |
| TEST-023 | REQ-023 | İki cihaz farklı ağdan gerçek CRUD; restart sonrası veri/görsel kalıcı; Android APK ve HTTPS kontrolü. | Flutter widget/E2E + cihaz | Planlandı |
| TEST-024 | REQ-024 | Modül promptu ilgili REQ/BR/UI ve API’ye bağlanır; test gerçek sonucu kaydedilir; değişiklik için docs güncel. | Doküman denetimi | Planlandı |
| TEST-NFR-001 | NFR-001 | Geçersiz oturum 401, yetkisiz 403, kaynak 404, secret taraması; HTTPS demo. | Teknik kabul | Planlandı |
| TEST-NFR-002 | NFR-002 | Gerçek PostgreSQL integration testinde çakışan onay ve QR replay engellenir. | Teknik kabul | Planlandı |
| TEST-NFR-003 | NFR-003 | 23 ekran 360dp ve 600dp örnek genişliklerde taşma olmadan kontrol; erişim akışı. | Teknik kabul | Planlandı |
| TEST-NFR-004 | NFR-004 | Kod incelemesi; migration boş DB ile çalışır; OpenAPI DTO kontratı tutarlı. | Teknik kabul | Planlandı |
| TEST-NFR-005 | NFR-005 | Demo veri seti ile gecikme ve sayfa boyutu kaydedilir; max size uygulanır. | Teknik kabul | Planlandı |
| TEST-NFR-006 | NFR-006 | Başka hesap adresi alamaz; logda sır yok; restart ile kullanıcı/ilan/görsel korunur. | Teknik kabul | Planlandı |

## Uçtan uca sunum akışı
1. Admin ve moderatör hesapları güvenli seed/atama ile hazır; kiracı kayıt, sahip rolü aktivasyonu.
2. Sahip adres ve fotoğraflı kamera ilanı oluşturup ACTIVE yapar; kiracı keşfeder, favoriye alır.
3. Kiracı tarih aralığı için talep oluşturur, sahip onaylar; ikinci çakışan talep onaylanmaz.
4. Kiracı QR üretir, sahip okutur (PICKUP); aynı QR tekrar denenir ve reddedilir. RETURN ile tamamlanır (demo başlangıç tarihi kontrollü seçilir).
5. Taraflar değerlendirme ve hasar/uyuşmazlık açar; moderatör üstlenip karar verir; bildirimler görüntülenir.
6. Admin rapor görüntüler; kiracı admin endpoint'ine erişemez. İki ayrı cihaz/ağ üzerinden uzak API ile dene.
7. Test kayıtları, ekranlar, migration listesi, OpenAPI ve commitleri sun.

## Test kaydı şablonu
| Test | Komut / cihaz | Gerçek sonuç | Kanıt | Commit | Tarih |
|---|---|---|---|---|---|
| TEST-... | Henüz yok | Çalıştırılmadı | — | — | — |
