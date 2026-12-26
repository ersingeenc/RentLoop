# RentLoop — Ekipman Kiralama ve Paylaşım Platformu

Kullanıcıların ekipman ve eşyalarını kiraya verebildiği veya ihtiyaç duydukları ürünleri kiralayabildiği mobil platform. Rezervasyon, QR kodlu teslimat, iade takibi ve kullanıcı değerlendirmelerini çevrim içi yürütür.

**Durum:** Aşama 1 — PDD analiz ve tasarım temeli (taslak v0.1, 26.12.2026). Uygulama kodu ve uzaktan çalışan servis henüz oluşturulmadı; testler planlandı, çalıştırılmadı.

## Mimari
Flutter/Dart + Riverpod + Dio + GoRouter; Spring Boot (modüler monolit), Java 21, Maven, Spring Security, JWT, Spring Data JPA, PostgreSQL ve Flyway. Android öncelikli. Gerçek ödeme ve kargo entegrasyonu kapsam dışı. Proje sürümleri kurulumda doğrulanıp sabitlenecek.

## Okuma sırası
1. [Proje kapsamı](docs/01-project-overview.md)
2. [Gereksinimler](docs/02-functional-requirements.md)
3. [Teknik mimari](docs/03-technical-architecture.md)
4. [Veritabanı tasarımı ve ER diyagramı](docs/04-database-design.md)
5. [Ekranlar ve navigasyon](docs/05-ui-ux-guidelines.md)
6. [Kimlik doğrulama / yetkilendirme](docs/06-authentication-authorization.md)
7. [İş kuralları](docs/07-business-rules.md)
8. [API sözleşmesi](docs/08-api-design.md)
9. [Test planı](docs/09-testing-strategy.md)
10. [Dağıtım](docs/10-deployment.md)
11. [İzlenebilirlik matrisi](docs/traceability-matrix.md) ve [Geliştirme günlüğü](docs/development-log.md)

Modüllerin detayları `docs/modules/`, çalıştırılması planlanan prompt'lar `docs/prompts/` dizinindedir. İlk geliştirme prompt'u `docs/prompts/01-project-setup.md`.

[Aşama 1 kabul kontrolü](docs/phase-1-checklist.md) — hocanın kriterleri ve Aşama 2 öncesi kontrol.

## Kullanım
ZIP'i açıp bu dosyaları GitHub repo köküne ekle. Hazır README veya AGENTS dosyan varsa üzerine yazmadan birleştir. Önce tasarım kararlarını kontrol et ve başlangıç commit'ini oluştur; kod geliştirme ilk prompt ile başlayacak. Backend ve mobile dizinleri Aşama 2'de oluşturulacak.

Önerilen ilk commit mesajı: `docs: establish RentLoop PDD baseline`.
