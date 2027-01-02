# Render Dağıtım Hazırlığı

## Hazırlanan yapılandırma

Repo kökündeki `Dockerfile`, `backend/pom.xml` ve `backend/src` ile Java 21 Maven jar üretip Spring Boot uygulamasını başlatır. `render.yaml`, Docker web servisini ve `/actuator/health` sağlık kontrolünü tanımlar. Veritabanı kimlik bilgileri Render panelinde girilir; JWT sırrı Render tarafından üretilir.

## Render panelinde yapılacaklar

1. GitHub reposunu Render'a bağla ve repo kökündeki Blueprint (`render.yaml`) dosyasını seç.
2. `rentloop-api` servisi için Render Postgres oluştur. Servis env değişkenlerine JDBC biçiminde `DATABASE_URL` (`jdbc:postgresql://host:port/database`), `DATABASE_USERNAME` ve `DATABASE_PASSWORD` gir. Uygulama `DATABASE_URL`'yi doğrudan Spring datasource URL'si olarak kullanır.
3. `JWT_SECRET` için Blueprint'in `generateValue: true` ayarını kullan. Yerel geliştirme sırrını canlıya kopyalama.
4. Deploy logunda Maven build, Flyway migration ve `/actuator/health` durumunu kontrol et.
5. Render HTTPS adresi çıktıktan sonra Flutter'ı şu biçimde çalıştır/derle: `flutter run --dart-define=API_BASE_URL=https://<servis-adı>.onrender.com`.
6. Yeni hesapla kayıt, giriş, ilan/fotoğraf, favori ve iki hesaplı kiralama akışını cihazda smoke test et.

## Fotoğraf kalıcılığı ve ücretsiz plan sınırı

Uygulama ilan fotoğraflarını yerel klasöre yazar. Render Free servisinde disk geçicidir; yeniden başlatma veya deploy sonrası yüklenen görseller silinir. Kalıcı görsel kullanımı için ücretli Render persistent disk veya S3 uyumlu nesne depolama entegrasyonu gerekir. Ücretli kaynak açılmadan önce fiyatı kullanıcı onaylamalıdır.

Render Free web servisleri boşta kalınca uykuya geçer; ilk isteğin açılması gecikebilir. Free Render Postgres veritabanı 30 gün sonra sona erer. Bu sınırlar proje demosu için kabul edilse bile uzun süreli canlı kullanım için yeterli değildir.

## Dağıtım tamamlandı sayılma ölçütü

- Backend HTTPS üzerinden `/actuator/health` yanıtı verir.
- Flyway veritabanını başarıyla hazırlar ve 20 tabloyu doğrula.
- Flutter `API_BASE_URL` Render adresine ayarlıdır; emülatörün `10.0.2.2` varsayılanı kullanılmaz.
- Login, ilan, fotoğraf, favori ve kiralama akışı gerçek backend üzerinde denenir.
- Görsellerin deploy/restart sonrası kalıcılık kararı uygulanır ve belgelenir.
