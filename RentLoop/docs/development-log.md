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
