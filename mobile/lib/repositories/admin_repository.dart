import '../models/member_page.dart';
import '../models/product_category.dart';
import '../services/admin_api_service.dart';

class AdminRepository {
  const AdminRepository(this._api);
  final AdminApiService _api;
  Future<List<ProductCategory>> categories() async =>
      (await _api.categories()).map(ProductCategory.fromJson).toList();

  Future<void> save(int? id, String name, String description, bool active) =>
      _api.save(id, {
        'name': name.trim(),
        'description': description.trim(),
        'active': active,
      });

  Future<MemberPage> users(String q, int page) async =>
      MemberPage.fromJson(await _api.members(q.trim(), page));

  Future<void> roles(int id, bool admin, bool moderator) =>
      _api.roles(id, admin, moderator);
}
