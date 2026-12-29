import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/address.dart';
import '../../providers/catalog_providers.dart';
import '../../providers/session_provider.dart';
import '../../providers/account_providers.dart';
import '../../widgets/common.dart';

class CreateProductScreen extends ConsumerStatefulWidget {
  const CreateProductScreen({super.key});

  @override
  ConsumerState<CreateProductScreen> createState() =>
      _CreateProductScreenState();
}

class _CreateProductScreenState extends ConsumerState<CreateProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  final _addressController = TextEditingController();
  final _imagePicker = ImagePicker();

  int? _categoryId;
  int? _addressId;
  XFile? _selectedImage;
  bool _saving = false;

  Future<void> _pickImage() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2000,
      maxHeight: 2000,
    );
    if (image == null || !mounted) return;
    setState(() => _selectedImage = image);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit(int fallbackCategoryId) async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İlan için bir fotoğraf seçmelisin.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final product = await ref
          .read(productRepositoryProvider)
          .createProduct(
            categoryId: _categoryId ?? fallbackCategoryId,
            title: _titleController.text,
            description: _descriptionController.text,
            dailyPrice: double.parse(
              _priceController.text.trim().replaceAll(',', '.'),
            ),
            city: _cityController.text,
            district: _districtController.text,
            addressLine: _addressController.text,
            addressId: _addressId,
            image: _selectedImage!,
          );

      if (!mounted) return;
      ref.invalidate(productsByCategoryProvider(product.summary.categoryId));
      ref.invalidate(myProductsProvider);
      ref.invalidate(addressesProvider);
      ref.invalidate(searchProvider);
      ref.invalidate(profileProvider);
      // The first listing activates the owner role on the server.
      try {
        final user = await ref.read(accountProvider).profile();
        if (!mounted) return;
        ref.read(sessionProvider.notifier).updateProfile(user);
      } catch (_) {
        // The listing was saved. The profile screen can reload the role.
      }
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('İlanın keşfete eklendi.')));
      if (context.canPop()) {
        context.pop();
      } else {
        context.goNamed('home');
      }
    } catch (e) {
      if (mounted) toast(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final addresses =
        ref.watch(addressesProvider).asData?.value ?? const <Address>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Yeni ilan')),
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _CategoryLoadMessage(
          onRetry: () => ref.invalidate(categoriesProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Text(
                  'İlan oluşturmak için önce aktif kategori gerekir.',
                ),
              ),
            );
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9EEE7),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.loop_rounded, color: Color(0xFF12483F)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Kullanmadığın eşya, başka birinin işine yarasın.',
                          style: TextStyle(
                            color: Color(0xFF24443A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                _sectionTitle('Eşyanı tanıt'),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: _categoryId ?? items.first.id,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: [
                    for (final category in items)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _categoryId = value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'İlan başlığı',
                    hintText: 'Örn. Aynasız fotoğraf makinesi',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                  validator: (value) => _required(value, 'İlan başlığı'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 3000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama',
                    hintText: 'Eşyanın durumu ve kullanım bilgileri',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                  validator: (value) => _required(value, 'Açıklama'),
                ),
                const SizedBox(height: 18),
                _sectionTitle('Ürün fotoğrafı'),
                const SizedBox(height: 10),
                Container(
                  height: 210,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7EEE9),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFDCE5DF)),
                  ),
                  child: _selectedImage == null
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 42,
                                color: Color(0xFF12483F),
                              ),
                              SizedBox(height: 8),
                              Text('İlanında görünecek fotoğrafı seç'),
                            ],
                          ),
                        )
                      : Image.file(
                          File(_selectedImage!.path),
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  size: 42,
                                ),
                              ),
                        ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _selectedImage == null
                            ? 'JPG veya PNG, en fazla 5 MB'
                            : _selectedImage!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF68766F),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _saving ? null : _pickImage,
                      icon: Icon(
                        _selectedImage == null
                            ? Icons.photo_library_outlined
                            : Icons.edit_outlined,
                      ),
                      label: Text(
                        _selectedImage == null ? 'Fotoğraf seç' : 'Değiştir',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _sectionTitle('Ücret ve konum'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Günlük kira ücreti',
                    prefixText: '₺ ',
                    suffixText: '/ gün',
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(
                      (value ?? '').trim().replaceAll(',', '.'),
                    );
                    if (parsed == null ||
                        !parsed.isFinite ||
                        parsed < 0.01 ||
                        parsed >= 10000000000) {
                      return '0’dan büyük bir ücret gir.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                if (addresses.isNotEmpty) ...[
                  DropdownButtonFormField<int>(
                    initialValue: _addressId ?? 0,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Teslim adresi',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: 0,
                        child: Text('Yeni adres gir'),
                      ),
                      for (final entry in addresses)
                        DropdownMenuItem<int>(
                          value: entry.id,
                          child: Text(
                            '${entry.label} · ${entry.district} · ${entry.line}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            final entry = addresses
                                .where((a) => a.id == value)
                                .firstOrNull;
                            setState(() {
                              _addressId = entry?.id;
                              _cityController.text = entry?.city ?? '';
                              _districtController.text = entry?.district ?? '';
                              _addressController.text = entry?.line ?? '';
                            });
                          },
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  readOnly: _addressId != null,
                  maxLength: 80,
                  controller: _cityController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'İl',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  validator: (value) => _required(value, 'İl'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  readOnly: _addressId != null,
                  maxLength: 80,
                  controller: _districtController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'İlçe',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                  validator: (value) => _required(value, 'İlçe'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  readOnly: _addressId != null,
                  controller: _addressController,
                  minLines: 2,
                  maxLines: 3,
                  maxLength: 300,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Açık adres',
                    hintText: 'Teslim için kullanılacak adres',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                  validator: (value) => _required(value, 'Açık adres'),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Text(
                    'Açık adres keşfet ekranında gösterilmez.',
                    style: TextStyle(color: Color(0xFF68766F), fontSize: 12),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _saving ? null : () => _submit(items.first.id),
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.publish_rounded),
                  label: Text(_saving ? 'İlan ekleniyor…' : 'İlanı yayınla'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w800),
  );

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label boş olamaz.';
    return null;
  }
}

class _CategoryLoadMessage extends StatelessWidget {
  const _CategoryLoadMessage({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 36),
            const SizedBox(height: 10),
            const Text('Kategoriler alınamadı.'),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar dene'),
            ),
          ],
        ),
      ),
    );
  }
}
