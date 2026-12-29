# RentLoop güncellemesini uygulama

Bu paket son üç sekmeli Kiralamalar sürümünün üzerine uygulanır. Yalnız değişen ve eklenen dosyaların tam içeriklerini taşır. Mevcut Flutter projesini, yerel bağlantı bilgilerini, fotoğraf dizinini ve PostgreSQL veritabanını koru.

## Windows ve IntelliJ IDEA

1. Çalışan Flutter terminalinde q ile çık. IntelliJ IDEA içinden backend'i durdur. Kendi son değişikliklerini yedekle.
2. Arşivi geçici bir klasöre çıkar. İçindeki backend, mobile ve docs klasörlerini C:\Users\LENOVO\Desktop\RentLoop içine birlikte kopyala. Windows'ta klasörleri birleştir ve aynı adlı dosyaları değiştir. Önce eski klasörleri silme.
3. PostgreSQL açıkken mevcut IntelliJ çalıştırma ayarlarıyla RentLoopApplication sınıfını başlat. V1 ve V2 zaten uygulandıysa SQL çalıştırma, tabloları veya Flyway geçmişini silme.
4. Emülatör açıkken PowerShell'de aşağıdaki komutları sırayla çalıştır.

~~~powershell
Set-Location 'C:\Users\LENOVO\Desktop\RentLoop\mobile'
flutter pub get
flutter run -d emulator-5554
~~~

Bu ZIP yeni görsel kimliği, `mobile/pubspec.yaml` içindeki fotoğraf varlık kayıtlarını ve `mobile/assets/images` altındaki üç fotoğrafı da içerir. `flutter pub get` varlıkları Flutter projesine tanıtır.

Uygulama varsayılan olarak Android emülatöründen http://10.0.2.2:8080 adresine ulaşır. Sunucu portunu değiştirdiysen çalıştırma komutuna uygun --dart-define=API_BASE_URL değerini ekle. Geliştirme adresi yalnız bilgisayarındaki sunucuya yöneliktir.

## İlk yönetici hesabı

Normal kullanım için yönetici atamak gerekmez. Hiç yönetici yoksa ve yönetim ekranlarını kullanacaksan önce kendi hesabını uygulamada kaydet. pgAdmin'de RentLoop veritabanını seçip aşağıdaki sorguda e-posta adresini kendi hesabınla değiştir.

~~~sql
SELECT id, email, status
FROM users
WHERE email = lower('hesabim@example.com');
~~~

Dönen etkin hesabın sana ait olduğunu doğrula. IntelliJ IDEA içinde Run → Edit Configurations → RentLoopApplication → Environment variables alanına RENTLOOP_BOOTSTRAP_ADMIN_ID değişkenini ekle. Değer olarak yalnız o hesabın sayısal id değerini gir. Mevcut değişkenleri koru. Backend'i bir kez yeniden başlat. Profilde Yönetim bölümünü gördükten sonra bu değişkeni çalıştırma ayarlarından kaldır. Atama veritabanında kalır. Başka bir yönetici varsa bu yöntem yeni yetki vermez.

Yönetici Profil → Kullanıcı rolleri üzerinden başka bir hesabın yönetim rollerini düzenleyebilir. Kendini değiştiremez. Kategori işlemleri Profil → Kategoriler altındadır. Yönetim yetkisi değişen hesap profili yenileyebilir veya yeniden giriş yapabilir.

## Uygulamada nerede?

- Profil → Adreslerim bölümünden bir adres oluştur. İlan verirken bu adresi seçebilirsin.
- Kiralamalar → İlanlarım altında kendi ürününü aç. Müsaitliği yönet ile kapalı bir dönem ekle. Bitiş günü kiralanabilir.
- Başka hesapla ürünün uygun tarihlerini seçerek talep oluştur. Kiralamalarım sekmesinde gönderilen talepleri görürsün. İlk hesabın Gelen talepler sekmesinde onay veya ret verebilirsin. Bu sekme sahip yetkisiyle görünür.
- Bekleyen ve teslim edilmemiş onaylı kayıtları iki taraftan biri iptal edebilir. Haberdar edilecek hesap uygulama içindeki zili veya Profil → Bildirimler sayfasını açar. Listeyi yenileyerek son durumu görebilir.
- QR ile fiziksel teslim ve iade bu sürümde yoktur. Başlangıcı geçmiş bekleyen talepler kapanır. Onaylı bir kiralama kendiliğinden tamamlandı sayılmaz.
