# 02 — Fonksiyonel ve fonksiyonel olmayan gereksinimler

İlk analizdeki kapsam uzun vadeli hedeftir. 28.12.2026 tarihli temel sürümde PROMPT-13 v1.0 geçerlidir. [İzlenebilirlik matrisi](traceability-matrix.md) gerçek uygulama ve kontrol durumunu gösterir. Android üzerinde son kabul ve uzak sunucu kurulumu ayrı aşamadadır.

## REQ-001 — authentication
- Gereksinim: Kullanıcı kayıt olabilir; normalize e-posta benzersiz ve varsayılan rol KIRACI olmalıdır.
- İş kuralları: BR-01, BR-17
- Ekranlar: UI-02
- Veri: users, roles, user_roles
- Kabul (TEST-001): Geçerli kayıt 201; aynı e-posta (büyük/küçük harf farkıyla) 409; role=ADMIN girdisi 400; kısa parola 400.

## REQ-002 — authentication
- Gereksinim: Giriş, token yenileme ve çıkış güvenli olmalı; oturum sona erdiğinde giriş ekranına dönülmeli.
- İş kuralları: BR-17
- Ekranlar: UI-01, UI-13
- Veri: users, user_roles, role_permissions, refresh_tokens
- Kabul (TEST-002): Doğru parola giriş 200; yanlış parola 401; refresh rotasyonu, eski token 401; logout sonrası refresh 401; eşzamanlı refresh tek başarı.

## REQ-003 — user-management
- Gereksinim: Kullanıcı kendi profilini ve adreslerini yönetebilir; tam adres gizliliği korunur.
- İş kuralları: BR-15, BR-20
- Ekranlar: UI-12
- Veri: users, addresses
- Kabul (TEST-003): Profil düzenlenir; başka kullanıcının adresi 404; onay öncesi tam adres yok; bağlı açık rezervasyon adresi pasifleştirme 409.

## REQ-004 — role-management
- Gereksinim: KIRACI ürün sahibi rolünü etkinleştirebilir; yönetim rolleri ve permission merkezi admin kontrolüyle atanır.
- İş kuralları: BR-02, BR-14, BR-17
- Ekranlar: UI-12, UI-22
- Veri: users, roles, permissions, user_roles, role_permissions
- Kabul (TEST-004): Sahip rolü etkinleşir, kiracı rolü korunur; KIRACI admin atayamaz (403); son admin korunur; rol kaldırınca ilgili eski JWT isteği reddedilir.

## REQ-005 — product-management
- Gereksinim: Admin kategorileri oluşturur, düzenler, pasifleştirir; ilan sahibi aktif kategoriden seçer.
- İş kuralları: BR-16
- Ekranlar: UI-15, UI-16, UI-21
- Veri: categories, products
- Kabul (TEST-005): Admin kategori oluşturur; pasif kategori ilanda reddedilir; bağlı aktif ilanla kategori pasifleştirme 409.

## REQ-006 — product-management
- Gereksinim: Kullanıcı kategori, başlık, açıklama, günlük ücret, kendi teslim adresi ve en az bir fotoğraf girerek ilan oluşturup yayınlar.
- İş kuralları: BR-02, BR-03, BR-04, BR-15, BR-16, BR-20
- Ekranlar: UI-15
- Veri: products, addresses, categories, user_roles
- Kabul (TEST-006): Kayıtlı kullanıcı fotoğraflı ilan oluşturur; owner rolü ilk ilanda etkinleşir; geçersiz kategori, fotoğraf veya fiyat reddedilir; ilan ve fotoğraf keşfette görünür; tam adres keşif cevabında dönmez.

## REQ-007 — product-management
- Gereksinim: İlan fotoğrafı backend'de kalıcı saklanır ve yalnız aktif ürünün görsel endpointinden sunulur.
- İş kuralları: BR-16
- Ekranlar: UI-05, UI-15, UI-16
- Veri: product_images, products
- Kabul (TEST-007): JPG/PNG fotoğraf yüklenir; boş, bozuk, desteklenmeyen veya 5 MB üzeri dosya reddedilir; backend restart sonrası fotoğraf erişilebilir.

## REQ-008 — product-management
- Gereksinim: Keşfet/arama aktif ilanları sayfalı listeler; kategori, şehir, fiyat ve tarih filtreleri uygulanabilir.
- İş kuralları: BR-03, BR-05, BR-06, BR-15
- Ekranlar: UI-03, UI-04, UI-05
- Veri: products, categories, product_images, availability_blocks, reservations
- Kabul (TEST-008): Aktif ilan bulunur, HIDDEN görünmez; kombinasyon filtreleri uygulanır; boş sonuç ve API hata durumları; tam adres sızmaz.

