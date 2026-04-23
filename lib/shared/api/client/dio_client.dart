import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'auth_interceptor.dart';
import 'refresh_interceptor.dart';

class DioClient {
  DioClient._();

  static const String _prodBase = 'https://api.godrop.ng/v1';
  static const String _devBase = 'http://10.0.2.2:4000/api/v1';

  static String get _baseUrl => kDebugMode ? _devBase : _prodBase;

  static Dio? _instance;

  static Dio get instance {
    _instance ??= _build();
    return _instance!;
  }

  static Dio _build() {
    final refreshDio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(),
      RefreshInterceptor(dio: dio, refreshDio: refreshDio),
      if (kDebugMode)
        LogInterceptor(requestBody: true, responseBody: true, logPrint: (o) => debugPrint(o.toString())),
    ]);

    return dio;
  }
}
