import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/reservation.dart';
import '../../providers/catalog_providers.dart';
import '../../widgets/common.dart';
import '../../widgets/rental_dates.dart';

class AvailabilityScreen extends ConsumerStatefulWidget {
  const AvailabilityScreen(this.productId, {super.key});
  final int productId;
  @override
  ConsumerState<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends ConsumerState<AvailabilityScreen> {
  DateTime start = istanbulToday();
  late DateTime end = shiftDate(start, 1);
  final note = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(blocksProvider(widget.productId));
    ref.invalidate(availabilityProvider(widget.productId));
  }

  Future<void> _save([int? id]) async {
    if (busy) return;
    if (id != null) {
      final yes = await confirm(
        context,
        'Tarihler açılsın mı?',
        'Bu aralıkta yeniden kiralama talebi alınabilir.',
        'Tarihleri aç',
      );
      if (!yes || !mounted) return;
    }
    setState(() => busy = true);
    try {
      final api = ref.read(productRepositoryProvider);
      if (id == null) {
        await api.block(widget.productId, start, end, note.text);
      } else {
        await api.unblock(widget.productId, id);
      }
      if (!mounted) return;
      note.clear();
      _refresh();
      toast(
        context,
        id == null ? 'Seçtiğin tarihler kapatıldı.' : 'Tarihler açıldı.',
      );
    } catch (e) {
      if (mounted) {
        toast(context, friendlyError(e));
        _refresh();
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.productId;
    final availability = ref.watch(availabilityProvider(id));
    final title = ref
        .watch(productDetailProvider(id))
        .asData
        ?.value
        .summary
        .title;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Müsaitlik'),
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Yenile',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: LoadView<List<ClosedPeriod>>(
        ref.watch(blocksProvider(id)),
        reload: _refresh,
        data: (blocks) => LoadView<List<ClosedPeriod>>(
          availability,
          reload: _refresh,
          data: (ranges) {
            final conflict = ranges.any(
              (period) => period.overlaps(start, end),
            );
            final now = istanbulToday();
            final mine = blocks.where((b) => b.end.isAfter(now)).toList();
            final rented = ranges.where(
              (r) => !mine.any((b) => b.start == r.start && b.end == r.end),
            );
            return ListView(
              padding: contentPadding,
              children: [
                Text(
                  title ?? 'İlan takvimi',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Eşyanı kiraya veremeyeceğin tarihleri kapat.',
                  style: TextStyle(color: muted),
                ),
                const SizedBox(height: 14),
                RentalDates(
                  start: start,
                  end: end,
                  enabled: !busy,
                  changed: (a, b) => setState(() {
                    start = a;
                    end = b;
                  }),
                ),
                TextField(
                  controller: note,
                  maxLength: 255,
                  enabled: !busy,
                  decoration: const InputDecoration(
                    labelText: 'Özel not (isteğe bağlı)',
                  ),
                ),
                if (conflict)
                  const Text(
                    'Bu aralıkta dolu günler var.',
                    style: TextStyle(color: Color(0xFF983517)),
                  ),
                FilledButton.icon(
                  onPressed: busy || conflict ? null : () => _save(),
                  icon: const Icon(Icons.event_busy),
                  label: const Text('Tarihleri kapat'),
                ),
                const SizedBox(height: 22),
                Text(
                  'Kapattığım tarihler',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (mine.isEmpty)
                  const Text(
                    'Henüz tarih kapatmadın.',
                    style: TextStyle(color: muted),
                  ),
                for (final b in mine)
                  Card(
                    child: ListTile(
                      title: Text(
                        '${shortDate(b.start)} – ${shortDate(b.end)}',
                      ),
                      subtitle: (b.reason ?? '').isEmpty
                          ? null
                          : Text(b.reason!),
                      trailing: IconButton(
                        tooltip: 'Tarihleri aç',
                        onPressed: busy ? null : () => _save(b.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(
                  'Onaylı kiralamalar',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (rented.isEmpty)
                  const Text(
                    'Takvimde onaylı kiralama yok.',
                    style: TextStyle(color: muted),
                  ),
                for (final r in rented)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.event_available, color: forest),
                      title: Text(
                        '${shortDate(r.start)} – ${shortDate(r.end)}',
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