## REQ-009 — product-management
- Gereksinim: Kullanıcı favoriye ekler, listeler ve çıkarır.
- İş kuralları: BR-16
- Ekranlar: UI-05, UI-06
- Veri: favorites, products
- Kabul (TEST-009): Aynı ürün iki kez eklenince tek kayıt; sadece kendi favorileri; çıkarınca listede görünmez.

## REQ-010 — reservation
- Gereksinim: Ürün sahibi tarih blokları ekler/listeler/siler; onaylı rezervasyonla çakışan blok reddedilir.
- İş kuralları: BR-05, BR-06, BR-19
- Ekranlar: UI-17
- Veri: availability_blocks, reservations, products
- Kabul (TEST-010): Blok eklenir; çakışan blok 409; diğer sahip 404; blok silinince uygunluk güncellenir.

## REQ-011 — reservation
- Gereksinim: Kiracı uygun tarih seçerek talep oluşturur; sunucu fiyatı ve adres snapshotlarını hesaplar.
- İş kuralları: BR-04, BR-05, BR-06, BR-07, BR-15, BR-20
- Ekranlar: UI-07, UI-09
- Veri: reservations, products, reservation_status_history, addresses
- Kabul (TEST-011): 3 gün × 300=900.00; aynı ürün sahibi kiralayamaz; ters/geçmiş tarih 400; fiyat değişse de snapshot sabit.

## REQ-012 — reservation
- Gereksinim: Sahip talebi onaylar/reddeder; iki eşzamanlı çakışan talep aynı anda onaylanamaz.
- İş kuralları: BR-06, BR-07
- Ekranlar: UI-09, UI-18
- Veri: reservations, products, availability_blocks, reservation_status_history
- Kabul (TEST-012): Eşzamanlı çakışan onaydan yalnız biri başarılı; bitiş=başlangıç çakışma sayılmaz; geçersiz durum 409.

## REQ-013 — reservation
- Gereksinim: Taraflar kayıt ve geçmişe erişir, teslim öncesi iptal edebilir; zaman aşımı otomatik işlenir.
- İş kuralları: BR-07, BR-08, BR-13, BR-15
- Ekranlar: UI-08, UI-09, UI-18
- Veri: reservations, reservation_status_history
- Kabul (TEST-013): Sadece taraf okuyabilir; IN_USE iptal 409; PENDING ve gelinmeyen APPROVED süre sonu kapanır; geçmiş oluşur.

## REQ-014 — handover
- Gereksinim: Kiracı rezervasyon ve işlem türüne özel 5 dk QR üretir; sahibi okutabilir, teslim durumuna geçilir.
- İş kuralları: BR-08, BR-09
- Ekranlar: UI-10, UI-09
- Veri: handovers, reservations, reservation_status_history
- Kabul (TEST-014): Doğru token başlama gününde IN_USE; süresi dolmuş/yanlış rol/yanlış tür/replay reddedilir; yeniden üret eskiyi iptal eder.

## REQ-015 — handover
- Gereksinim: İade QR onayı kiralamayı tamamlar; aynı token en fazla bir kez tüketilir.
- İş kuralları: BR-08, BR-09
- Ekranlar: UI-10, UI-09
- Veri: handovers, reservations, reservation_status_history
- Kabul (TEST-015): RETURN yalnız IN_USE; eşzamanlı iki onay tek başarı; RETURNED+COMPLETED geçmişi; başarısız doğrulamada durum değişmez.

## REQ-016 — review
- Gereksinim: Tamamlanan kiralamanın her tarafı karşı tarafı bir kez değerlendirir; puan 1–5.
- İş kuralları: BR-10
- Ekranlar: UI-11, UI-05
- Veri: reviews, reservations, users
- Kabul (TEST-016): COMPLETED review 201; ikinci review 409; puan 6 reddedilir; taraf olmayan 404; public yorumda rezervasyon detayı yok.

## REQ-017 — dispute
- Gereksinim: Taraf hasar ve uyuşmazlık kaydı açar; yalnız izinli süre/durum, bir açık dosya.
- İş kuralları: BR-11, BR-12
- Ekranlar: UI-19
- Veri: damage_reports, disputes, reservations
- Kabul (TEST-017): Geçerli hasar ve dosya açılır; ikinci açık dosya 409; 7 gün sonrası 409; farklı rezervasyon damageReportId reddedilir.

## REQ-018 — dispute
- Gereksinim: Moderatör dosyayı üstlenir ve gerekçeli çözüme ulaştırır; dosya mesajları erişim kurallarına tabidir.
- İş kuralları: BR-11, BR-12
- Ekranlar: UI-19, UI-23
- Veri: disputes, dispute_messages, damage_reports
- Kabul (TEST-018): Atanmamış moderatör çözemez; taraf ve atanmış moderatör mesaj yazabilir; kapanmış dosyaya yazma 409; çözüm hasar durumunu günceller.

