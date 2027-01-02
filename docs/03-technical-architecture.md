# RentLoop Teknik Mimari

## Genel yapı

RentLoop; Flutter mobil istemcisi, Spring Boot REST API ve PostgreSQL veritabanından oluşur. Mobil istemci internet üzerinden HTTPS ile backend'e erişir. Görsel dosyaları backend depolama katmanında, ürün ve görsel metadata'sı PostgreSQL'de tutulur.

## Flutter

- `core`: HTTP istemcisi, yönlendirme, tema ve güvenlik yardımcıları.
- `models`: API JSON verilerinin Dart karşılıkları.
- `services`: Dio ile endpoint çağrıları.
- `repositories`: ekranların veri kaynağına erişim sınırı.
- `providers`: Riverpod ile oturum, katalog, hesap ve yönetim durumları.
- `screens`: auth, home, catalog, reservation, profile, notification ve admin ekranları.
- `widgets`: RentLoop marka bileşenleri ve ortak UI parçaları.

İstek zinciri `Screen → Riverpod Provider → Repository → API Service → Dio → Spring Boot` biçimindedir. API adresi `--dart-define=API_BASE_URL=...` ile verilebilir. Android emülatörünün yerel backend adresi varsayılan olarak `10.0.2.2:8080`.

## Backend

Spring Boot modüler monolit; `auth`, `catalog/product`, `reservation`, `user`, `notification`, `admin` ve ortak güvenlik/hata paketlerinden oluşur. REST controller istek doğrulamasını yapar, service iş kurallarını uygular, repository JDBC ile PostgreSQL'e erişir.

## Güvenlik ve kalıcılık

Kullanıcı doğrulaması access/refresh token akışıyla yapılır. Spring Security permission ve kaynak sahipliği kontrollerini backend tarafında uygular. Veritabanı şeması Flyway migration'larıyla yönetilir. Parolalar ve tokenlar düz metin saklanmamalı; JWT sırrı yalnız ortam değişkeninde tutulmalıdır.

## Çalıştırma ortamı

Yerel Android emülatörü, host bilgisayardaki backend'e `10.0.2.2` üzerinden bağlanır. Canlı ortamda backend ve veritabanı uzakta çalışır; Flutter derlemesine Render servisinin HTTPS adresi `API_BASE_URL` olarak verilir. Render üzerinde yerel diske yazılan ilan fotoğrafları Free servis yeniden başladığında korunmaz; canlı demoda kalıcı disk veya nesne depolama kararı gerekir.
