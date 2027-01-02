# RentLoop Render hazırlığı

Kök dizindeki `Dockerfile` ve `render.yaml` Render Blueprint ile Spring Boot backend dağıtımı için hazırlanmıştır. Render projesine bağlanma ve PostgreSQL kimlik bilgileri Render panelinde kullanıcı tarafından tamamlanmalıdır.

Blueprint ilk kurulumda `DATABASE_URL`, `DATABASE_USERNAME`, `DATABASE_PASSWORD` ister. `DATABASE_URL` JDBC formatında olmalı: `jdbc:postgresql://HOST:PORT/DATABASE`. JWT sırrı `generateValue` ile Render tarafından üretilir.

Flutter emülatörü için canlı API adresi:

```powershell
flutter run --dart-define=API_BASE_URL=https://<rentloop-api-adresi>
```

Önemli: Render Free web servisleri yerel dosya kalıcılığı sağlamaz. İlan fotoğrafları restart/deploy sonrası kaybolabilir. Uzun süreli demo öncesi kalıcı disk veya nesne depolama seçimi yapılmalı. Free Render Postgres veritabanı 30 gün sonra sona erer; Free web servis uyku sonrası ilk istekte gecikme gösterebilir.
