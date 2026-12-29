# PDD geliştirme günlüğü

## 26.12.2026 — Aşama 1 / Gereksinim temeli v0.1
- Kullanıcı isteği: hocanın PDD duyurusuna göre seçilen RentLoop için yol haritası, ardından “aşama 1 e başlayalım”.
- Girdi: Flutter PDD proje duyurusu ve önceki RentLoop yol haritası (en az 15 tablo/ekran, online backend, auth, role, PDD).
- Yapay zekâ çıktısı: proje kapsamı, 24 fonksiyonel gereksinim, 6 NFR, 20 tablo ve ER diyagramı, 23 ekran ve navigasyon, rol matrisi, iş kuralları, API sözleşmesi, test, dağıtım, modül ve prompt dosyaları, traceability.
- Kararlar: Spring Boot modüler monolit, Android öncelik, gerçek ödeme yok, günlük ve bitiş hariç tarih, KIRACI + isteğe bağlı URUN_SAHIBI, QR 5 dk/tek kullanım, yerel geliştirme sonrası HTTPS. Bu kararlar tasarım önerisi, uygulama kodu yok.
- Gerçekleme prompt'ları: PROMPT-01–12 hazırlandı; hiçbiri henüz kod üretmek için çalıştırılmadı.
- Kod: yok (Aşama 1). Test: uygulama testi çalıştırılmadı.
- Commit: henüz yok. Repo'ya eklenince önerilen mesaj: docs: establish RentLoop PDD baseline.

## Sonraki kayıt şablonu
| Tarih | Prompt ID/sürüm | Gerçek prompt metni/yolu | REQ | Değişen kod | Test komutu ve sonucu | Commit | Not |
|---|---|---|---|---|---|---|---|
| — | — | — | — | — | — | — | — |

Değişiklikte önce gereksinim/iş kuralı sürümünü, sonra prompt sürümünü güncelle; gerçek kullanılan prompt'u sakla, geçmiş sonuçları silme.

## 26.12.2026 — Aşama 2 / altyapı iskeleti
- PROMPT-01 v0.1 referans alındı. Spring Boot Maven iskeleti (Java 21), PostgreSQL Compose, örnek konfigürasyon, health endpoint güvenlik kuralı ve ilk Flyway connectivity migration eklendi.
- Flutter SDK bu çalışma ortamında bulunmadığı için gerçek Flutter projesi üretilmedi; Windows makinede çalıştırılacak komutlar phase-2-setup.md'ye yazıldı.
- Java executable bulundu; Maven, Flutter, Android SDK, Docker ve PostgreSQL client burada görünmedi. Backend build/çalıştırma, emülatör, test ve uzak bağlantı doğrulanmadı.
- Gerçek commit: henüz yok. Aşama 2 altyapı dosyaları hazırlanıyor; PROMPT-01 tamamlandı işareti ancak yerel kurulum ve kullanıcı makinesindeki gerçek komut sonuçları sonrası verilecek.

## 26.12.2026 — Flutter açılışı ve RentLoop başlangıç çatısı
- Kullanıcı kendi Windows bilgisayarında Flutter projesini oluşturdu, bağımlılıkları ekledi ve Android API 37 emülatöründe varsayılan sayaç uygulamasının açıldığını bildirdi.
- Sonraki çalışma alanı değişikliği: Riverpod ProviderScope, GoRouter, RentLoop tema ve ana keşfet başlangıç ekranı; Dio ile /actuator/health kontrolü. Android emülatör için API host varsayılanı 10.0.2.2:8080. Debug manifestinde yalnız debug build için cleartext izni var; release için HTTPS gerekir.
- Yeni UI/provider kodu kullanıcı makinesinde henüz denenmedi. Test/analyzer/build sonucu bu oturumda yok. Aşama 2 son kabulü için yeni dosyaları kullanıcının projesine aktarıp çalıştırmak gerekiyor.

