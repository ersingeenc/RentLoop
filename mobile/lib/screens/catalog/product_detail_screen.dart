import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/catalog_providers.dart';
import '../../providers/session_provider.dart';
import '../../widgets/catalog/product_image_view.dart';
import '../../widgets/common.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider);
    final product = ref.watch(productDetailProvider(productId));

    return Scaffold(
      appBar: AppBar(title: const Text('Ürün detayı')),
      body: product.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _DetailState(
          icon: Icons.cloud_off_outlined,
          title: 'Ürün yüklenemedi',
          message: 'Bağlantını kontrol edip yeniden deneyebilirsin.',
          action: TextButton.icon(
            onPressed: () => ref.invalidate(productDetailProvider(productId)),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tekrar dene'),
          ),
        ),
        data: (item) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
          children: [
            Stack(alignment: Alignment.topLeft, children: [
              ProductImageView(
                imageUrl: item.images.isEmpty ? null : item.images.first.imageUrl,
                height: 270,
                borderRadius: 27,
              ),
              const Positioned(left: 12, top: 12, child: BrandPill('KOMŞUNDAN KİRALA', icon: Icons.handshake_outlined)),
              Positioned(right: 12, bottom: 12, child: BrandPill('${item.images.length} FOTOĞRAF', icon: Icons.photo_library_outlined, dark: true)),
            ]),
            const SizedBox(height: 20),
            const BrandPill('PAYLAŞIMA HAZIR', icon: Icons.verified_outlined),
            const SizedBox(height: 12),
            Text(
              item.summary.title,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: Color(0xFF68766F),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${item.summary.district}, ${item.summary.city}',
                    style: const TextStyle(color: Color(0xFF68766F)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFE5EEE4), Color(0xFFF2F0E7)]),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFDCE4D9)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '₺${item.summary.dailyPrice.toStringAsFixed(2)}',
                      style: const TextStyle(color: Color(0xFF183C32), fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.7),
                    ),
                  ),
                  const Text('/ gün', style: TextStyle(color: Color(0xFF64746A), fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (user?.can('FAVORITE_SELF') == true)
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    final repository = ref.read(productRepositoryProvider);
                    if (item.isFavorite) {
                      await repository.removeFavorite(item.summary.id);
                    } else {
                      await repository.addFavorite(item.summary.id);
                    }
                    if (!context.mounted) return;
                    ref.invalidate(productDetailProvider(productId));
                    ref.invalidate(favoritesProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            item.isFavorite
                                ? 'İlan favorilerden çıkarıldı.'
                                : 'İlan favorilere eklendi.',
                          ),
                        ),
                      );
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Favori işlemi yapılamadı. Tekrar deneyebilirsin.',
                          ),
                        ),
                      );
                    }
                  }
                },
                icon: Icon(
                  item.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                ),
                label: Text(
                  item.isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
                ),
              ),
            const SizedBox(height: 24),
            Text(
              'Ürün hakkında',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 7),
            Text(
              item.description,
              style: const TextStyle(height: 1.5, color: Color(0xFF46564E)),
            ),
            const SizedBox(height: 24),
            const SectionHeading('İletişim ve konum'),
            const SizedBox(height: 9),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE7EEE9),
                        child: Icon(Icons.person_outline, color: Color(0xFF12483F)),
                      ),
                      title: const Text('Ürün sahibi', style: TextStyle(fontSize: 12, color: Color(0xFF718078))),
                      subtitle: Text(item.ownerDisplayName, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF183C32))),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE7EEE9),
                        child: Icon(Icons.phone_outlined, color: Color(0xFF12483F)),
                      ),
                      title: const Text('İletişim telefonu', style: TextStyle(fontSize: 12, color: Color(0xFF718078))),
                      subtitle: Text((item.ownerPhone ?? '').trim().isEmpty ? 'Belirtilmemiş' : item.ownerPhone!.trim(), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF183C32))),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE7EEE9),
                        child: Icon(Icons.location_on_outlined, color: Color(0xFF12483F)),
                      ),
                      title: const Text('Ürün adresi', style: TextStyle(fontSize: 12, color: Color(0xFF718078))),
                      subtitle: Text(
                        [item.addressLine?.trim(), item.summary.district, item.summary.city]
                            .whereType<String>()
                            .where((part) => part.isNotEmpty)
                            .join(', '),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF183C32), height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (item.summary.ownerId == user?.id &&
                user?.can('PRODUCT_OWN_WRITE') == true)
              FilledButton.icon(
                onPressed: () => context.pushNamed(
                  'calendar',
                  pathParameters: {'id': '$productId'},
                ),
                icon: const Icon(Icons.event_outlined),
                label: const Text('Müsaitliği yönet'),
              )
            else if (item.summary.ownerId != user?.id &&
                user?.can('RESERVATION_CREATE') == true)
              FilledButton.icon(
                onPressed: () => context.pushNamed(
                  'create-reservation',
                  pathParameters: {'productId': '$productId'},
                ),
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Kiralamayı talep et'),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailState extends StatelessWidget {
  const _DetailState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 38, color: const Color(0xFF12483F)),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(message, textAlign: TextAlign.center),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}
