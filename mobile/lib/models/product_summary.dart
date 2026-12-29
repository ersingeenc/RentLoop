class ProductSummary {
  const ProductSummary({
    required this.id,
    required this.title,
    required this.dailyPrice,
    required this.city,
    required this.district,
    required this.categoryId,
    required this.status,
    required this.ownerId,
    required this.coverImageUrl,
  });

  final int id;
  final String title;
  final double dailyPrice;
  final String city;
  final String district;
  final int categoryId;
  final String status;
  final int ownerId;
  final String? coverImageUrl;

  factory ProductSummary.fromJson(Map<String, dynamic> json) {
    return ProductSummary(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      dailyPrice: (json['dailyPrice'] as num?)?.toDouble() ?? 0,
      city: json['city'] as String? ?? '',
      district: json['district'] as String? ?? '',
      categoryId: (json['categoryId'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? '',
      ownerId: (json['ownerId'] as num?)?.toInt() ?? 0,
      coverImageUrl: json['coverImageUrl'] as String?,
    );
  }
}