## 26.12.2026 — PROMPT-02 / veritabanı migration başlangıcı
- V2__create_rentloop_schema.sql eklendi: 20 tablo, FK/CHECK/UNIQUE, sorgu indeksleri, QR ve açık uyuşmazlık partial unique indexleri, 4 rol ve permission seed'i, üç kategori.
- Kullanıcının gerçek PostgreSQL'inde henüz çalıştırılmadı; entity/repository katmanı henüz eklenmedi. Migration başarıyla uygulandı denemez.
- Sonraki kontrol: dosyayı backend kaynak ağacına aktar, uygulamayı başlat; Flyway logunu gör. PostgreSQL hata verirse ilk ERROR/SQLSTATE satırını düzelt.
- PROMPT-02 devam ediyor, testler çalıştırılmadı.

## 26.12.2026 — Flyway otomatik yapılandırma düzeltmesi
- Kullanıcının backend logunda PostgreSQL bağlantısı başarılı, ancak Flyway logları/History yoktu.
- Spring Boot 4 için backend pom.xml'de Flyway modülünü etkinleştiren `spring-boot-starter-flyway` eksikti. Bu starter eklendi; `flyway-database-postgresql` dependency korundu.
- Önceki pom'daki `flyway-core` bağımlılığı starter ile değiştirildi. Kullanıcının makinesinde Maven reload ve restart sonrası Flyway V1/V2 çalışması beklenir; henüz o makinede doğrulanmadı.

## 26.12.2026 — V2 permission seed düzeltmesi
- Kullanıcının Flyway logu SQLSTATE 23505 gösterdi: permissions.code OWNER_ACTIVATE duplicate.
- V2 permission seed'inde yinelenen satır kaldırıldı. V2 daha önce başarısız oldu; PostgreSQL transactional DDL ile genellikle migration rollback olur, düzeltilmiş V2 yeniden çalıştırılabilir. Kullanıcı DB'sindeki gerçek Flyway status henüz görülmedi.
- Test/DB uygulaması bu ortamda çalıştırılmadı; kullanıcı tarafında yeniden başlatma sonucu bekleniyor.


## 26.12.2026 — PROMPT-05 / kategori listeleme ve Flutter katman ayrımı
- Backend'de aktif kategori listeleme endpoint'i `GET /api/v1/categories` eklendi; CATALOG_READ yetkisi access token üzerinden kontrol ediliyor.
- Flutter ana ekranı kategorileri Dio → API service → repository → Riverpod provider → screen akışıyla yüklüyor; loading, error/retry ve empty durumları var. Access token her API isteğine ekleniyor.
- Flutter kaynakları core, models, services, repositories, providers, screens ve widgets dizinlerine ayrıldı.
- Çalışma alanında Flutter SDK/Maven projesi bulunmadığından build veya test çalıştırılmadı; kullanıcı makinesinde doğrulama bekliyor.

## 26.12.2026 — PROMPT-05 / ürün listesi ve detay
- Backend'e `GET /api/v1/products` (aktif ilanlar, kategori/metin filtresi ve sayfalama) ve `GET /api/v1/products/{id}` eklendi; katalog okuma yetkisi SecurityConfig üzerinde korunuyor.
- Flutter'da kategori seçimi ürün listesine bağlandı; API service, repository, Riverpod provider, loading/error/empty durumları ve ürün detay ekranı eklendi.
- Ürün ekleme ve kiralama talebi bu adımın dışında. Kullanıcı makinesinde Flutter/Backend doğrulaması henüz yapılmadı; burada test veya build çalıştırılmadı.

## 26.12.2026 — PROMPT-05 / ilan oluşturma
- Flutter'da kategori, başlık, açıklama, günlük ücret, il/ilçe ve teslim adresi alanları olan ilan oluşturma ekranı eklendi; form backend'e gönderiliyor ve başarıda ilgili ürün listesi yenileniyor.
- Backend `POST /api/v1/owner/products` ile kullanıcı kimliğini access token'dan alıyor, adres ve ACTIVE ilanı tek transaction'da kaydediyor. İlk ilanı oluşturan KIRACI'ya URUN_SAHIBI rolü atanıyor; ilan oluşturma yetkisi OWNER_ACTIVATE/PRODUCT_OWN_WRITE ile sınırlandırıldı.
- Temel kapsam için görsel ekleme bu sürüm dışında bırakıldı ve PDD gereksinimleri güncellendi. Build/test çalıştırılmadı; kullanıcı makinesinde doğrulama bekliyor.

