import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/session_provider.dart';
import 'brand/rentloop_brand.dart';

const forest = brandForest;
const sage = Color(0xFFE7E7D7);
const muted = Color(0xFF546860);
const contentPadding = EdgeInsets.fromLTRB(18, 12, 18, 32);

String friendlyError(Object error) {
  if (error is DioException) {
    final response = error.response;
    if (response == null) return 'Sunucuya ulaşılamadı. Bağlantını kontrol et.';
    final body = response.data;
    if (body is Map && body['message'] is String)
      return body['message'] as String;
    if (response.statusCode == 401)
      return 'Oturumunu yenilemek için tekrar giriş yap.';
    if (response.statusCode == 403) return 'Bu işlem için yetkin yok.';
    if (response.statusCode == 404) return 'Kayıt artık mevcut değil.';
  }
  return 'İşlem tamamlanamadı. Lütfen tekrar dene.';
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class MainNav extends ConsumerWidget {
  const MainNav(this.current, {super.key});
  final String current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider);
    final sections = <String, NavigationDestination>{
      'home': const NavigationDestination(
        icon: Icon(Icons.explore_outlined),
        selectedIcon: Icon(Icons.explore_rounded),
        label: 'Keşfet',
      ),
      if (user?.can('FAVORITE_SELF') == true)
        'favorites': const NavigationDestination(
          icon: Icon(Icons.favorite_border_rounded),
          selectedIcon: Icon(Icons.favorite_rounded),
          label: 'Favoriler',
        ),
      if (user?.can('RESERVATION_PARTY_READ') == true)
        'reservations': const NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined),
          selectedIcon: Icon(Icons.calendar_month_rounded),
          label: 'Kiralamalar',
        ),
      'profile': const NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Profil',
      ),
    };
    final names = sections.keys.toList();
    return NavigationBar(
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      selectedIndex: names.contains(current) ? names.indexOf(current) : 0,
      destinations: sections.values.toList(),
      onDestinationSelected: (index) {
        if (names[index] != current) context.goNamed(names[index]);
      },
    );
  }
}

class PageIntro extends StatelessWidget {
  const PageIntro({super.key, required this.eyebrow, required this.title, required this.caption, this.icon = Icons.explore_rounded});
  final String eyebrow;
  final String title;
  final String caption;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 3, 2, 18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(color: const Color(0xFFE2EADF), borderRadius: BorderRadius.circular(15)),
          child: Icon(icon, color: forest, size: 23),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(eyebrow.toUpperCase(), style: const TextStyle(color: Color(0xFF768579), fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 3),
          Text(caption, style: const TextStyle(color: muted, fontSize: 13, height: 1.35)),
        ])),
      ],
    ),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
    if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
  ]);
}

class BrandPill extends StatelessWidget {
  const BrandPill(this.label, {super.key, this.icon, this.dark = false});
  final String label;
  final IconData? icon;
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(color: dark ? forest : const Color(0xFFE9EEE7), borderRadius: BorderRadius.circular(30)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 14, color: dark ? Colors.white : forest), const SizedBox(width: 5)],
      Text(label, style: TextStyle(color: dark ? Colors.white : forest, fontSize: 11, fontWeight: FontWeight.w800)),
    ]),
  );
}

// LoadView renders a failed request. Always complete the pull-to-refresh indicator.
Future<void> refreshView<T>(Future<T> request) async {
  try {
    await request;
  } catch (_) {
    // The provider retains the error and exposes its retry action.
  }
}

class LoadView<T> extends StatelessWidget {
  const LoadView(
    this.value, {
    required this.reload,
    required this.data,
    super.key,
  });
  final AsyncValue<T> value;
  final VoidCallback reload;
  final Widget Function(T) data;

  @override
  Widget build(BuildContext context) => value.when(
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (e, _) => EmptyView(
      Icons.cloud_off_outlined,
      friendlyError(e),
      action: OutlinedButton(
        onPressed: reload,
        child: const Text('Tekrar dene'),
      ),
    ),
    data: data,
  );
}

class EmptyView extends StatelessWidget {
  const EmptyView(this.icon, this.message, {this.action, super.key});
  final IconData icon;
  final String message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            backgroundColor: sage,
            radius: 32,
            child: Icon(icon, size: 30, color: forest),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: muted, height: 1.4),
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    ),
  );
}

class Pager extends StatelessWidget {
  const Pager(this.page, this.hasMore, this.select, {super.key});
  final int page;
  final bool hasMore;
  final ValueChanged<int> select;

  @override
  Widget build(BuildContext context) {
    if (!hasMore && page == 0) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Önceki sayfa',
          onPressed: page > 0 ? () => select(page - 1) : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text('Sayfa ${page + 1}'),
        IconButton(
          tooltip: 'Sonraki sayfa',
          onPressed: hasMore ? () => select(page + 1) : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String body,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class EntryField extends StatelessWidget {
  const EntryField(
    this.label,
    this.initial,
    this.limit,
    this.save, {
    this.lines = 1,
    this.optional = false,
    this.keyboard,
    super.key,
  });
  final String label;
  final String initial;
  final int limit;
  final ValueChanged<String> save;
  final int lines;
  final bool optional;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      initialValue: initial,
      maxLength: limit,
      maxLines: lines,
      keyboardType: keyboard,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: lines > 1,
      ),
      validator: (value) =>
          !optional && (value ?? '').trim().isEmpty ? 'Bu alanı doldur.' : null,
      onSaved: (value) => save((value ?? '').trim()),
    ),
  );
}
