# İzlenebilirlik matrisi

İlk analizdeki UI ve TEST kodları korunur. 28.12.2026 temel sürümünde gerçek rotalar [05](05-ui-ux-guidelines.md), adımlar [PROMPT-13](prompts/13-temel-akislar.md) ve geçici test ortamının sınırları [günlük](development-log.md) üzerinden izlenir. Satırdaki sonuç yalnız belirtilen kontrolü kapsar.

| Gereksinim | Modül | Kurallar | Ekran | Prompt | Test | Kod/commit | Durum |
|---|---|---|---|---|---|---|---|
| REQ-001 | authentication | BR-01, BR-17 | UI-02 | PROMPT-03 | TEST-001 | AuthService, RegisterScreen | Mevcut kayıt akışı korundu, kayıt ekranı açıldı |
| REQ-002 | authentication | BR-17 | UI-01, UI-13 | PROMPT-03, PROMPT-13 v1.0 | TEST-002 | AuthRepository, api_client.dart, SessionController | Oturum yönlendirmesi ve çıkışta ekran geçişi denendi. Süresi dolan token akışı uçtan uca denenmedi |
| REQ-003 | user-management | BR-15, BR-20 | UI-12 | PROMPT-04, PROMPT-13 v1.0 | TEST-003 | AccountService, ProfileScreen, AddressFormScreen | Profil, adres sahipliği, pasifleştirme ve açık işlem kısıtları doğrulandı |
| REQ-004 | role-management | BR-02, BR-14, BR-17 | UI-12, UI-22 | PROMPT-04, PROMPT-13 v1.0 | TEST-004 | AdminService, AdminUsersScreen | Kendi rolünü değiştirme engeli, diğer üyeye rol ekleme ve kaldırma doğrulandı. İzin matrisi V2 üzerinden yönetilir |
| REQ-005 | product-management | BR-16 | UI-15, UI-16, UI-21 | PROMPT-05, PROMPT-13 v1.0 | TEST-005 | AdminController, AdminCategoriesScreen | Kategori ekleme, pasifleştirme ve bağlı ilan kısıtı doğrulandı |
| REQ-006 | product-management | BR-02, BR-03, BR-04, BR-15, BR-16, BR-20 | UI-15 | PROMPT-05, PROMPT-13 v1.0 | TEST-006 | ProductRepository, CreateProductScreen, MyReservationsScreen | Kendi ilanlarına erişim ve kayıtlı adres denetimi doğrulandı. Galeri seçimi bu kontrolde yok |
| REQ-007 | product-management | BR-16 | UI-05, UI-15, UI-16 | PROMPT-05 | TEST-007 | product_images + local backend storage + image GET | JPG/PNG, 5 MB sınırı ve fotoğraf gösterimi eklendi; kullanıcı makinesinde doğrulama bekliyor |
| REQ-008 | product-management | BR-03, BR-05, BR-06, BR-15 | UI-03, UI-04, UI-05 | PROMPT-05, PROMPT-13 v1.0 | TEST-008 | ProductRepository, SearchScreen, ProductListScreen | Metin sorgusu ve ekran yönlendirmeleri doğrulandı |
| REQ-009 | product-management | BR-16 | UI-05, UI-06 | PROMPT-05 v0.3 | TEST-009 | FavoriteController/Service/Repository; ProductDetailScreen; FavoritesScreen | Kullanıcı aşamayı başarılı olarak doğruladı |
| REQ-010 | reservation | BR-05, BR-06, BR-19 | UI-17 | PROMPT-06, PROMPT-13 v1.0 | TEST-010 | CalendarService, AvailabilityScreen | Blok ekleme ve kaldırma, sahiplik, çakışma ve bitiş sınırı doğrulandı |
| REQ-011 | reservation | BR-04, BR-05, BR-06, BR-07, BR-15, BR-20 | UI-07, UI-08 | PROMPT-06 v0.2, PROMPT-13 v1.0 | TEST-011 | ReservationService.create, CreateReservationScreen | Kendi ilanına talep engeli, başka hesapla oluşturma ve liste ayrımı doğrulandı |
| REQ-012 | reservation | BR-06, BR-07 | UI-08, UI-09 | PROMPT-06 v0.2, PROMPT-13 v1.0 | TEST-012 | ReservationService.decide, ReservationActions | Ret ve onay doğrulandı. Eşzamanlı iki çakışan onayın yalnız biri kaydedildi |
| REQ-013 | reservation | BR-07, BR-08, BR-13, BR-15 | UI-08, UI-09, UI-18 | PROMPT-06, PROMPT-13 v1.0 | TEST-013 | ReservationService.cancel, expirePending, ReservationDetailScreen | İki tarafın iptali, geçmiş, adres koruması, PENDING süresinin dolması doğrulandı. APPROVED otomatik kapanmaz |
| REQ-014 | handover | BR-08, BR-09 | UI-10, UI-09 | PROMPT-07 | TEST-014 | — | Planlandı |
| REQ-015 | handover | BR-08, BR-09 | UI-10, UI-09 | PROMPT-07 | TEST-015 | — | Planlandı |
| REQ-016 | review | BR-10 | UI-11, UI-05 | PROMPT-08 | TEST-016 | — | Planlandı |
| REQ-017 | dispute | BR-11, BR-12 | UI-19 | PROMPT-09 | TEST-017 | — | Planlandı |
| REQ-018 | dispute | BR-11, BR-12 | UI-19, UI-23 | PROMPT-09 | TEST-018 | — | Planlandı |
| REQ-019 | notification | BR-13 | UI-20 | PROMPT-10, PROMPT-13 v1.0 | TEST-019 | NotificationService, NotificationsScreen | Alıcı filtresi, sayım, okundu bilgisi ve bildirim erişimi doğrulandı |
| REQ-020 | reporting | BR-14, BR-18 | UI-21, UI-23 | PROMPT-11 | TEST-020 | — | Planlandı |
| REQ-021 | authentication | BR-02, BR-12, BR-15, BR-17 | UI-01, UI-03, UI-22, UI-23 | PROMPT-03, PROMPT-13 v1.0 | TEST-021 | SecurityConfig, AccessTokenFilter, app_router.dart | MockMvc ile 401, 403, 404 ve aynı tokenla rol iptali, Flutter ile yetkisiz rota denendi |
| REQ-022 | cross-cutting | BR-03, BR-17 | 05 güncel ekranlar 1–19 | PROMPT-12, PROMPT-13 v1.0 | TEST-022 | app_router.dart, screens, widgets | 19 ayrı ekran, üç boyutta örnek yanıtlarla açıldı. Android cihaz kabulü bekliyor |
| REQ-023 | cross-cutting | BR-17 | UI-01–UI-23 | PROMPT-12 | TEST-023 | — | Planlandı |
| REQ-024 | cross-cutting | — | — | PROMPT-01, PROMPT-13 v1.0 | TEST-024 | docs/prompts/13-temel-akislar.md, development-log.md | Kapsam, prompt ve sonuçlar kaydedildi. Bu pakette Git commit kimliği yok |
| NFR-001 | Güvenlik | — | — | PROMPT-12 | TEST-NFR-001 | — | Planlandı |
| NFR-002 | Veri bütünlüğü | — | — | PROMPT-02, PROMPT-06, PROMPT-07, PROMPT-12 | TEST-NFR-002 | — | Planlandı |
| NFR-003 | Kullanılabilirlik | — | — | PROMPT-12 | TEST-NFR-003 | — | Planlandı |
| NFR-004 | Bakım yapılabilirlik | — | — | PROMPT-01, PROMPT-02, PROMPT-12 | TEST-NFR-004 | — | Planlandı |
| NFR-005 | Performans | — | — | PROMPT-12 | TEST-NFR-005 | — | Planlandı |
| NFR-006 | Gizlilik ve kalıcılık | — | — | PROMPT-12 | TEST-NFR-006 | — | Planlandı |
