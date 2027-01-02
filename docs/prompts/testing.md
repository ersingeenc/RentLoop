# Prompt: RentLoop temel kapsam testlerini doğrula

## Girdiler

- `docs/02-functional-requirements.md`
- `docs/04-database-design.md`
- `docs/06-authentication-authorization.md`
- `docs/07-business-rules.md`
- `docs/08-api-design.md`
- `docs/09-testing-strategy.md`
- İlgili Flutter ve Spring Boot modül dosyaları

## Prompt

RentLoop'un mevcut temel kapsamını (kimlik doğrulama, rol/izin kontrolü, kategori ve ilan, fotoğraflı ürün, favori, kiralama talebi ve bildirim) incele. Önce dokümandaki gereksinimlerle gerçek endpoint, model ve ekranları eşleştir. Kapsam dışı QR teslim, değerlendirme, uyuşmazlık ve raporlama özelliklerini ekleme.

Her senaryo için test türünü, önkoşulu, adımları, beklenen sonucu ve hangi komut/cihazda çalışacağını yaz. Testi gerçekten çalıştırmadıysan sonucu “Çalıştırılmadı” olarak bırak. Başarısız testte ilgili kodu küçük ve modül sınırları içinde düzelt, doküman ve traceability kaydını güncelle. Gerçek test sonuçlarını, tarihini ve commit'i `docs/09-testing-strategy.md` içine kaydet. Gizli değerleri çıktı veya loglara yazma.
