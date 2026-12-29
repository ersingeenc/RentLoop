import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/reservation.dart';
import '../providers/account_providers.dart';
import '../providers/catalog_providers.dart';
import '../providers/session_provider.dart';
import 'common.dart';

class ReservationActions extends ConsumerStatefulWidget {
  const ReservationActions(this.item, {super.key});
  final Reservation item;
  @override
  ConsumerState<ReservationActions> createState() => _ReservationActionsState();
}

class _ReservationActionsState extends ConsumerState<ReservationActions> {
  bool busy = false;

  Future<void> _change(String action) async {
    if (busy) return;
    final item = widget.item;
    setState(() => busy = true);
    try {
      String? reason;
      if (action == 'approve') {
        final yes = await confirm(
          context,
          'Talebi onayla',
          '${item.productTitle} için ${shortDate(item.startDate)} – ${shortDate(item.endDate)} tarihlerini ayırmak istiyor musun?',
          'Onayla',
        );
        if (!yes || !mounted) return;
      } else {
        String note = '';
        reason = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(
              action == 'cancel' ? 'Kiralamayı iptal et' : 'Talebi reddet',
            ),
            content: SingleChildScrollView(
              child: TextField(
                maxLines: 2,
                maxLength: 255,
                onChanged: (v) => note = v.trim(),
                decoration: const InputDecoration(
                  labelText: 'Neden (isteğe bağlı)',
                  helperText: 'Karşı taraf bu açıklamayı görebilir.',
                  helperMaxLines: 2,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Vazgeç'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, note),
                child: Text(action == 'cancel' ? 'İptal et' : 'Reddet'),
              ),
            ],
          ),
        );
        if (reason == null || !mounted) return;
        if (reason.isEmpty) {
          reason = action == 'reject'
              ? 'İlan sahibi reddetti.'
              : ref.read(sessionProvider)?.id == item.ownerId
              ? 'İlan sahibi iptal etti.'
              : 'Kiracı iptal etti.';
        }
      }
      if (!mounted ||
          item.status != widget.item.status ||
          item.id != widget.item.id)
        return;
      await ref
          .read(productRepositoryProvider)
          .changeReservation(item.id, action, reason);
      if (mounted)
        toast(context, switch (action) {
          'approve' => 'Kiralama onaylandı.',
          'reject' => 'Talep reddedildi.',
          _ => 'Kiralama iptal edildi.',
        });
    } catch (e) {
      if (mounted) toast(context, friendlyError(e));
    } finally {
      if (mounted) {
        ref.invalidate(incomingReservationsProvider);
        ref.invalidate(myReservationsProvider);
        ref.invalidate(reservationProvider(item.id));
        ref.invalidate(availabilityProvider(item.productId));
        ref.invalidate(noticesProvider);
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider);
    final item = widget.item;
    if (user == null || (user.id != item.ownerId && user.id != item.renterId)) {
      return const SizedBox.shrink();
    }
    final pending = item.status == 'PENDING';
    final decide =
        user.id == item.ownerId && user.can('RESERVATION_DECIDE') && pending;
    final cancel =
        (pending || item.status == 'APPROVED') &&
        user.can('RESERVATION_CANCEL');
    if (!decide && !cancel) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          if (decide) ...[
            FilledButton(
              onPressed: busy ? null : () => _change('approve'),
              child: const Text('Onayla'),
            ),
            OutlinedButton(
              onPressed: busy ? null : () => _change('reject'),
              child: const Text('Reddet'),
            ),
          ],
          if (cancel)
            TextButton(
              onPressed: busy ? null : () => _change('cancel'),
              child: const Text(
                'İptal et',
                style: TextStyle(color: Color(0xFFA33629)),
              ),
            ),
        ],
      ),
    );
  }
}
