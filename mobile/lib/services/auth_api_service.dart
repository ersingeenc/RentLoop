import 'package:dio/dio.dart';

import '../models/auth_session.dart';

class AuthApiService {
  const AuthApiService(this._dio);

  final Dio _dio;

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await _dio.post<void>(
      '/api/v1/auth/register',
      data: {
        'fullName': fullName.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/login',
      data: {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );

    final body = response.data;
    if (body == null) {
      throw const FormatException('Sunucudan oturum bilgisi alınamadı.');
    }

    return AuthSession.fromJson(body);
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post<void>(
      '/api/v1/auth/logout',
      data: {'refreshToken': refreshToken},
    );
  }
}
