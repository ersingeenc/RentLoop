# Aşama 2 — Kurulum durumu ve yerel çalıştırma

## Bu çalışma alanında oluşturulanlar
- `backend/`: Maven Spring Boot iskeleti (Java 21, REST, Validation, JPA, Security, PostgreSQL, Flyway, Actuator).
- `compose.yaml`: Yerel PostgreSQL 17 servisi ve kalıcı named volume.
- `.env.example`: yalnızca yerel örnek ayarlar; repoda sır yok.
- İlk Flyway migration yalnızca DB bağlantısını doğrulayan marker tablosu içeriyor. 20 iş tablosu Aşama 3 / PROMPT-02 kapsamında eklenecek.
- Spring Security bu altyapı aşamasında yalnız health endpointini anonim bırakıyor. Gerçek kimlik doğrulama Aşama 3 / PROMPT-03.

## Makinede çalıştırma
Gerekenler: Java 21, Maven 3.6.3+, Docker Desktop (Compose v2), Flutter stable + Android SDK/emülatör. Java bulundu; mevcut çalışma ortamında Flutter, Maven ve Android SDK görünmüyor. Bu çalışma alanı senin Windows bilgisayarın olmadığı için burada Android emülatöründe çalıştırma/IDE kontrolü yapılamadı.

1. RentLoop klasöründe PostgreSQL'i başlat:
   ```powershell
   docker compose up -d postgres
   docker compose ps
   ```
2. Backend'i IntelliJ IDEA'da `RentLoop/backend/pom.xml` üzerinden aç; Maven projesi olarak yükle. Run config main class: `com.rentloop.RentLoopApplication`. Environment variable gerekmez (yerel compose örnek varsayılanlarıyla eşleşir).
3. Spring Boot uygulamasını başlat. IntelliJ HTTP Client veya tarayıcıdan `http://localhost:8080/actuator/health` çağır. Beklenen altyapı cevabı: status UP. Bu, iş API'sinin hazır olduğu anlamına gelmez.
4. Flutter SDK olan Windows makinede RentLoop dizininden:
   ```powershell
   flutter create --org com.rentloop --platforms android mobile
   cd mobile
   flutter pub add flutter_riverpod dio go_router flutter_secure_storage
   ```
   IntelliJ'de Flutter/Dart eklentileriyle mobile klasörünü aç. `flutter doctor -v`, `flutter emulators`, `flutter devices` ile kendi makinedeki Android toolchain'i kontrol et. Gerekirse Android Studio SDK Manager'da SDK/command-line tools ve bir Android emulator kur. Bu ortamda Flutter init çalıştırılamadığı için Flutter'ın ürettiği android Gradle dosyaları elle uydurulmadı.
5. Flutter iskeleti oluşunca API base URL (emülatör local için Android emulator host gateway; fiziksel cihaz için bilgisayarın LAN IP'si) yapılandırılacak. Online/uzak adres Aşama 10'da HTTPS deploy ile değişir.
6. İlk doküman commit'inden sonra altyapı değişikliklerini ayrı commit et.

## Kontrol notu
Bu çalışma alanında Java executable görüldü, ama Java sürüm çıktısı, Maven, Flutter, Docker ve PostgreSQL client mevcut değil/henüz doğrulanmadı. Önceki cevapta kullanıcının bu araçları kurduğu varsayılmıştı; burada doğrulanmış saymıyoruz. Build, test, emulator ve canlı backend doğrulaması yapılmadı. Bu rapor yalnız altyapı dosyalarının hazırlanmasını kapsar.

## RentLoop mobil başlangıç çatısı (sonraki Aşama 2 adımı)
`mobile/lib` altında ProviderScope, GoRouter, tema, RentLoop keşfet başlangıcı ve Dio health kontrolü eklenmiştir. Android emulator için varsayılan backend adresi `http://10.0.2.2:8080` (emulator içinden bilgisayar localhost'u). Windows desktop'ta `localhost:8080`. Başka host gerekiyorsa `--dart-define=API_BASE_URL=http://HOST:8080` kullan. Release ortamında HTTPS URL kullan. Debug manifest cleartext iznini yalnız Android debug build için tanımlar.

Bu çalışma alanında Flutter SDK bulunmadığından yeni Dart dosyaları burada analyze/run edilmedi. Kullanıcının Windows projesine dosyalar aktarılınca `cd mobile; flutter pub get; flutter run -d emulator-5554` ile dene; uygulama backend health UP durumunu göstermeli. Önce backend'i çalıştır.
