import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/notice.dart';
import '../../models/reservation.dart';
import '../../providers/account_providers.dart';
import '../../providers/catalog_providers.dart';
import '../../providers/session_provider.dart';
import '../../widgets/common.dart';

const allNotices = (page: 0, unread: false);

class NoticeBell extends ConsumerWidget {
  const NoticeBell({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(sessionProvider)?.can('NOTIFICATION_SELF') != true) {
      return const SizedBox.shrink();
    }
    final count =
        ref.watch(noticesProvider(allNotices)).asData?.value.unread ?? 0;
    return IconButton(
      tooltip: 'Bildirimler ($count okunmamış)',
      onPressed: () {
        ref.invalidate(noticesProvider);
        context.pushNamed('notifications');
      },
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});
  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  int page = 0;
  bool unread = false;
  bool busy = false;

  Future<void> _open(Notice notice, bool onlyRead) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (notice.unread) {
        await ref.read(accountProvider).markRead(notice.id);
        if (!mounted) return;
        if (unread) setState(() => page = 0);
        ref.invalidate(noticesProvider);
      }
      final id = notice.reservationId;
      if (!onlyRead &&
          id != null &&
          ref.read(sessionProvider)?.can('RESERVATION_PARTY_READ') == true) {
        ref.invalidate(reservationProvider(id));
        context.pushNamed('reservation-detail', pathParameters: {'id': '$id'});
      }
    } catch (e) {
      if (mounted) toast(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = noticesProvider((page: page, unread: unread));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: () => ref.invalidate(noticesProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: PageIntro(
              eyebrow: 'RentLoop güncel',
              title: 'Bildirimler',
              caption: 'Taleplerin ve paylaşımlarınla ilgili haberler.',
              icon: Icons.notifications_active_outlined,
            ),
          ),
          SwitchListTile(
            title: const Text('Yalnızca okunmamışlar'),
            value: unread,
            onChanged: (v) => setState(() {
              unread = v;
              page = 0;
            }),
          ),
          Expanded(
            child: LoadView<NoticePage>(
              ref.watch(source),
              reload: () => ref.invalidate(source),
              data: (batch) => RefreshIndicator(
                onRefresh: () => refreshView(ref.refresh(source.future)),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: contentPadding,
                  children: [
                    if (batch.items.isEmpty)
                      EmptyView(
                        Icons.notifications_none,
                        unread
                            ? 'Okunmamış bildirim yok.'
                            : 'Henüz bildirimin yok.',
                      ),
                    for (final item in batch.items)
                      Card(
                        color: item.unread ? sage : Colors.white,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              color: forest,
                              fontWeight: item.unread
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            '${item.body}\n${shortDate(item.created)} · ${item.unread ? 'Okunmadı' : 'Okundu'}',
                          ),
                          onTap: busy ? null : () => _open(item, false),
                          trailing: item.unread
                              ? IconButton(
                                  tooltip: 'Okundu işaretle',
                                  onPressed: busy
                                      ? null
                                      : () => _open(item, true),
                                  icon: const Icon(Icons.done_rounded),
                                )
                              : const Icon(Icons.chevron_right),
                        ),
                      ),
                    Pager(
                      page,
                      page + 1 < batch.pages,
                      (i) => setState(() => page = i),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
