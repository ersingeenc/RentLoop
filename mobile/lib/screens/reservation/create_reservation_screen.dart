import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_detail.dart';
import '../../models/reservation.dart';
import '../../providers/catalog_providers.dart';
import '../../providers/session_provider.dart';
import '../../widgets/catalog/product_image_view.dart';
import '../../widgets/common.dart';
import '../../widgets/rental_dates.dart';

class CreateReservationScreen extends ConsumerStatefulWidget {
  const CreateReservationScreen({required this.productId, super.key});
  final int productId;
  @override
  ConsumerState<CreateReservationScreen> createState() =>
      _CreateReservationScreenState();
}

class _CreateReservationScreenState
    extends ConsumerState<CreateReservationScreen> {
  DateTime start = shiftDate(istanbulToday(), 1);
  late DateTime end = shiftDate(start, 1);
  bool saving = false;

  Future<void> _submit() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final created = await ref
          .read(productRepositoryProvider)
          .createReservation(
            productId: widget.productId,
            startDate: start,
            endDate: end,
          );
      if (!mounted) return;
      ref.invalidate(myReservationsProvider);
      toast(
        context,
        'Talebin gönderildi. Toplam ₺${created.totalPrice.toStringAsFixed(2)}',
      );
      context.goNamed('reservations', queryParameters: {'tab': '1'});
    } catch (e) {
      if (mounted) {
        toast(context, friendlyError(e));
        ref.invalidate(availabilityProvider(widget.productId));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.productId;
    final user = ref.watch(sessionProvider);
    final available = ref.watch(availabilityProvider(id));
    return Scaffold(
      appBar: AppBar(title: const Text('Kiralama talebi')),
      body: LoadView<ProductDetail>(
        ref.watch(productDetailProvider(id)),
        reload: () => ref.invalidate(productDetailProvider(id)),
        data: (product) {
          if (user == null ||
              user.id == product.summary.ownerId ||
              !user.can('RESERVATION_CREATE')) {
            return const EmptyView(
              Icons.lock_outline,
              'Bu ilan için kiralama talebi gönderemezsin.',
            );
          }
          return LoadView<List<ClosedPeriod>>(
            available,
            reload: () => ref.invalidate(availabilityProvider(id)),
            data: (blocked) {
              final days = daysBetween(start, end);
              final price = product.summary.dailyPrice;
              final conflict = blocked.any((p) => p.overlaps(start, end));
              return ListView(
                padding: contentPadding,
                children: [
                  Row(
                    children: [
                      ProductImageView(
                        imageUrl: product.images.firstOrNull?.imageUrl,
                        width: 74,
                        height: 74,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          product.summary.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  RentalDates(
                    start: start,
                    end: end,
                    enabled: !saving,
                    changed: (a, b) => setState(() {
                      start = a;
                      end = b;
                    }),
                  ),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: sage,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$days gün × ₺${price.toStringAsFixed(2)}'),
                        const Divider(height: 22),
                        Text(
                          'Toplam ₺${(price * days).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 21,
                            color: forest,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    conflict
                        ? 'Bu aralık dolu. Aşağıdaki tarihlere göre yeniden seç.'
                        : 'İlan sahibi onayladığında kiralama kesinleşir. Uygulamada ödeme alınmaz.',
                    style: TextStyle(
                      color: conflict ? const Color(0xFF983517) : muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: saving || conflict ? null : _submit,
                    icon: const Icon(Icons.send_rounded),
                    label: Text(saving ? 'Gönderiliyor…' : 'Talep gönder'),
                  ),
                  PeriodList(blocked),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
