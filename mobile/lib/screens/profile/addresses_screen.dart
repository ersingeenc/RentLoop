import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/address.dart';
import '../../providers/account_providers.dart';
import '../../providers/catalog_providers.dart';
import '../../widgets/common.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Adreslerim')),
    body: LoadView<List<Address>>(
      ref.watch(addressesProvider),
      reload: () => ref.invalidate(addressesProvider),
      data: (addresses) => ListView(
        padding: contentPadding,
        children: [
          FilledButton.icon(
            onPressed: () => context.pushNamed('address-form'),
            icon: const Icon(Icons.add),
            label: const Text('Yeni adres ekle'),
          ),
          const SizedBox(height: 16),
          if (addresses.isEmpty)
            const EmptyView(
              Icons.place_outlined,
              'İlanında kullanacağın teslim adreslerini buraya kaydet.',
            ),
          for (final address in addresses)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const Icon(Icons.place_outlined, color: forest),
                title: Text(
                  address.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${address.line}\n${address.district}, ${address.city}',
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => context.pushNamed('address-form', extra: address),
              ),
            ),
        ],
      ),
    ),
  );
}

class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({this.address, super.key});
  final Address? address;
  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final form = GlobalKey<FormState>();
  String label = '', city = '', district = '', line = '';
  bool busy = false;

  Future<void> _submit({bool delete = false}) async {
    if (busy) return;
    if (delete) {
      final yes = await confirm(
        context,
        'Adres kaldırılsın mı?',
        'Bu adresi yeni ilanlarında kullanamayacaksın.',
        'Kaldır',
      );
      if (!yes || !mounted) return;
    } else {
      if (!form.currentState!.validate()) return;
      form.currentState!.save();
    }
    setState(() => busy = true);
    try {
      final account = ref.read(accountProvider);
      if (delete) {
        await account.remove(widget.address!.id);
      } else {
        await account.save(
          Address(widget.address?.id ?? 0, label, city, district, line),
        );
      }
      if (!mounted) return;
      ref.invalidate(addressesProvider);
      ref.invalidate(myProductsProvider);
      ref.invalidate(productsByCategoryProvider);
      ref.invalidate(productDetailProvider);
      ref.invalidate(favoritesProvider);
      ref.invalidate(searchProvider);
      toast(context, delete ? 'Adres kaldırıldı.' : 'Adres kaydedildi.');
      context.pop();
    } catch (e) {
      if (mounted) toast(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.address;
    return Scaffold(
      appBar: AppBar(
        title: Text(entry == null ? 'Yeni adres' : 'Adresi düzenle'),
      ),
      body: Form(
        key: form,
        child: SingleChildScrollView(
          padding: contentPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EntryField(
                'Adres başlığı',
                entry?.label ?? '',
                80,
                (v) => label = v,
              ),
              EntryField('İl', entry?.city ?? '', 80, (v) => city = v),
              EntryField(
                'İlçe',
                entry?.district ?? '',
                80,
                (v) => district = v,
              ),
              EntryField(
                'Açık adres',
                entry?.line ?? '',
                300,
                (v) => line = v,
                lines: 3,
              ),
              const Text(
                'Keşfet ekranında yalnız il ve ilçe görünür.',
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: busy ? null : () => _submit(),
                child: const Text('Adresi kaydet'),
              ),
              if (entry != null)
                TextButton.icon(
                  onPressed: busy ? null : () => _submit(delete: true),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Adresi kaldır'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
