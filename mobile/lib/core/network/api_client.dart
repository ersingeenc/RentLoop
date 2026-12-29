import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../models/auth_session.dart';
import '../../providers/session_provider.dart';
import '../security/token_keys.dart';

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);

final dioProvider = Provider<Dio>((ref) {
  // Recreate the repository graph when the signed-in account changes.
  ref.watch(sessionProvider.select((user) => user?.id));
  final session = ref.read(sessionProvider.notifier);
  final epoch = session.generation;
  const storage = FlutterSecureStorage();
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 7),
      receiveTimeout: const Duration(seconds: 12),
      headers: const {'Accept': 'application/json'},
    ),
  );
  bool current() => epoch == session.generation;

  Future<bool> refresh() async {
    final tokens = session.tokens;
    if (!current() || tokens == null) return false;
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/api/v1/auth/refresh',
        data: {'refreshToken': tokens.refreshToken},
      );
      if (!current()) return false;
      final next = AuthSession.fromJson(response.data!);
      if (next.user.id != tokens.user.id) return false;
      await storage.write(
        key: TokenKeys.refreshToken,
        value: next.refreshToken,
      );
      if (!current()) return false;
      await storage.write(key: TokenKeys.accessToken, value: next.accessToken);
      if (!current()) return false;
      session.renew(next);
      return true;
    } on DioException catch (e) {
      if (current() &&
          (e.response?.statusCode == 401 || e.response?.statusCode == 403)) {
        await storage.delete(key: TokenKeys.accessToken);
        await storage.delete(key: TokenKeys.refreshToken);
        if (current()) session.clear();
      }
      return false;
    }
  }

  Future<bool>? pending;
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        if (!current()) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.cancel,
            ),
          );
          return;
        }
        final tokens = session.tokens;
        if (tokens != null && !options.path.startsWith('/api/v1/auth/')) {
          options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final req = error.requestOptions;
        final tokens = session.tokens;
        if (error.response?.statusCode != 401 ||
            !current() ||
            tokens == null ||
            req.path.startsWith('/api/v1/auth/') ||
            req.extra['retried'] == true) {
          handler.next(error);
          return;
        }
        try {
          if (req.headers['Authorization'] == 'Bearer ${tokens.accessToken}') {
            pending ??= refresh().whenComplete(() {
              pending = null;
            });
            if (!await pending!) {
              handler.next(error);
              return;
            }
          }
          if (!current()) {
            handler.next(error);
            return;
          }
          req.extra['retried'] = true;
          final data = req.data;
          if (data is FormData) req.data = data.clone();
          final result = await dio.fetch<dynamic>(req);
          handler.resolve(result);
        } on DioException catch (retryError) {
          handler.next(retryError);
        } catch (_) {
          handler.next(error);
        }
      },
    ),
  );
  ref.onDispose(() => dio.close(force: true));
  return dio;
});
