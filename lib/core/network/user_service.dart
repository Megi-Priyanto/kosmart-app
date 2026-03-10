import 'package:dio/dio.dart';
import '../network/api_client.dart';

class UserService {
  // ── Dashboard ─────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getDashboard({
    String? search,
    String? kota,
    int page = 1,
  }) async {
    try {
      final response = await ApiClient.dio.get('/user/dashboard', queryParameters: {
        if (search != null) 'search': search,
        if (kota != null) 'kota': kota,
        'page': page,
      });
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Rooms ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getRooms({
    int? tempatKosId,
    String? type,
    String? floor,
    int? maxPrice,
    int page = 1,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        '/rooms',
        queryParameters: {
          if (tempatKosId != null) 'tempat_kos_id': tempatKosId,
          if (type != null) 'type': type,
          if (floor != null) 'floor': floor,
          if (maxPrice != null) 'max_price': maxPrice,
          'page': page,
        },
      );
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> getRoom(int roomId) async {
    try {
      final response = await ApiClient.dio.get('/rooms/$roomId');
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Booking ───────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getBookingCreate(int roomId) async {
    try {
      final response = await ApiClient.dio.get('/user/booking/$roomId/create');
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> storeBooking({
    required int roomId,
    required String startDate,
    required String paymentMethod,
    String? paymentSubMethod,
    required dynamic depositProof,
  }) async {
    try {
      final formData = FormData.fromMap({
        'start_date': startDate,
        'payment_method': paymentMethod,
        if (paymentSubMethod != null) 'payment_sub_method': paymentSubMethod,
        'deposit_proof': await MultipartFile.fromFile(depositProof),
        'agreement': '1',
      });
      final response = await ApiClient.dio.post(
        '/user/booking/$roomId/store',
        data: formData,
      );
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> getBookingStatus() async {
    try {
      final response = await ApiClient.dio.get('/user/booking/status');
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Billing ───────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getBillings({
    String? status,
    int? year,
    int page = 1,
  }) async {
    try {
      final response = await ApiClient.dio.get('/user/billing', queryParameters: {
        if (status != null) 'status': status,
        if (year != null) 'year': year,
        'page': page,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> getBilling(int billingId) async {
    try {
      final response = await ApiClient.dio.get('/user/billing/$billingId');
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> getPaymentInfo(int billingId) async {
    try {
      final response = await ApiClient.dio.get('/user/billing/$billingId/payment-info');
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> submitPayment({
    required int billingId,
    required String paymentType,
    String? paymentSubMethod,
    required dynamic paymentProof,
    required String paymentDate,
    required double amount,
    String? notes,
  }) async {
    try {
      final formData = FormData.fromMap({
        'payment_type': paymentType,
        if (paymentSubMethod != null) 'payment_sub_method': paymentSubMethod,
        'payment_proof': await MultipartFile.fromFile(paymentProof),
        'payment_date': paymentDate,
        'amount': amount.toString(),
        if (notes != null) 'notes': notes,
      });
      final response = await ApiClient.dio.post(
        '/user/billing/$billingId/pay',
        data: formData,
      );
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Profile ───────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await ApiClient.dio.get('/user/profile');
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    String? phone,
  }) async {
    try {
      final response = await ApiClient.dio.put('/user/profile', data: {
        'name': name,
        if (phone != null) 'phone': phone,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await ApiClient.dio.put('/user/profile/password', data: {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Status ────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getStatusBooking({String? rentId}) async {
    try {
      final response = await ApiClient.dio.get('/user/status/booking', queryParameters: {
        if (rentId != null) 'rent_id': rentId,
      });
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> getStatusBilling() async {
    try {
      final response = await ApiClient.dio.get('/user/status/billing');
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ← BARU: endpoint checkout yang sebelumnya belum ada
  static Future<Map<String, dynamic>> getStatusCheckout({String? rentId}) async {
    try {
      final response = await ApiClient.dio.get('/user/status/checkout', queryParameters: {
        if (rentId != null) 'rent_id': rentId,
      });
      return {'success': true, 'data': response.data['data']};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ── Error handler ─────────────────────────────────────────────────────────
  static Map<String, dynamic> _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      return {
        'success': false,
        'message': data['message'] ?? 'Terjadi kesalahan',
        'errors': data['errors'] ?? {},
      };
    }
    return {
      'success': false,
      'message': 'Tidak dapat terhubung ke server.',
    };
  }
}