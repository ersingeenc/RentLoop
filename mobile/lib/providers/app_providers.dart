import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../services/backend_health_service.dart';

final backendHealthServiceProvider = Provider<BackendHealthService>((ref) {
  return BackendHealthService(ref.watch(dioProvider));
});

final backendHealthProvider = FutureProvider<String>((ref) {
  return ref.watch(backendHealthServiceProvider).check();
});
