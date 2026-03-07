import 'package:dio/dio.dart';
import 'package:dot_app/core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple ApiService wrapper around Dio.
/// Update `BASE_URL` below to point to your backend.
/// 
/// ═══════════════════════════════════════════════════════════════════
/// 🔗 BACKEND DEVELOPER - BASE URL CONFIGURATION
/// ═══════════════════════════════════════════════════════════════════
/// 
/// CHANGE THIS LINE to match your backend URL:
/// From: static const String BASE_URL = 'https://api.example.com';
/// To:   static const String BASE_URL = 'https://dot-complete-backend.onrender.com';
/// 
/// Examples:
/// • Production default: 'https://dot-complete-backend.onrender.com'
/// • Override at build time: --dart-define=API_BASE_URL=https://your-api.com
/// 
/// ═══════════════════════════════════════════════════════════════════
class ApiService {
  static const String _defaultBaseUrl = 'https://dot-complete-backend.onrender.com';

  static const String _baseUrlFromDefine = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get BASE_URL {
    if (_baseUrlFromDefine.isNotEmpty) return _baseUrlFromDefine;
    return _defaultBaseUrl;
  }

  // Singleton implementation: one shared Dio instance across the app so
  // auth headers set by AuthProvider are available to all services.
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: BASE_URL,
      connectTimeout: Duration(seconds: AppConstants.connectionTimeout),
      receiveTimeout: Duration(seconds: AppConstants.receiveTimeout),
      headers: {
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(LogInterceptor(requestHeader: true, requestBody: true, responseHeader: true, responseBody: true));
  }

  /// HTTP GET method
  /// Usage: await apiService.get('/users/profile')
  /// With query params: await apiService.get('/activities/schedule', queryParameters: {'date': '2025-08-18'})
  Future<void> _ensureAuthHeader() async {
    try {
      if (_dio.options.headers['Authorization'] != null) return;
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');
      if (token != null && token.split('.').length == 3) {
        _dio.options.headers['Authorization'] = 'Bearer $token';
        // Light-weight log for debugging header injection (does NOT print token)
        debugPrint('ApiService: Authorization header set from SharedPreferences');
      } else {
        debugPrint('ApiService: no auth token found in SharedPreferences');
      }
    } catch (_) {
      // ignore errors - best-effort only
    }
  }

  Future<dynamic> get(String endpoint, {Map<String, dynamic>? queryParameters}) async {
    try {
      await _ensureAuthHeader();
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
      await _ensureAuthHeader();
      final isMultipart = data is FormData;
      final options = isMultipart
          ? Options(
              // Keep headers empty so Dio can set multipart boundary automatically.
              headers: <String, dynamic>{},
            )
          : Options(contentType: Headers.jsonContentType);
      final response = await _dio.post(endpoint, data: data, options: options);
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
      await _ensureAuthHeader();
      final isMultipart = data is FormData;
      final options = isMultipart
          ? Options(headers: <String, dynamic>{})
          : Options(contentType: Headers.jsonContentType);
      final response = await _dio.put(endpoint, data: data, options: options);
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
      await _ensureAuthHeader();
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

