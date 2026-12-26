# 05 — UI/UX ve navigasyon (23 ekran)

Türkçe arayüz. Sade, koyu petrol yeşili (#12483F), kırık beyaz (#F7F7F2), açık gri (#E8ECE8); durumlar yalnız renkle değil etiket/metinle anlatılır. Material 3 bileşenleri, 8 pt spacing, erişilebilir kontrast ve en az 48 dp dokunma hedefleri. SafeArea, kaydırılabilir formlar, klavye ile taşma engelleme; dar/geniş layout için esnek grid. Standart loading/error/retry/empty durumları her asenkron ekran için. Formlarda alan bazlı hata, gönderim sırasında ikinci istek engeli; başarılı işlemden sonra ilgili liste yenilenir.

| ID | Ekran / rota | Erişim | İçerik, davranış, kabul |
|---|---|---|---|
| UI-01 | Giriş /login | Misafir | E-posta, şifre, göster/gizle, giriş; yanlış girişte genel hata; başarılı → ana sayfa. |
| UI-02 | Kayıt /register | Misafir | Ad, e-posta, şifre, onay; validasyon; KIRACI ile kayıt, sonra giriş. |
| UI-03 | Ana sayfa /home | Oturum | Keşfet, kategoriler, son ilanlar, arama, navigasyon; gerçek API ve boş ekran. |
| UI-04 | Arama /search | Oturum | Metin, kategori, şehir, fiyat aralığı, tarih; filtre reset, sayfalama; sonuç sayısı. |
| UI-05 | Ürün detay /products/:id | Oturum | Fotoğraf, fiyat, il/ilçe, ürün açıklaması, sahip, müsaitlik, favori; kendi ilanında kirala butonu yok. |
| UI-06 | Favoriler /favorites | K/O | Liste, favoriden çıkar, detay; boş liste. |
| UI-07 | Rezervasyon /products/:id/book | K | Tarih seç, gün ve tahmini fiyat, gönder; API toplamı esas, tarih hatası ve 409. |
| UI-08 | Kiralamalarım /rentals | K | Duruma göre filtre, tarih, durum, detay. |
| UI-09 | Rezervasyon detay /reservations/:id | Taraf | Tarih, fiyat, durum geçmişi, uygun işlemler; onaydan önce tam adres yok; onay/ret/iptal ve QR/değerlendirme/hasar yönlendirmesi. |
| UI-10 | QR teslim/iade /reservations/:id/handover | Taraf | Kiracı QR gösterir; sahip kamera ile okutur; 5 dk süre, yeniden üret; başarısız/tekrar kullanım/süre doldu geri bildirimi. |
| UI-11 | Değerlendirme /reservations/:id/review | Taraf | 1–5 puan, yorum; bir kez, tamamlanmış rezervasyon. |
| UI-12 | Profil /profile | Oturum | Ad, e-posta (salt okunur), telefon, düzenleme; kendi adresleri ekle/güncelle/pasifleştir; sahip rolünü etkinleştir. |
| UI-13 | Ayarlar /settings | Oturum | Oturumu kapat; oturum hatasında yeniden giriş; uygulama bilgisi. |
| UI-14 | İlanlarım /owner/products | O | Kendi ilanları, durum, yeni ve düzenle; arşivle. |
| UI-15 | Yeni ilan /owner/products/new | O | Başlık, açıklama, kategori, günlük fiyat, adres, fotoğraf; draft kaydet ve yayınla; zorunlu alanlar. |
| UI-16 | İlan düzenle /owner/products/:id/edit | O sahibi | Alanlar/görseller düzenle, yayın/arşivle; yetki ve aktif kiralama kontrolü. |
| UI-17 | Müsaitlik /owner/products/:id/calendar | O sahibi | Takvimde rezervasyon ve blokları göster; blok ekle/sil; çakışma reddi. |
| UI-18 | Gelen talepler /owner/requests | O | Durum filtreleme; talep detayı, onay/ret; 409 göster. |
| UI-19 | Hasar/uyuşmazlık /reservations/:id/dispute | Taraf | Hasar kaydı, uyuşmazlık açma, dosya geçmişi ve mesajlar; mevcut dosya durumunu göster. |
| UI-20 | Bildirimler /notifications | Oturum | Okundu/okunmadı, bildirime göre detay; sadece kendi bildirimleri. |
| UI-21 | Yönetici paneli /admin | A | Kullanıcı/ilan/rezervasyon sayıları, durum dağılımı ve sözleşme tutarı; kategori listesi/ekle/düzenle/pasifleştir işlemleri. |
| UI-22 | Kullanıcı ve rol /admin/users | A | Kullanıcı ara, rol ata/kaldır, pasifleştir, permission kataloğu ve rol-yetki matrisi düzenle; son admin korunur. |
| UI-23 | Moderasyon /moderation | M/A | İlan denetim listesi ve gizleme/geri açma; uyuşmazlık listesi, üstlenme, dosya mesajları ve gerekçeli sonuç. Admin denetim ve ilan yönetimi; uyuşmazlık çözümü atanmış moderatör. |

K=KIRACI, O=URUN_SAHIBI, M=MODERATOR, A=ADMIN. Oturum rolü/permission matrisiyle birlikte kontrol edilir (06).

## Navigasyon
```mermaid
flowchart TD
  L[Giriş] --> R[Kayıt]
  R --> L
  L --> H[Ana sayfa]
  H --> S[Arama]
  S --> P[Ürün detay]
  H --> F[Favoriler]
  F --> P
  P --> B[Rezervasyon oluştur]
  H --> MY[Kiralamalarım]
  B --> D[Rezervasyon detay]
  MY --> D
  D --> Q[QR]
  D --> V[Değerlendirme]
  D --> X[Hasar ve uyuşmazlık]
  H --> PR[Profil]
  PR --> SET[Ayarlar]
  H --> N[Bildirimler]
  N --> D
  H --> O[İlanlarım]
  O --> NEW[Yeni ilan]
  O --> EDIT[İlan düzenle]
  EDIT --> CAL[Müsaitlik]
  O --> REQ[Gelen talepler]
  REQ --> D
  H --> AD[Yönetici paneli]
  AD --> U[Kullanıcı rol]
  H --> M[Moderasyon]
  SET --> L
```
Alt menü: Keşfet, Favoriler, Kiralamalarım, Profil. Ürün sahibi için Profil'de İlanlarım/Gelen talepler; admin/moderatör yönetim menüsü. Bildirim ikonu. Yetkisiz deep link güvenli ekrana yönlenir; backend kontrolü zorunlu.

## Düşük sadakatli örnek ekranlar
```text
ANA SAYFA                  ÜRÜN DETAYI                 REZERVASYON
RentLoop        [bildirim] [<] Kamera                   [<] Tarih seç
[Ürün, şehir ara...]       [     Fotoğraf     ]        Başlangıç [ tarih ]
[Kamp] [Kamera] [Alet]     Kamera — 300 TL/gün         Bitiş     [ tarih ]
[Foto]        [Foto]        Malatya / Battalgazi        3 gün × 300 TL
Kamera        Matkap       Açıklama / müsaitlik        Toplam: 900 TL
300 TL/gün    100 TL/gün    [Favori] [Kirala]           [Talep oluştur]
Keşfet Favori Kirala Profil
```
Örnek değerler demo amaçlıdır. İlk tasarım aşamasında Figma zorunlu değil; 23 rota bağımsız ekran, form/dialog alt bileşenleri ayrı ekran sayılmaz.
