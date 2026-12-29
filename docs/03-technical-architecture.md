# 03 — Teknik mimari

## Teknolojiler
Flutter, Dart, Riverpod, Dio, GoRouter; Spring Boot, Java 21, Maven, Spring Web, Validation, Security, Data JPA, PostgreSQL driver, Flyway; OpenAPI/Swagger; JUnit 5, Mockito, Flutter Test. Sürüm numaraları ve paket uyumluluğu kurulum sırasında doğrulanıp sabitlenecek.

```mermaid
flowchart TD
  A[Flutter Android] -->|HTTPS REST JSON| B[Spring Boot]
  B --> C[Authentication ve Authorization]
  B --> D[İlan ve rezervasyon modülleri]
  B --> E[Teslimat ve iade]
  B --> F[Moderasyon ve raporlama]
  C --> G[(PostgreSQL)]
  D --> G
  E --> G
  F --> G
  D --> H[Kalıcı görsel deposu]
```

## Backend
```text
backend/src/main/java/com/rentloop/
  common/           errors, security, config
  auth/
  user/
  role/
  catalog/          category, product, image, availability, favorite
  reservation/
  handover/
  review/
  dispute/
  notification/
  reporting/
```
Her modül gerektiğinde entity, repository, service, controller, dto alt paketleri içerebilir. Controller HTTP ve DTO doğrulamasından sorumlu; service iş kuralı ve transaction; repository veri erişimi. Entity'ler API yanıtı değildir. Modüller servis katmanı üzerinden koordine edilir; döngüsel bağımlılık oluşturulmaz.

## Flutter
```text
mobile/lib/
  core/           config, network, errors, routing, theme, secure storage
  models/         DTO ve enumlar
  services/       Dio API client
  repositories/   veri erişimi
  providers/      Riverpod state
  screens/        feature bazlı ekranlar
  widgets/        ortak UI
```
UI → provider → repository → API service → backend. JSON dönüştürme repository/model katmanında. Korumalı rotalar oturuma ve role göre açılır; backend her isteği yeniden denetler. Router ve API base URL merkezi konfigurasyonla yönetilir.

## Standartlar
- İngilizce sınıf/alan/adlandırma; kullanıcı arayüzü Türkçe. API camelCase; SQL snake_case.
- DTO validasyonu; tek tip hata gövdesi (08); listeleme sayfalı.
- Flyway migration; production ortamında JPA schema otomatik güncelleme kapalı, validate.
- Zaman damgası UTC (timestamptz); tarih aralığı Europe/Istanbul yerel takvim tarihi. Ücret numeric/BigDecimal, float kullanılmaz; JSON'da fiyatlar iki ondalıklı string.
- Kritik değişiklikler transaction: rezervasyon onay, müsaitlik bloklama, QR tüketme, rol değiştirme.
- Ürün satırı kilidi ile aynı ürünün onay ve blok işlemlerini seri hale getir; onay sırasında çakışma sorgusu transaction içinde. Kaynak erişimleri, durum geçişleri ve validasyon test edilmeli.
- Gizli değerler environment variable. Flutter tokenları güvenli depolama; loglarda token/şifre/QR ve adres bulunmaz.
- Görseller backend'e multipart yüklenir; kalıcı volume veya nesne deposu. Veritabanında yalnız nesne anahtarı ve metadata. Görsel türü/içeriği ve boyutu denetlenir; erişim ilan durumu ve kaynak sahipliğine göre.
- Docker dağıtımı, HTTPS reverse proxy veya yönetilen platform TLS; DB internetten açık olmayacak. Tek backend yeterli, gateway zorunlu değil.
