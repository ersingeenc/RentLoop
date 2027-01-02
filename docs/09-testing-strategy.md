# RentLoop Test ve Kabul Planı

## Durum

Bu dosya temel RentLoop kapsamı için kabul kontrol listesidir. Kullanıcının emülatörde çalıştırıp doğruladığı akışlar önceki proje günlüğünde yer alıyor. Bu çalışma ortamında otomatik test veya cihaz testi çalıştırılmadı. Bir maddenin tamamlandı sayılması için komut/cihaz, gerçek sonuç ve tarih kaydedilmelidir.

## Backend kabul senaryoları

| ID | Senaryo | Beklenen sonuç | Durum |
|---|---|---|---|
| API-01 | Geçerli hesap kaydı ve giriş | Token/oturum alınır; hatalı parola reddedilir | Kullanıcı tarafından temel akış doğrulandı, otomasyon yok |
| API-02 | Yetkisiz kullanıcı korumalı uç noktaya erişir | 401/403; veriye erişemez | Güvenlik kodu mevcut, son test raporu yok |
| API-03 | İlan oluşturma ve fotoğraf yükleme | Ürün ve fotoğraf metadata'sı merkezi backend/DB'de oluşur | Kullanıcı akış testi kaydı gerekli |
| API-04 | Aynı kullanıcının kendi ürününü kiralama denemesi | Backend talebi reddeder | Farklı hesapla çalıştığı kullanıcıca doğrulandı |
| API-05 | Geçerli kiralama isteği, onay/ret | Yalnız ilgili taraflar işlem yapabilir; durum güncellenir | Temel akış mevcut, son test kanıtı yok |
| API-06 | Migration ve PostgreSQL bağlantısı | Flyway migration başarılı, 20 tablo görünür | Kullanıcı pgAdmin'de tabloları gördüğünü bildirdi |

## Flutter kabul senaryoları

| ID | Senaryo | Beklenen sonuç | Durum |
|---|---|---|---|
| UI-01 | Login/register formu | Validasyon ve API hata durumları görünür | Kullanıcı temel akışın çalıştığını bildirdi |
| UI-02 | Keşfet ve kategori/ilan akışı | Loading, error, empty ve veri durumları anlaşılır | Ekranlar mevcut; dar/geniş ekran raporu yok |
| UI-03 | Ürün fotoğrafı seçme, önizleme ve gönderme | Yüklenen görsel listede ve detayda görünür | Cihazda tekrar doğrulanmalı |
| UI-04 | Favori ekle/çıkar | Backend verisiyle liste yenilenir | Kullanıcı başarılı olduğunu bildirdi |
| UI-05 | İki farklı hesapla kiralama talebi | Talep doğru tarafa görünür; aynı hesaba izin verilmez | Farklı hesap senaryosu kullanıcıca doğrulandı |
| UI-06 | 360dp telefon ve daha geniş ekran | Taşma olmadan kullanılabilir | Henüz sistematik doğrulama yok |

## Yerel çalıştırma

PowerShell, `mobile` klasöründe:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d emulator-5554
```

Backend, `backend` klasöründe:

```powershell
.\mvnw.cmd test
```

Komut dosyası (`mvnw.cmd`) yoksa kurulu Maven ile `mvn test` kullanılabilir. Testler çalıştırılmadan başarı sonucu yazılmamalıdır.

## Test kaydı şablonu

| Tarih | ID | Komut/cihaz | Beklenen | Gerçek sonuç | Kanıt/commit |
|---|---|---|---|---|---|
| — | — | Henüz kaydedilmedi | — | — | — |
