import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/member_page.dart';
import '../../providers/admin_providers.dart';
import '../../providers/session_provider.dart';
import '../../widgets/common.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  int page = 0;
  String query = '';
  bool saving = false;

  Future<void> _edit(Member user) async {
    bool admin = user.admin;
    bool moderator = user.moderator;
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, redraw) => AlertDialog(
          title: Text(user.name),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(user.email),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Yönetici'),
                  value: admin,
                  onChanged: (v) => redraw(() => admin = v ?? false),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Moderatör'),
                  value: moderator,
                  onChanged: (v) => redraw(() => moderator = v ?? false),
                ),
                const Text(
                  'Yönetici, kategorileri ve diğer üyelerin yönetim rollerini değiştirebilir.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
    if (save != true || !mounted || saving) return;
    setState(() => saving = true);
    try {
      await ref.read(adminProvider).roles(user.id, admin, moderator);
      if (!mounted) return;
      ref.invalidate(membersProvider);
      toast(context, 'Roller güncellendi.');
    } catch (e) {
      if (mounted) toast(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(sessionProvider)?.id;
    final source = membersProvider((q: query, page: page));
    return Scaffold(
      appBar: AppBar(title: const Text('Kullanıcı rolleri')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Ad veya e-posta ara',
              ),
              onSubmitted: (value) => setState(() {
                query = value;
                page = 0;
              }),
            ),
          ),
          Expanded(
            child: LoadView<MemberPage>(
              ref.watch(source),
              reload: () => ref.invalidate(source),
              data: (batch) => ListView(
                padding: contentPadding,
                children: [
                  if (batch.items.isEmpty)
                    const EmptyView(
                      Icons.people_outline,
                      'Kullanıcı bulunamadı.',
                    ),
                  for (final u in batch.items)
                    Card(
                      child: ListTile(
                        onTap: u.id == me || saving ? null : () => _edit(u),
                        title: Text(u.name),
                        subtitle: Text(
                          [
                            u.email,
                            if (u.admin) 'Yönetici',
                            if (u.moderator) 'Moderatör',
                            if (u.id == me) 'Sen',
                          ].join(' · '),
                        ),
                        trailing: Icon(
                          u.id == me ? Icons.lock_outline : Icons.edit_outlined,
                        ),
                      ),
                    ),
                  Pager(page, batch.hasMore, (i) => setState(() => page = i)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