## 28.12.2026 — PROMPT-05 v0.2 / fotoğraflı ilan
- Kullanıcı ilan akışını kontrol etti ve ürün fotoğrafı eklenmesini istedi.
- Flutter ilan formuna galeriden JPG/PNG seçme, önizleme ve multipart gönderim eklendi. Ürün listesi ve detay fotoğraf baytlarını yetkili API üzerinden alıp gösteriyor.
- Backend multipart sınırını 5 MB olarak ayarlıyor; dosya imzasını doğruluyor, dosyayı `backend/uploads/products` altında saklıyor ve `product_images` metadata kaydını ilan transaction'ına bağlıyor. Ürün fotoğrafı endpoint'i yalnız aktif ilan ve aktif adrese bağlı görseli sunuyor.
- PROMPT-05 v0.2, REQ-006/007 ve API/test/UI dokümanları güncellendi. Çalışma kopyasında `mobile/pubspec.yaml` olmadığı için `image_picker` bağımlılığı burada eklenemedi; kullanıcı `mobile` dizininde `flutter pub add image_picker` çalıştırmalı. Build/test çalıştırılmadı; kullanıcı makinesinde kontrol bekliyor.

## 28.12.2026 — PROMPT-05 / ilan fotoğrafı
- İlan oluşturma ekranına galeriden JPG/PNG fotoğraf seçme ve önizleme eklendi; multipart olarak backend'e gönderiliyor.
- Backend fotoğrafın gerçek dosya imzasını ve 5 MB sınırını kontrol ediyor, dosyayı `backend/uploads/products` altında saklıyor ve `product_images` tablosuna metadata yazıyor. Aktif ilan oluşturulurken fotoğraf aynı akışta zorunlu.
- Ürün listesinde kapak fotoğrafı, detayda ürün fotoğrafı gösteriliyor. İlgili REQ, BR, API ve test dokümanları güncellendi. `mobile/pubspec.yaml` çalışma kopyasında bulunmadığından kullanıcı `mobile` klasöründe `flutter pub add image_picker` çalıştırmalı. Build/test sonucu yok; kullanıcı makinesinde doğrulama bekliyor.

## 28.12.2026 — PROMPT-05 v0.3 / favoriler
- Backend'e kullanıcı kimliğini access token'dan alan `GET /api/v1/me/favorites`, idempotent `PUT /api/v1/me/favorites/{productId}` ve `DELETE /api/v1/me/favorites/{productId}` uçları eklendi. Favori izni SecurityConfig'te zorunlu; ürün detay cevabı oturum sahibinin favori durumunu içeriyor.
- Flutter ürün detayına favori ekle/çıkar düğmesi ve backend'den yüklenen Favoriler ekranı eklendi. Liste için loading, error/retry ve empty durumları; favoriden çıkarma ve ekran yenileme akışı var.
- Favorites tablosu mevcut migration'da bulunduğundan yeni veritabanı migration'ı gerekmedi. PROMPT-05 v0.3, modül tanımı, TEST-009 ve traceability kaydı güncellendi.
- Kullanıcı favoriler aşamasını başarılı olarak doğruladı. Belirli test komutu veya ayrı test raporu paylaşılmadığından log yalnızca kullanıcı doğrulamasını kaydeder.

## 28.12.2026 — PROMPT-06 v0.2 / basit kiralama talebi
- Flutter'a tarih aralığı seçimi, ücret özeti, kiralama isteği ve “Kiralamalarım” ekranı eklendi. Ürün sahibi gelen talepleri bu ekranda onaylayıp reddedebilir.
- Backend rezervasyon oluştururken başlangıç/bitiş sınırını, 30 günlük üst sınırı ve kendi ilanını kiralama kuralını kontrol eder; günlük ücret, toplam ve adres bilgilerini sunucudan snapshot olarak yazar. Ürün sahibi kararı yalnız PENDING talepte uygulanır; onay işlemi ürün satırını kilitleyip blok/APPROVED/IN_USE çakışmalarını yeniden denetler.
- PROMPT-06 v0.2, API/modül, TEST-011/012 ve traceability kayıtları güncellendi. Blok CRUD, iptal/süre aşımı, QR ve bildirim kapsam dışı bırakıldı.
- Derleme ve test çalıştırılmadı; kullanıcı makinesinde doğrulama bekliyor.

