import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/catalog_providers.dart';

class ProductImageView extends ConsumerWidget {
  const ProductImageView({
    required this.imageUrl,
    required this.height,
    this.width,
    this.borderRadius = 16,
    super.key,
  });

  final String? imageUrl;
  final double height;
  final double? width;
  final double borderRadius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = imageUrl;
    if (url == null || url.isEmpty) return _placeholder();

    final image = ref.watch(productImageBytesProvider(url));
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: image.when(
          loading: () => _placeholder(loading: true),
          error: (error, stackTrace) => _placeholder(),
          data: (bytes) => Image.memory(
            bytes,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _placeholder(),
          ),
        ),
      ),
    );
  }

  Widget _placeholder({bool loading = false}) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFE7EEE9),
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(
              Icons.inventory_2_outlined,
              size: 36,
              color: Color(0xFF12483F),
            ),
    );
  }
}
