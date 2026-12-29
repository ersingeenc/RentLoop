import '../models/address.dart';
import '../models/auth_user.dart';
import '../models/notice.dart';
import '../services/account_api_service.dart';

class AccountRepository {
  const AccountRepository(this._api);
  final AccountApiService _api;

  Future<AuthUser> profile() async => AuthUser.fromJson(await _api.profile());

  Future<AuthUser> update(String name, String phone) async =>
      AuthUser.fromJson(await _api.update(name.trim(), phone.trim()));

  Future<List<Address>> addresses() async =>
      (await _api.addresses()).map(Address.fromJson).toList();

  Future<void> save(Address address) =>
      _api.saveAddress(address.id, address.toJson());
  Future<void> remove(int id) => _api.removeAddress(id);
  Future<NoticePage> notices(int page, bool unread) async =>
      NoticePage.fromJson(await _api.notices(page, unread));

  Future<void> markRead(int id) => _api.readNotice(id);
}
