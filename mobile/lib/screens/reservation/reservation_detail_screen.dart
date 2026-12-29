import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/reservation.dart';
import '../../providers/catalog_providers.dart';
import '../../providers/session_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/reservation_actions.dart';

class ReservationDetailScreen extends ConsumerWidget {
  const ReservationDetailScreen(this.id, {super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = reservationProvider(id);
    final uid = ref.watch(sessionProvider)?.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kiralama detayı'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: () => ref.invalidate(source),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: LoadView<ReservationDetail>(
        ref.watch(source),
        reload: () => ref.invalidate(source),
        data: (details) {
          final item = details.item;
          final owner = uid == item.ownerId;
          if (!owner && item.renterId != uid) {
            return const EmptyView(
              Icons.lock_outline,
              'Bu kiralamaya erişemezsin.',
            );
          }
          return ListView(
            padding: contentPadding,
            children: [
              Text(
                '${owner ? 'Gelen talep' : 'Kiralama talebim'}  ·  #$id',
                style: const TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.productTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: sage,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rentalStatus(item.status),
                      style: const TextStyle(
                        color: forest,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${shortDate(item.startDate)} – ${shortDate(item.endDate)}',
                    ),
                    Text(
                      '${daysBetween(item.startDate, item.endDate)} gün × ₺${item.dailyPrice.toStringAsFixed(2)}',
                    ),
                    const Divider(height: 24),
                    Text(
                      'Toplam ₺${item.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: forest,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text('${item.district}, ${item.city}'),
                  subtitle: details.address == null
                      ? null
                      : Text(details.address!),
                ),
              ),
              ReservationActions(item),
              const SizedBox(height: 18),
              Text(
                'İşlem geçmişi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final event in details.history.reversed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: sage,
                    child: Icon(Icons.history, color: forest),
                  ),
                  title: Text(rentalStatus(event.status)),
                  subtitle: Text(
                    [
                      if ((event.reason ?? '').isNotEmpty) event.reason!,
                      '${shortDate(event.date)} · ${TimeOfDay.fromDateTime(event.date).format(context)}',
                    ].join('\n'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
