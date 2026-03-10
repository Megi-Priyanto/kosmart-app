import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  // ── Emulator Android Studio (aktif sekarang) ──────────────────────────────
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  // HP Fisik (WiFi sama, IP laptop kamu):
  // static const String baseUrl = 'http://192.168.1.72:8000/api/v1';

  // Flutter Web di browser:
  // static const String baseUrl = 'http://localhost:8000/api/v1';
  // ─────────────────────────────────────────────────────────────────────────

  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static Dio? _dio;

  static Dio get dio {
    _dio ??= _createDio();
    return _dio!;
  }

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 120),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        // Log error detail di terminal Flutter
        print('❌ API ERROR: ${error.message}');
        print('❌ TYPE: ${error.type}');
        print('❌ URL: ${error.requestOptions.uri}');
        if (error.response != null) {
          print('❌ STATUS: ${error.response?.statusCode}');
          print('❌ DATA: ${error.response?.data}');
        }
        handler.next(error);
      },
    ));

    return dio;
  }

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }

  static Future<bool> hasToken() async {
    final token = await _storage.read(key: 'auth_token');
    return token != null && token.isNotEmpty;
  }

  static void reset() {
    _dio = null;
  }
}
