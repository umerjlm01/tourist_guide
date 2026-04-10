import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';

/// Configured Dio HTTP client with:
/// - Base URL and default headers
/// - Auth token interceptor
/// - Error handling interceptor
/// - Logging interceptor (debug only)
class DioClient {
  late final Dio _dio;

  Dio get dio => _dio;

  DioClient(SharedPreferences prefs) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeoutMs),
        receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeoutMs),
        headers: {
          'Content-Type': ApiConstants.contentType,
          'Accept': ApiConstants.accept,
        },
      ),
    );

    // Auth token interceptor — attaches Bearer token to every request
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = prefs.getString(AppConstants.authTokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = '${ApiConstants.bearer} $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) => handler.next(response),
        onError: (DioException error, handler) {
          // Log error for debugging
          // ignore: avoid_print
          print('[DioClient] Error: ${error.message} | ${error.response?.statusCode}');
          return handler.next(error);
        },
      ),
    );

    // Development logging interceptor
    _dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      error: true,
      requestHeader: false,
      responseHeader: false,
    ));
  }
}
