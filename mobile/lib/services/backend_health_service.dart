import 'package:dio/dio.dart';

class BackendHealthService {
  const BackendHealthService(this._dio);

  final Dio _dio;

  Future<String> check() async {
    final response = await _dio.get<Map<String, dynamic>>('/actuator/health');
    final status = response.data?['status'];

    if (response.statusCode != 200 || status != 'UP') {
      throw const FormatException('Backend sağlık kontrolü başarısız.');
    }

    return status as String;
  }
}
