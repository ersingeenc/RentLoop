import 'package:dio/dio.dart';

typedef Json = Map<String, dynamic>;

class AccountApiService {
  const AccountApiService(this._dio);
  final Dio _dio;

  Future<Json> profile() async => (await _dio.get<Json>('/api/v1/me')).data!;

  Future<Json> update(String fullName, String phone) async =>
      (await _dio.patch<Json>(
        '/api/v1/me',
        data: {'fullName': fullName, 'phone': phone},
      )).data!;

  Future<List<Json>> addresses() async =>
      (await _dio.get<List<dynamic>>('/api/v1/me/addresses')).data!
          .cast<Json>();

  Future<void> saveAddress(int id, Json data) async {
    if (id == 0) {
      await _dio.post<Json>('/api/v1/me/addresses', data: data);
    } else {
      await _dio.patch<Json>('/api/v1/me/addresses/$id', data: data);
    }
  }

  Future<void> removeAddress(int id) async {
    await _dio.delete<void>('/api/v1/me/addresses/$id');
  }

  Future<Json> notices(int page, bool unread) async => (await _dio.get<Json>(
    '/api/v1/me/notifications',
    queryParameters: {'page': page, 'unread': unread},
  )).data!;

  Future<void> readNotice(int id) async {
    await _dio.patch<Json>('/api/v1/me/notifications/$id/read');
  }
}
