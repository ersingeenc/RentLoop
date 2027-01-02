import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_category.dart';
import '../../providers/catalog_providers.dart';
import '../../widgets/common.dart';
import '../../providers/account_providers.dart';
import '../../providers/session_provider.dart';
import '../notifications/notifications_screen.dart';
import '../../widgets/brand/rentloop_brand.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const RentLoopWordmark(compact: true),
        actions: [
          const NoticeBell(),
          IconButton(
            tooltip: 'Yenile',
            onPressed: () {
              ref.invalidate(noticesProvider);
              ref.invalidate(categoriesProvider);
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(noticesProvider);
            ref.invalidate(categoriesProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              const BrandPhotoBanner(
                image: 'assets/images/rentloop_camp_lakeside.webp',
                eyebrow: 'YAKININDAKİ PAYLAŞIM AĞI',
                title: 'Macera için\nher şey hazır.',
                caption: 'İhtiyacını kirala. Kullanınca döngüye kat.',
                height: 218,
              ),
              const SizedBox(height: 22),
              TextField(
                readOnly: true,
                onTap: () => context.pushNamed('search'),
                decoration: const InputDecoration(
                  hintText: 'İlan başlığı veya açıklama ara',
                  prefixIcon: Icon(Icons.search_rounded),
                  suffixIcon: Icon(Icons.arrow_forward_rounded),
                ),
              ),
              const SizedBox(height: 20),
              if (user?.canList == true)
                FilledButton.icon(
                  onPressed: () => context.pushNamed('create-product'),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Eşyamı kiralamaya aç'),
                ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Kategoriler',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.pushNamed('search'),
                    child: const Text('Tüm ilanlar'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              categories.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
                error: (error, stackTrace) => _CategoryError(
                  onRetry: () => ref.invalidate(categoriesProvider),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return const _CategoryMessage(
                      icon: Icons.inventory_2_outlined,
                      title: 'Henüz kategori yok',
                      message: 'Kategoriler eklendiğinde burada görünecek.',
                    );
                  }

                  return Column(
                    children: [
                      for (final category in items)
                        _CategoryTile(
                          category: category,
                          onTap: () => context.pushNamed(
                            'products',
                            queryParameters: {
                              'categoryId': category.id.toString(),
                              'categoryName': category.name,
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EEE7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.loop_rounded, color: Color(0xFF12483F)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Az kullanılan eşyalar, komşular arasında yeniden değer kazanır.',
                        style: TextStyle(
                          color: Color(0xFF24443A),
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MainNav('home'),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final ProductCategory category;
  final VoidCallback onTap;

  IconData get _icon {
    final name = category.name.toLowerCase();
    if (name.contains('foto')) return Icons.camera_alt_outlined;
    if (name.contains('alet')) return Icons.handyman_outlined;
    return Icons.landscape_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        leading: CircleAvatar(
          radius: 23,
          backgroundColor: const Color(0xFFE5EEE8),
          child: Icon(_icon, color: color),
        ),
        title: Text(
          category.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(category.description),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _CategoryError extends StatelessWidget {
  const _CategoryError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _CategoryMessage(
      icon: Icons.cloud_off_outlined,
      title: 'Kategoriler yüklenemedi',
      message: 'Bağlantını kontrol edip yeniden deneyebilirsin.',
      action: TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Tekrar dene'),
      ),
    );
  }
}

class _CategoryMessage extends StatelessWidget {
  const _CategoryMessage({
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4E9E5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF60746B), size: 27),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64736C)),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
