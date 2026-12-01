import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';

/// Plain REST client for endpoints not covered by the Supabase SDK.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'apikey': Env.supabasePublishableKey},
    ),
  )..options.baseUrl = Env.supabaseUrl;
  ref.onDispose(dio.close);
  return dio;
});

enum BackendStatus { reachable, unreachable }

class BackendHealthService {
  const BackendHealthService(this._dio);

  final Dio _dio;

  Future<BackendStatus> check() async {
    try {
      final response = await _dio.get<Object?>('/auth/v1/health');
      final ok = (response.statusCode ?? 500) < 400;
      return ok ? BackendStatus.reachable : BackendStatus.unreachable;
    } on DioException {
      return BackendStatus.unreachable;
    }
  }
}

final backendHealthServiceProvider = Provider<BackendHealthService>(
  (ref) => BackendHealthService(ref.watch(dioProvider)),
);

final backendStatusProvider = FutureProvider.autoDispose<BackendStatus>(
  (ref) => ref.watch(backendHealthServiceProvider).check(),
);
