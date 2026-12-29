# RentLoop geliştirme talimatları

- Her işten önce README, docs/02, 03, 04, 06, 07, 08 ve ilgili modül/prompt dosyasını oku. Çelişki varsa belgeyi güncellemek için gerekçeli öneri sun; sessizce yeni kapsam ekleme.
- Önce gereksinim ve test senaryosunu belirle, sonra kod üret. Yalnızca ilgili modülü değiştir. Java/Dart kodu anlaşılır, katmanlı ve küçük sorumluluklara sahip olsun.
- Backend package-by-feature: controller, service, repository, entity, dto; entity doğrudan API'de dönülmez. Flutter ekranları doğrudan HTTP çağrısı yapmaz.
- Kimlik ve rol bilgisini istemci girdisinden güvenilir kabul etme; erişim ve sahiplik kontrolü backend'de. Veritabanında kısıtlar ve rezervasyon çakışma koruması zorunlu.
- Gerçek parolaları, JWT imzalama anahtarını, tokenları ya da veritabanı kimlik bilgilerini repoya yazma. Örnek konfigürasyonlar sır içermesin.
- Değişiklikten sonra ilgili testleri çalıştır, sonuçları doğru kaydet. Çalıştırılamayan testleri geçti diye raporlama.
- docs/development-log.md ve traceability-matrix.md dosyalarını gerçek değişiklikler ve test sonuçlarıyla güncelle. Prompt metnini ve sürümünü koru; değişiklikleri ayrı commit ile izlenebilir tut.
- Aşama 1 yalnızca doküman; uygulamayı ilk geliştirme prompt'u ile başlat.
