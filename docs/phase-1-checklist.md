# Aşama 1 kabul kontrolü

Bu liste duyurudaki beklentilerin **tasarımda** karşılıklarını gösterir. Gerçek uygulama geliştirme ve test gereksinimleri Aşama 2–10'da doğrulanacaktır.

| Duyuru kriteri | Tasarım kanıtı | Gerçekleme |
|---|---|---|
| Flutter ve Dart, Android/iOS en az biri | 03, 10; Android öncelikli | Bekliyor |
| Remote backend ve veritabanı, online CRUD | 03, 04, 08, 10 | Bekliyor |
| En az 15 anlamlı tablo/koleksiyon, ilişkiler, alanlar, CRUD | 04: 20 tablo, ER diyagramı, kısıtlar ve CRUD | Bekliyor |
| En az 15 ayrı ekran, navigasyon, UX, responsive, durum ekranları | 05: 23 ekran ve navigasyon diyagramı | Bekliyor |
| Authentication ve Authorization | 06; kimlik/permission/sahiplik ve token kuralları | Bekliyor |
| Multi-role ve backend işlem bazlı erişim | 06; 4 rol ve permission matrisi | Bekliyor |
| Analiz, teknik mimari, iş kuralları, API, test ve modül dokümanları | 01–10, modules/ | Taslak hazır |
| Detaylı prompt, standart, gereksinim→kod→test takibi | prompts/, traceability-matrix.md, development-log.md, AGENTS.md | Prompt hazır; kullanım ve gerçek kayıt bekliyor |
| Android gerçek cihaz/emülatör, güvenli uzaktan bağlantı | 09–10 | Bekliyor |

## Aşama 2 öncesi kontrol/onay
- [ ] Günlük kiralama, başlangıç dahil/bitiş hariç, gerçek ödeme yok; elden teslim kapsamı uygun.
- [ ] 20 tablo ve 23 ekran proje kapsamına uygun.
- [ ] KIRACI + URUN_SAHIBI + MODERATOR + ADMIN rol modeli uygun.
- [ ] Spring Boot + PostgreSQL + Flutter, Android öncelikli uygun.
- [ ] GitHub reposu mevcut, dosyalar repo köküne alındı (mevcut README/AGENTS korunarak birleştirildi).
- [ ] GitHub'da ilk doküman commit'i oluşturuldu.
- [ ] Flutter doctor, Java, Git ve PostgreSQL kontrolü tamamlandı.
- [ ] PROMPT-01 ile geliştirmeye başlanabilir.

Aşama 2 başlangıç komutu/isteği: "docs/prompts/01-project-setup.md dosyasına göre RentLoop proje altyapısını kur. Önce AGENTS.md ve referans dokümanları oku."
