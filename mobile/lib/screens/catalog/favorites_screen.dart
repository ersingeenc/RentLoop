import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_summary.dart';
import '../../providers/catalog_providers.dart';
import '../../widgets/common.dart';
import '../../widgets/catalog/product_image_view.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorilerim')),
      body: favorites.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _FavoriteState(
          icon: Icons.cloud_off_outlined,
          title: 'Favoriler yüklenemedi',
          message: 'Bağlantını kontrol edip yeniden deneyebilirsin.',
          action: TextButton.icon(
            onPressed: () => ref.invalidate(favoritesProvider),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tekrar dene'),
          ),
        ),
        data: (page) {
          if (page.items.isEmpty) {
            return const _FavoriteState(
              icon: Icons.favorite_border_rounded,
              title: 'Henüz favorin yok',
              message: 'Beğendiğin ilanları kalp simgesine dokunarak burada saklayabilirsin.',
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(favoritesProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Text(
                  '${page.totalElements} kayıtlı ilan',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF68766F),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                for (final product in page.items)
                  _FavoriteCard(product: product),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const MainNav('favorites'),
    );
  }
}

class _FavoriteCard extends ConsumerWidget {
  const _FavoriteCard({required this.product});

  final ProductSummary product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(
          'product-detail',
          pathParameters: {'productId': product.id.toString()},
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ProductImageView(
                imageUrl: product.coverImageUrl,
                width: 78,
                height: 78,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${product.district}, ${product.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF68766F),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₺${product.dailyPrice.toStringAsFixed(2)} / gün',
                      style: const TextStyle(
                        color: Color(0xFF12483F),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Favorilerden çıkar',
                onPressed: () async {
                  try {
                    await ref
                        .read(productRepositoryProvider)
                        .removeFavorite(product.id);
                    if (!context.mounted) return;
                    ref.invalidate(productDetailProvider(product.id));
                    ref.invalidate(favoritesProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('İlan favorilerden çıkarıldı.'),
                        ),
                      );
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'İşlem yapılamadı. Tekrar deneyebilirsin.',
                          ),
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFFB44C45),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoriteState extends StatelessWidget {
  const _FavoriteState({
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
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 42, color: const Color(0xFF12483F)),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF68766F), height: 1.4),
          ),
          if (action != null) action!,
        ],
      ),
    ),
  );
}