## 28.12.2026 — Kiralamalar ekranı ayrımı
- Kullanıcı isteğiyle Kiralamalar ekranı üç sekmeye ayrıldı: İlanlarım, Kiralamalarım ve Gelen talepler. Kiralama talebi gönderildikten sonra Kiralamalarım sekmesi açılır.
- `GET /api/v1/owner/products` eklendi; yalnız oturum sahibinin ilanlarını sayfalı döndürür. Rezervasyon istekleri kiracı ve ürün sahibi akışlarında ayrı provider/veri listeleriyle gösterilir. Kiracı veya owner rolüne sahip kullanıcı kendi ilan sekmesini görebilir.
- Derleme ve test çalıştırılmadı; güncel ekran kullanıcı makinesinde doğrulama bekliyor.

## 28.12.2026 — PROMPT-13 v1.0, temel sürümün 1–7. adımları

[İstek ve kabul senaryoları](prompts/13-temel-akislar.md) kod değişikliğinden önce kaydedildi. Başlangıç sürümü Kiralamalar Ayrımı paketidir. [Matris](traceability-matrix.md) ilgili sınıf ve ekranları gösterir. Proje kopyasında Git geçmişi bulunmadığından commit numarası üretilmedi.

- İlan, kiracı ve sahip kayıtları oturum kimliğine göre ayrıldı. Profil, kayıtlı adres, kiralama geçmişi ve iptali, müsaitlik, uygulama içi bildirim, arama, yönetici kategori ve rol işlemleri bağlandı. Rol ve sahiplik kontrolleri sunucuda çalışır.
- İlk sürümün 23 ekranlık uzun vadeli tasarımı saklandı. Bu sürümde 19 ayrı ekran var. Yeni şema veya mobil bağımlılık eklenmedi. Rol eşleştirmeleri V2 içindedir.
- Java 21 ile 51 üretim kaynak dosyası doğrudan derlendi. PostgreSQL 16 üzerinde V1 ile V2 ayrı bir boş veritabanına uygulandı. 20 uygulama tablosu ve bir kurulum işaret tablosu oluşturuldu.
- Üç geçici hesapla servis ve veri erişimi katmanlarında 40 denetim geçti. Hesap ayrımı, izinsiz erişim, adresin ne zaman göründüğü, onay, ret, iptal, geçmiş, bildirim, tarih aralığı, süre sonu, kategori ve rol kontrol edildi. İki eşzamanlı onaydan biri başarılı oldu, diğeri çakışma hatası verdi.
- Gerçek Spring Security filtre zinciri, Spring MVC ve PostgreSQL ile 23 MockMvc yanıt kodu kontrolü geçti. Testler oturum açmış istekleri denemek için geçici hesaplara TokenService ile erişim belirteci oluşturdu. Denetimler arasında eksik oturumda 401, yetkisiz istekte 403, başka tarafın kiralama detayında 404, geçersiz adreste 400 ve aynı belirteçle yönetici yetkisinin kaldırılması vardır.
- Flutter 3.50.4 ve Dart 3.14.4 ile ayrı çalışma kopyasında analiz tamamlandı. Sıfır hata ve sıfır uyarı, mevcut Flutter Material içe aktarımına ait 25 bilgi mesajı kaldı. Kod daha eski Flutter kurulumuyla uyum için mevcut içe aktarımları korur. Linux x64 için debug Flutter bundle derlendi.
- Geçici Flutter widget testleri örnek API yanıtlarıyla 320 × 640, 360 × 720 ve 430 × 920 boyutlarında çalıştırıldı. Dar ekrandaki başlık ve bağlantı taşmaları düzeltildi. Üç test de 19 rotayı, kiralama sekmelerini, oturum geçişini ve yönetim rotasının engellenmesini geçti.
- Kontrollerde kullanılan geçici test araçları ve SDK dosyaları dağıtım paketine dahil edilmedi. Sağlanan kaynakta Windows projesinin pubspec.yaml dosyası bulunmadığı için geçici kopyada bildirilen paket sürümleri ve uyumlu eklentiler kullanıldı. Maven bağımlılık çözümü tamamlanmadı. Spring Boot sunucusunun tam açılışı, gerçek HTTP üzerinden mobil oturum, Android SDK, emülatör ve galeri sınanmadı. Son kabul, APK ve yayınlama 8. aşamada kaldı.
