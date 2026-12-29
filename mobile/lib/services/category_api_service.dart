import 'package:dio/dio.dart';

import '../models/product_category.dart';

class CategoryApiService {
  const CategoryApiService(this._dio);

  final Dio _dio;

  Future<List<ProductCategory>> getActiveCategories() async {
    final response = await _dio.get<List<dynamic>>('/api/v1/categories');
    final rows = response.data ?? const <dynamic>[];

    return rows
        .whereType<Map<String, dynamic>>()
        .map(ProductCategory.fromJson)
        .toList(growable: false);
  }
}
