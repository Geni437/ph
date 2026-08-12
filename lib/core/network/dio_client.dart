import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'network_interceptors.dart';

part 'dio_client.g.dart';

/// The shared [Dio] instance for any HTTP call that doesn't go through the
/// Supabase SDK directly (e.g. future calls to a custom Edge Function
/// endpoint). Timeouts are conservative defaults suitable for mobile
/// networks.
@Riverpod(keepAlive: true)
Dio dioClient(Ref ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
    ),
  );
  dio.interceptors.add(LoggingInterceptor());
  return dio;
}
