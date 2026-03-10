import 'package:dio/dio.dart';
import '../network/api_client.dart';

class AuthService {
  // ── Login ───────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Register ─────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await ApiClient.dio.post('/auth/register', data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Verify OTP ──────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await ApiClient.dio.post('/auth/verify-otp', data: {
        'email': email,
        'otp': otp,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Resend OTP ──────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> resendOtp({required String email}) async {
    try {
      final response = await ApiClient.dio.post('/auth/resend-otp', data: {
        'email': email,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Forgot Password ─────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    try {
      final response = await ApiClient.dio.post('/auth/forgot-password', data: {
        'email': email,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Logout ──────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> logout() async {
    try {
      final response = await ApiClient.dio.post('/auth/logout');
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Error Handler ────────────────────────────────────────────────────────
  static Map<String, dynamic> _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      return {
        'success': false,
        'message': data['message'] ?? 'Terjadi kesalahan',
        'errors': data['errors'] ?? {},
        'status': e.response!.statusCode,
        'email_unverified': data['email_unverified'] ?? false,
        'email': data['email'],
      };
    }
    return {
      'success': false,
      'message': 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
    };
  }
}