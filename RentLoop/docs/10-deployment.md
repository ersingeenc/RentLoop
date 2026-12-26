# 10 — Dağıtım planı

Aşama 2'de local Flutter + backend + PostgreSQL ile geliştirme. Emulator ve fiziksel cihaz için base URL yapılandırması farklı olabilir; Android emulator host erişimi gerekiyorsa yerel geliştirme adresi kullanılır, bu final online kriterini karşılamaz.

## Final online ortam
- Uzak barındırma sağlayıcısı daha sonra seçilecek; Docker çalıştırabilen bir servis ve kalıcı PostgreSQL (tercihen yönetilen veritabanı).
- Backend container, DB özel ağ; kamuya yalnız HTTPS API açılır, DB portu dışarıya açılmaz.
- Kalıcı görsel deposu; container restart sonrası veri kaybolmamalı.
- DATABASE_URL/kullanıcı/şifre, JWT imzalama anahtarı, görsel depo bilgileri environment secret; GitHub'a gerçek değer yok. Sadece örnek env dosyası.
- Migration, health check, veritabanı/görsel yedekleme; test/demo verisi gerçek kişisel bilgi içermeyecek.
- Flutter release build'inde HTTPS API URL'si; debug ortamında ayrı local URL.
- İki test hesabı (kiracı ve sahip) farklı cihazlardan aynı ürünü görüp kiralar; çevrim içi CRUD, QR ve yetki denemeleri kayıt altına alınır.
- Android APK cihaz/emülatör testi; README'ye çalıştırma adımları, API URL, gerekli güvenli demo hesap erişim yöntemi. Gerçek şifre repoya eklenmez.

## Kabul
Uzak API'ye mobil veri veya farklı ağdan bağlanılmalı; DB ve görsel kalıcılığı restart sonrası doğrulanmalı; geçersiz token ve yetkisiz istek sunucuda reddedilmeli. Sağlayıcı seçimi/ücret/sürüm bu aşamada kesinleşmedi; dağıtım henüz yapılmadı.
