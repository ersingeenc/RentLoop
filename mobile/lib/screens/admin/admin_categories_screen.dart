import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/product_category.dart';
import '../../providers/admin_providers.dart';
import '../../providers/catalog_providers.dart';
import '../../widgets/common.dart';

class AdminCategoriesScreen extends ConsumerWidget {
  const AdminCategoriesScreen({super.key});

  void _edit(BuildContext context, [ProductCategory? category]) {
    showDialog<void>(
      context: context,
      builder: (_) => _CategoryDialog(category),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Kategori yönetimi')),
    body: LoadView<List<ProductCategory>>(
      ref.watch(adminCategoriesProvider),
      reload: () => ref.invalidate(adminCategoriesProvider),
      data: (items) => ListView(
        padding: contentPadding,
        children: [
          FilledButton.icon(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.add),
            label: const Text('Kategori ekle'),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const EmptyView(Icons.category_outlined, 'Henüz kategori yok.'),
          for (final item in items)
            Card(
              child: ListTile(
                onTap: () => _edit(context, item),
                leading: Icon(
                  item.active
                      ? Icons.check_circle_outline
                      : Icons.pause_circle_outline,
                  color: item.active ? forest : muted,
                ),
                title: Text(item.name),
                subtitle: Text(
                  [
                    item.active ? 'Aktif' : 'Pasif',
                    if (item.description.isNotEmpty) item.description,
                  ].join(' · '),
                ),
                trailing: const Icon(Icons.edit_outlined),
              ),
            ),
        ],
      ),
    ),
  );
}

class _CategoryDialog extends ConsumerStatefulWidget {
  const _CategoryDialog(this.item);
  final ProductCategory? item;
  @override
  ConsumerState<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends ConsumerState<_CategoryDialog> {
  final form = GlobalKey<FormState>();
  late bool active = widget.item?.active ?? true;
  String name = '', description = '';
  String? error;
  bool busy = false;

  Future<void> _save() async {
    if (busy || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref
          .read(adminProvider)
          .save(widget.item?.id, name, description, active);
      if (!mounted) return;
      ref.invalidate(adminCategoriesProvider);
      ref.invalidate(categoriesProvider);
      Navigator.pop(context);
    } catch (e) {
      if (mounted)
        setState(() {
          busy = false;
          error = friendlyError(e);
        });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.item == null ? 'Yeni kategori' : 'Kategoriyi düzenle'),
    content: SingleChildScrollView(
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EntryField('Ad', widget.item?.name ?? '', 100, (v) => name = v),
            EntryField(
              'Açıklama',
              widget.item?.description ?? '',
              255,
              (v) => description = v,
              lines: 2,
              optional: true,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Aktif'),
              value: active,
              onChanged: busy ? null : (v) => setState(() => active = v),
            ),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Vazgeç'),
      ),
      FilledButton(onPressed: busy ? null : _save, child: const Text('Kaydet')),
    ],
  );
}
