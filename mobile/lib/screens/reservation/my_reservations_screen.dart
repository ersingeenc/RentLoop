import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_page.dart';
import '../../models/product_summary.dart';
import '../../models/reservation.dart';
import '../../providers/catalog_providers.dart';
import '../../widgets/catalog/product_image_view.dart';

import '../../providers/session_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/reservation_actions.dart';

class MyReservationsScreen extends ConsumerWidget {
  const MyReservationsScreen({this.initialTab = 0, super.key});
  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider);
    if (user == null) return const SizedBox.shrink();
    final tabs = <int, (String, Widget)>{
      if (user.canList) 0: ('İlanlarım', const _MyProductsTab()),
      if (user.can('RESERVATION_CREATE'))
        1: ('Kiralamalarım', const _ReservationListTab(isOwner: false)),
      if (user.can('RESERVATION_DECIDE'))
        2: ('Gelen talepler', const _ReservationListTab(isOwner: true)),
    };
    if (tabs.isEmpty)
      return const Scaffold(body: EmptyView(Icons.lock_outline, 'Erişim yok.'));
    final start = tabs.keys.toList().indexOf(initialTab);
    return DefaultTabController(
      key: ValueKey('${tabs.keys.join()}-$initialTab'),
      initialIndex: start < 0 ? 0 : start,
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kiralamalar'),
          actions: [
            IconButton(
              tooltip: 'Yenile',
              onPressed: () {
                ref.invalidate(myProductsProvider);
                ref.invalidate(myReservationsProvider);
                ref.invalidate(incomingReservationsProvider);
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final tab in tabs.values) Tab(text: tab.$1)],
          ),
        ),
        body: TabBarView(children: [for (final tab in tabs.values) tab.$2]),
        bottomNavigationBar: const MainNav('reservations'),
      ),
    );
  }
}

class _MyProductsTab extends ConsumerStatefulWidget {
  const _MyProductsTab();
  @override
  ConsumerState<_MyProductsTab> createState() => _MyProductsTabState();
}

class _MyProductsTabState extends ConsumerState<_MyProductsTab> {
  int pageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final source = myProductsProvider(pageIndex);
    return LoadView<ProductPage>(
      ref.watch(source),
      reload: () => ref.invalidate(source),
      data: (page) => RefreshIndicator(
        onRefresh: () => refreshView(ref.refresh(source.future)),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: contentPadding,
          children: [
            const PageIntro(eyebrow: 'Eşya paylaşımı', title: 'İlanların', caption: 'Kiraya açtığın eşyaları ve durumlarını takip et.', icon: Icons.inventory_2_outlined),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${page.totalElements} ilan',
                    style: const TextStyle(
                      color: muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await context.pushNamed('create-product');
                    if (mounted) setState(() => pageIndex = 0);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Yeni ilan'),
                ),
              ],
            ),
            if (page.items.isEmpty)
              const EmptyView(
                Icons.inventory_2_outlined,
                'Kiraya açtığın ürünler burada listelenecek.',
              ),
            for (final product in page.items) _MyProductCard(product: product),
            Pager(
              pageIndex,
              pageIndex + 1 < page.totalPages,
              (i) => setState(() => pageIndex = i),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyProductCard extends StatelessWidget {
  const _MyProductCard({required this.product});
  final ProductSummary product;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: product.status != 'ACTIVE'
          ? null
          : () => context.pushNamed(
              'product-detail',
              pathParameters: {'productId': product.id.toString()},
            ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ProductImageView(
              imageUrl: product.status == 'ACTIVE'
                  ? product.coverImageUrl
                  : null,
              width: 76,
              height: 76,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${product.district}, ${product.city}',
                    style: const TextStyle(
                      color: Color(0xFF68766F),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₺${product.dailyPrice.toStringAsFixed(2)} / gün',
                    style: const TextStyle(
                      color: Color(0xFF12483F),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            _ProductStatus(status: product.status),
          ],
        ),
      ),
    ),
  );
}

class _ReservationListTab extends ConsumerWidget {
  const _ReservationListTab({required this.isOwner});
  final bool isOwner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = isOwner
        ? incomingReservationsProvider
        : myReservationsProvider;
    return LoadView<List<Reservation>>(
      ref.watch(source),
      reload: () => ref.invalidate(source),
      data: (rows) => RefreshIndicator(
        onRefresh: () => refreshView(ref.refresh(source.future)),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: contentPadding,
          children: [
            PageIntro(eyebrow: 'Paylaşım döngüsü', title: isOwner ? 'Gelen talepler' : 'Kiralamalarım', caption: isOwner ? 'Eşyaların için gelen istekleri buradan yönet.' : 'Kiralamalarını ve talep durumlarını tek yerde gör.', icon: isOwner ? Icons.move_to_inbox_outlined : Icons.calendar_month_rounded),
            if (rows.isEmpty)
              EmptyView(
                isOwner ? Icons.inbox_outlined : Icons.calendar_month_outlined,
                isOwner
                    ? 'İlanlarına henüz talep gelmedi.'
                    : 'Henüz kiralama talebin yok.',
                action: isOwner
                    ? null
                    : TextButton(
                        onPressed: () => context.goNamed('home'),
                        child: const Text('İlanları keşfet'),
                      ),
              ),
            for (final item in rows)
              Card(
                key: ValueKey(item.id),
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => context.pushNamed(
                          'reservation-detail',
                          pathParameters: {'id': '${item.id}'},
                        ),
                        title: Text(
                          item.productTitle,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${shortDate(item.startDate)} – ${shortDate(item.endDate)}\n'
                          '${item.district}, ${item.city}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: sage,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              rentalStatus(item.status),
                              style: const TextStyle(
                                color: forest,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '₺${item.totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      ReservationActions(item),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProductStatus extends StatelessWidget {
  const _ProductStatus({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      'ACTIVE' => 'Yayında',
      'DRAFT' => 'Taslak',
      'HIDDEN' => 'Gizli',
      'ARCHIVED' => 'Arşiv',
      _ => status,
    };
    return Text(
      label,
      style: const TextStyle(color: Color(0xFF68766F), fontSize: 11),
    );
  }
}
