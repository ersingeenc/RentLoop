# RentLoop görsel kimliği

## Ana fikir

RentLoop çadırı paylaşım döngüsünün içinde gösteren özgün bir işaret kullanır. Çadır ortak kullanım alanını, dairesel çizgi üründen ürüne geçen kiralama döngüsünü, küçük kum rengi nokta dışarıdaki sıcak ışığı temsil eder. İşaret Flutter'da `RentLoopMark` olarak vektör çizilir. Koyu ve açık zeminlerde kendi kontrastlı sürümünü çizer.

## Palet

| Ad | Renk | Kullanım |
|---|---|---|
| Orman | `#183C32` | Logo, ana düğme ve güçlü başlık |
| Çam | `#285848` | İkinci vurgu ve bağlantı |
| Yosun | `#738A62` | Durum, ikincil doğal yüzey |
| Kum | `#D5B57B` | Logo ayrıntısı, kamp ışığı |
| Keten | `#F4F1E8` | Sayfa zemini |
| Mürekkep | `#202923` | Metin |

## Görseller ve kullanım

- `assets/images/rentloop_kit.webp`, özenle gruplanmış ikinci el outdoor ürünlerini anlatan fotoğraf.
- `assets/images/rentloop_camp_lakeside.webp`, keşfet akışındaki kamp ve eşya paylaşımını anlatan geniş banner.
- `assets/images/rentloop_camp_stream.webp`, giriş ve kayıt ekranları için doğal fotoğraf bannerı.
- Küçük satırlarda ürün fotoğrafları `ProductImageView` aracılığıyla gerçek ilandan backend üzerinden yüklenir.

Fotoğrafın üzerinde metin için koyu alt gradient kullanılır. Ana ekran ürün alışverişi çağrışımı yerine yakın çevrede paylaşımı öne çıkarır. `BrandWallpaper` her rotada keten zemin, ince tekrar deseni, düşük kontrastlı RentLoop çadır döngüsü ve küçük kamp kabartmaları çizer. Dekorasyon içerik metninin arkasında düşük opaklıkta kalır. Kartlar açık yüzey ve yeşil kenar çizgisiyle ayrılır.

## Uygulama ve bakım

Varlık bildirimleri `mobile/pubspec.yaml` içinde tek tek tutulur. Vektör logonun Flutter'da çizilmesi uygulama ikonunda yeniden kullanımını kolaylaştırır. İkonlu ekran okuyucularda anlamlı `tooltip` korunur. Fotoğraflara ürünün bulunabilirliğini anlatan alternatif semantik metin eklenmelidir.
