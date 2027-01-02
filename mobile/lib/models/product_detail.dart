import 'product_summary.dart';

class ProductImage {
  const ProductImage({required this.id, required this.imageUrl, required this.sortOrder});

  final int id;
  final String imageUrl;
  final int sortOrder;

  factory ProductImage.fromJson(Map<String, dynamic> json) => ProductImage(
    id: (json['id'] as num?)?.toInt() ?? 0,
    imageUrl: json['imageUrl'] as String? ?? '',
    sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
  );
}

class ProductDetail {
  const ProductDetail({
    required this.summary,
    required this.description,
    required this.ownerDisplayName,
    required this.ownerPhone,
    required this.addressLine,
    required this.isFavorite,
    required this.images,
  });

  final ProductSummary summary;
  final String description;
  final String ownerDisplayName;
  final String? ownerPhone;
  final String? addressLine;
  final bool isFavorite;
  final List<ProductImage> images;

  factory ProductDetail.fromJson(Map<String, dynamic> json) => ProductDetail(
    summary: ProductSummary.fromJson(json),
    description: json['description'] as String? ?? '',
    ownerDisplayName: json['ownerDisplayName'] as String? ?? 'RentLoop üyesi',
    ownerPhone: json['ownerPhone'] as String?,
    addressLine: json['addressLine'] as String?,
    isFavorite: json['favorite'] as bool? ?? false,
    images: (json['images'] as List<dynamic>? ?? const [])
      .whereType<Map<String, dynamic>>()
      .map(ProductImage.fromJson)
      .toList(growable: false),
  );
}
