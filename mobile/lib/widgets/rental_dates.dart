import 'package:flutter/material.dart';

import '../models/reservation.dart';
import 'common.dart';

class RentalDates extends StatelessWidget {
  const RentalDates({
    required this.start,
    required this.end,
    required this.changed,
    this.enabled = true,
    super.key,
  });
  final DateTime start;
  final DateTime end;
  final bool enabled;
  final void Function(DateTime, DateTime) changed;

  Future<void> _choose(BuildContext context, bool first) async {
    final today = istanbulToday();
    final min = first ? today : shiftDate(start, 1);
    final max = first ? shiftDate(today, 365) : shiftDate(start, 30);
    final initial = first ? start : end;
    final day = await showDatePicker(
      context: context,
      firstDate: min,
      lastDate: max,
      initialDate: initial.isBefore(min) || initial.isAfter(max)
          ? min
          : initial,
      helpText: first ? 'Başlangıç gününü seç' : 'Bitiş gününü seç',
      cancelText: 'Vazgeç',
      confirmText: 'Seç',
      currentDate: today,
    );
    if (day == null || !context.mounted) return;
    if (first) {
      final days = daysBetween(day, end);
      changed(day, days < 1 || days > 30 ? shiftDate(day, 1) : end);
    } else {
      changed(start, day);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final first in [true, false])
        Card(
          child: ListTile(
            leading: const Icon(Icons.calendar_month_outlined, color: forest),
            title: Text(first ? 'Başlangıç' : 'Bitiş'),
            subtitle: Text(shortDate(first ? start : end)),
            trailing: const Icon(Icons.edit_outlined),
            onTap: enabled ? () => _choose(context, first) : null,
          ),
        ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Bitiş günü aralığa dahil değildir. En fazla 30 gün seçebilirsin.',
          style: TextStyle(color: muted),
        ),
      ),
    ],
  );
}

class PeriodList extends StatelessWidget {
  const PeriodList(this.periods, {super.key});
  final List<ClosedPeriod> periods;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 16),
      Text('Dolu tarihler', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 6),
      if (periods.isEmpty)
        const Text(
          'Önümüzdeki yıl için kapalı gün yok.',
          style: TextStyle(color: muted),
        ),
      for (final range in periods)
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Text(
            '${shortDate(range.start)} – ${shortDate(range.end)}',
            style: const TextStyle(fontWeight: FontWeight.w600, color: muted),
          ),
        ),
    ],
  );
}
