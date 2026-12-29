import '../models/product_category.dart';
import '../services/category_api_service.dart';

class CategoryRepository {
  const CategoryRepository(this._api);

  final CategoryApiService _api;

  Future<List<ProductCategory>> getActiveCategories() {
    return _api.getActiveCategories();
  }
}
