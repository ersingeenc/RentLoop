import 'package:dio/dio.dart';

typedef Json = Map<String, dynamic>;

class AdminApiService {
  const AdminApiService(this._dio);
  final Dio _dio;

  Future<List<Json>> categories() async =>
      (await _dio.get<List<dynamic>>('/api/v1/admin/categories')).data!
          .cast<Json>();

  Future<void> save(int? id, Json data) async {
    if (id == null) {
      await _dio.post<Json>('/api/v1/admin/categories', data: data);
    } else {
      await _dio.patch<Json>('/api/v1/admin/categories/$id', data: data);
    }
  }

  Future<Json> members(String q, int page) async => (await _dio.get<Json>(
    '/api/v1/admin/users',
    queryParameters: {'q': q, 'page': page},
  )).data!;

  Future<void> roles(int id, bool admin, bool moderator) async {
    await _dio.put<void>(
      '/api/v1/admin/users/$id/roles',
      data: {'admin': admin, 'moderator': moderator},
    );
  }
}
