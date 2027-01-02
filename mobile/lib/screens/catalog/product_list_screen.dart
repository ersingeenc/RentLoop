import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_summary.dart';
import '../../providers/catalog_providers.dart';
import '../../widgets/common.dart';
import '../../widgets/catalog/product_image_view.dart';

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({
    required this.categoryId,
    required this.categoryName,
    super.key,
  });

  final int? categoryId;
  final String categoryName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsByCategoryProvider(categoryId));

    return Scaffold(
      appBar: AppBar(title: Text(categoryName)),
      body: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ProductState(
          icon: Icons.cloud_off_outlined,
          title: 'Ürünler yüklenemedi',
          message: 'Bağlantını kontrol edip yeniden deneyebilirsin.',
          action: TextButton.icon(
            onPressed: () =>
                ref.invalidate(productsByCategoryProvider(categoryId)),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tekrar dene'),
          ),
        ),
        data: (page) {
          if (page.items.isEmpty) {
            return const _ProductState(
              icon: Icons.inventory_2_outlined,
              title: 'Bu kategoride henüz ilan yok',
              message: 'Ürün sahibi ilanları eklendiğinde burada görüntüleyebilirsin.',
            );
          }

          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(productsByCategoryProvider(categoryId)),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                PageIntro(
                  eyebrow: 'RentLoop pazarı',
                  title: categoryName,
                  caption: 'Yakınındaki paylaşıma hazır eşyaları keşfet.',
                  icon: Icons.storefront_outlined,
                ),
                Row(children: [const BrandPill('YAKININDA'), const Spacer(), Text('${page.totalElements} ilan', style: const TextStyle(color: muted, fontWeight: FontWeight.w700))]),
                const SizedBox(height: 14),
                for (final product in page.items) ProductCard(product: product),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({required this.product});

  final ProductSummary product;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(
          'product-detail',
          pathParameters: {'productId': product.id.toString()},
        ),
      child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ProductImageView(
                imageUrl: product.coverImageUrl,
                width: 104,
                height: 108,
                borderRadius: 17,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandPill('PAYLAŞIMA AÇIK', icon: Icons.loop_rounded),
                    const SizedBox(height: 8),
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: Color(0xFF718078),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${product.district}, ${product.city}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF68766F),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                      Text('₺${product.dailyPrice.toStringAsFixed(0)}', style: const TextStyle(color: forest, fontSize: 17, fontWeight: FontWeight.w900)),
                      const SizedBox(width: 4),
                      const Text('/ gün', style: TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w600)),
                    ]),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF8D998F)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductState extends StatelessWidget {
  const _ProductState({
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
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFE7EEE9),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, color: const Color(0xFF12483F), size: 34),
            ),
            const SizedBox(height: 16),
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
            if (action != null) ...[const SizedBox(height: 10), action!],
          ],
        ),
      ),
    );
  }
}
