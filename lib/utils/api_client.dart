import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:frontend/app.dart';

class ApiClient {
  static Dio createDio({String? token}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: kIsWeb ? null : const Duration(seconds: 20),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ),
    );

    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }

    // Add interceptors for logging or global error handling if needed
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          Logger.api("REQ: ${options.method} ${options.path}");
          return handler.next(options);
        },
        onResponse: (response, handler) {
          Logger.api(
            "RES [${response.statusCode}]: ${response.requestOptions.path}",
          );
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          Logger.error(
            "API ERROR: ${e.message} [${e.response?.statusCode}] for ${e.requestOptions.path}",
          );
          return handler.next(e);
        },
      ),
    );

    return dio;
  }
}
