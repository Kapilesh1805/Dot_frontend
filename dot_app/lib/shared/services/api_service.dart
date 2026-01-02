import 'package:dio/dio.dart';
import 'package:dot_app/core/constants/app_constants.dart';

/// Simple ApiService wrapper around Dio.
/// Update `BASE_URL` below to point to your backend.
/// 
/// ═══════════════════════════════════════════════════════════════════
/// 🔗 BACKEND DEVELOPER - BASE URL CONFIGURATION
/// ═══════════════════════════════════════════════════════════════════
/// 
/// CHANGE THIS LINE to match your backend URL:
/// From: static const String BASE_URL = 'http://localhost:3000';
/// To:   static const String BASE_URL = 'https://your-api.com';
/// 
/// Examples:
/// • Local: 'http://localhost:3000'
/// • Production: 'https://api.yourdomain.com'
/// • Android Emulator: 'http://10.0.2.2:3000'
/// 
/// ═══════════════════════════════════════════════════════════════════
class ApiService {
  static const String BASE_URL = 'http://localhost:3000';
  // ╔═══════════════════════════════════════════════════════════════╗
  // ║ UPDATE THIS BASE_URL WITH YOUR BACKEND URL                    ║
  // ║ This URL is used for all API endpoints throughout the app     ║
  // ╚═══════════════════════════════════════════════════════════════╝

  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: BASE_URL,
      connectTimeout: Duration(seconds: AppConstants.connectionTimeout),
      receiveTimeout: Duration(seconds: AppConstants.receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }

  /// HTTP GET method
  /// Usage: await apiService.get('/users/profile')
  /// With query params: await apiService.get('/activities/schedule', queryParameters: {'date': '2025-08-18'})
  Future<dynamic> get(String endpoint, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _dio.get(endpoint, queryParameters: queryParameters);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// HTTP POST method
  /// Usage: await apiService.post('/auth/login', data: {'email': 'user@example.com', 'password': 'pass123'})
  /// Expected: Backend responds with {"success": true, "data": {...}} or {"success": false, "message": "..."}
  Future<dynamic> post(String endpoint, {dynamic data}) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// HTTP PUT method
  /// Usage: await apiService.put('/activities/act_001', data: {'status': 'completed'})
  /// Expected: Backend responds with {"success": true, "message": "..."}
  Future<dynamic> put(String endpoint, {dynamic data}) async {
    try {
      final response = await _dio.put(endpoint, data: data);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// HTTP DELETE method
  /// Usage: await apiService.delete('/activities/act_001')
  /// Expected: Backend responds with {"success": true, "message": "..."}
  Future<dynamic> delete(String endpoint) async {
    try {
      final response = await _dio.delete(endpoint);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }
}