import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/security/token_keys.dart';
import '../models/auth_failure.dart';
import '../models/auth_session.dart';
import '../services/auth_api_service.dart';

class AuthRepository {
  AuthRepository(this._api, {FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final AuthApiService _api;
  final FlutterSecureStorage _storage;

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      await _api.register(
        fullName: fullName,
        email: email,
        password: password,
      );
    } on DioException catch (error) {
      throw AuthFailure(_messageFrom(error, 'Kayıt oluşturulamadı.'));
    }
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _api.login(email: email, password: password);
      await _storage.write(
        key: TokenKeys.accessToken,
        value: session.accessToken,
      );
      await _storage.write(
        key: TokenKeys.refreshToken,
        value: session.refreshToken,
      );
      return session;
    } on DioException catch (error) {
      throw AuthFailure(_messageFrom(error, 'Giriş yapılamadı.'));
    } on FormatException catch (error) {
      throw AuthFailure(error.message.toString());
    }
  }

  Future<void> logout() async {
    final refreshToken = await _storage.read(key: TokenKeys.refreshToken);

    try {
      if (refreshToken != null) {
        await _api.logout(refreshToken);
      }
    } on DioException {
      // Backend ulaşılamazsa cihazdaki tokenları yine de kaldır.
    } finally {
      await _storage.delete(key: TokenKeys.accessToken);
      await _storage.delete(key: TokenKeys.refreshToken);
    }
  }

  String _messageFrom(DioException error, String fallback) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) return message;

      if (data['code'] == 'EMAIL_ALREADY_EXISTS') {
        return 'Bu e-posta adresiyle zaten bir hesap var.';
      }
      if (data['code'] == 'INVALID_CREDENTIALS') {
        return 'E-posta veya parola hatalı.';
      }
    }

    if (error.response == null) {
      return 'Sunucuya ulaşılamadı. Backend çalışıyor mu?';
    }

    return fallback;
  }
}