## REQ-019 — notification
- Gereksinim: İşlem değişiklikleri ilgili kullanıcıya uygulama içi bildirim oluşturur; okunma durumu yönetilir.
- İş kuralları: BR-13
- Ekranlar: UI-20
- Veri: notifications, reservations, disputes
- Kabul (TEST-019): Onay/ret/teslim/iade/dosya değişiminde ilgili alıcıya bildirim; diğer alıcı erişimi 404; okundu işareti kalıcı.

## REQ-020 — reporting
- Gereksinim: Admin gerçek veriden durum dağılımı ve sözleşme tutarını görebilir; moderator ilan denetimi yapar.
- İş kuralları: BR-14, BR-18
- Ekranlar: UI-21, UI-23
- Veri: users, products, reservations, disputes
- Kabul (TEST-020): Bilinen test verisine göre sayılar doğru; kiracı dashboard 403; moderatör ilanı gizler, keşifte yok.

## REQ-021 — authentication
- Gereksinim: Korumalı API endpointleri permission ve kaynak sahipliği kontrolü yapar, mobil rota koruması backend ile tutarlıdır.
- İş kuralları: BR-02, BR-12, BR-15, BR-17
- Ekranlar: UI-01, UI-03, UI-22, UI-23
- Veri: users, roles, permissions, user_roles, role_permissions
- Kabul (TEST-021): Token yok 401; yanlış permission 403; diğer kullanıcının kaydı 404; role bağlı deep link güvenli yönlenir.

## REQ-022 — cross-cutting
- Gereksinim: En az 15 bağımsız ekran bulunur. Temel sürümün 19 ekranı için [rota listesini](05-ui-ux-guidelines.md) kullan. Veriye bağlı ekranlar gerçek API, yükleme, hata, tekrar deneme ve uygun boş liste davranışı sunar.
- İş kuralları: BR-03, BR-17
- Ekranlar: UI-01–UI-23
- Veri: ilgili 20 tablo
- Kabul (TEST-022): Android dar/geniş ekran testleri; boş liste gösterimi, ağ hatası ve tekrar dene; doğru rotaya geçiş.

## REQ-023 — cross-cutting
- Gereksinim: Uzak backend, PostgreSQL kalıcılığı, HTTPS ve Android çalışması uçtan uca gösterilir.
- İş kuralları: BR-17
- Ekranlar: UI-01–UI-23
- Veri: ilgili 20 tablo
- Kabul (TEST-023): İki cihaz farklı ağdan gerçek CRUD; restart sonrası veri/görsel kalıcı; Android APK ve HTTPS kontrolü.

## REQ-024 — cross-cutting
- Gereksinim: Kod üretiminden önce PDD dokümanı; prompt, kod değişikliği, test ve commit izlenebilir tutulur.
- İş kuralları: —
- Ekranlar: —
- Veri: —
- Kabul (TEST-024): Modül promptu ilgili REQ/BR/UI ve API’ye bağlanır; test gerçek sonucu kaydedilir; değişiklik için docs güncel.

## Fonksiyonel olmayan gereksinimler

| ID | Alan | Gereksinim | Kabul |
|---|---|---|---|
| NFR-001 | Güvenlik | TLS, gizli konfigürasyon, parola/token hash, rol/sahiplik, input doğrulama. | Geçersiz oturum 401, yetkisiz 403, kaynak 404, secret taraması; HTTPS demo. |
| NFR-002 | Veri bütünlüğü | FK, unique, check, transaction ve eşzamanlı rezervasyon/QR koruması. | Gerçek PostgreSQL integration testinde çakışan onay ve QR replay engellenir. |
| NFR-003 | Kullanılabilirlik | Türkçe, responsive, yükleniyor/boş/hata ekranları; retry ve alan hataları. | 23 ekran 360dp ve 600dp örnek genişliklerde taşma olmadan kontrol; erişim akışı. |
| NFR-004 | Bakım yapılabilirlik | Katmanlı mimari, modül sorumlulukları, DTO, migration, tutarlı hata gövdesi. | Kod incelemesi; migration boş DB ile çalışır; OpenAPI DTO kontratı tutarlı. |
| NFR-005 | Performans | Liste sayfalama, ilgili indeksler, maksimum 100 öğe; demo hedefi sıradan liste sorgularında 2 sn altında API yanıtı (ölçümle kontrol, garanti değil). | Demo veri seti ile gecikme ve sayfa boyutu kaydedilir; max size uygulanır. |
| NFR-006 | Gizlilik ve kalıcılık | En az kişisel veri, adres görünürlüğü, restart sonrası kalıcı DB/görsel. | Başka hesap adresi alamaz; logda sır yok; restart ile kullanıcı/ilan/görsel korunur. |
