import 'package:dot_app/shared/services/api_service.dart';
/// Authentication Service - Backend connectivity
/// This service handles all authentication-related API calls
/// 
/// ═══════════════════════════════════════════════════════════════════
/// 🔗 BACKEND DEVELOPER - START HERE
/// ═══════════════════════════════════════════════════════════════════
/// 
/// BASE API URL: http://localhost:3000  (Change this to your backend URL)
/// 
/// API ENDPOINTS NEEDED:
/// 1. POST /auth/login
/// 2. POST /auth/register
/// 3. POST /auth/forgot-password
/// 4. POST /auth/logout
/// 
/// Update the base URL in: lib/shared/services/api_service.dart
/// Look for: baseUrl: AppConstants.baseUrl,
/// 
/// ═══════════════════════════════════════════════════════════════════
class AuthService {
  final ApiService _apiService;

  AuthService(this._apiService);

  /// Login user with email and password
  /// TODO: Implement when backend is ready
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  /// LOGIN ENDPOINT DETAILS
  /// ═══════════════════════════════════════════════════════════════════
  /// 
  /// FULL URL: POST http://localhost:3000/auth/login
  /// (Replace localhost:3000 with your actual backend URL)
  /// 
  /// Headers required:
  ///   Content-Type: application/json
  ///   Accept: application/json
  /// 
  /// REQUEST FORMAT:
  /// {
  ///   "email": "user@example.com",
  ///   "password": "password123"
  /// }
  /// 
  /// RESPONSE FORMAT (Success):
  /// {
  ///   "success": true,
  ///   "token": "jwt_token_here",
  ///   "user": {
  ///     "id": "user_id",
  ///     "email": "user@example.com",
  ///     "name": "User Name"
  ///   }
  /// }
  /// 
  /// RESPONSE FORMAT (Error):
  /// {
  ///   "success": false,
  ///   "message": "Invalid credentials"
  /// }
  /// 
  /// HTTP Status Codes:
  ///   200: Success
  ///   400: Bad request (missing fields)
  ///   401: Unauthorized (wrong credentials)
  ///   500: Server error
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response['success'] == true) {
        // Save token to secure storage
        // TODO: Implement when backend is ready
        // await _secureStorage.write(key: 'auth_token', value: response['token']);
        
        return LoginResponse(
          success: true,
          token: response['token'],
          message: 'Login successful',
        );
      } else {
        return LoginResponse(
          success: false,
          message: response['message'] ?? 'Login failed',
        );
      }
    } catch (e) {
      return LoginResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  /// Register new user
  /// TODO: Implement when backend is ready
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  /// REGISTER ENDPOINT DETAILS
  /// ═══════════════════════════════════════════════════════════════════
  /// 
  /// FULL URL: POST http://localhost:3000/auth/register
  /// (Replace localhost:3000 with your actual backend URL)
  /// 
  /// REQUEST FORMAT:
  /// {
  ///   "email": "newuser@example.com",
  ///   "password": "password123",
  ///   "name": "User Name"
  /// }
  /// 
  /// RESPONSE FORMAT (Success):
  /// {
  ///   "success": true,
  ///   "message": "Registration successful"
  /// }
  /// 
  /// RESPONSE FORMAT (Error):
  /// {
  ///   "success": false,
  ///   "message": "Email already registered"
  /// }
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  Future<RegisterResponse> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _apiService.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'name': name,
        },
      );

      if (response['success'] == true) {
        return RegisterResponse(
          success: true,
          message: 'Registration successful',
        );
      } else {
        return RegisterResponse(
          success: false,
          message: response['message'] ?? 'Registration failed',
        );
      }
    } catch (e) {
      return RegisterResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  /// Forgot password
  /// TODO: Implement when backend is ready
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  /// FORGOT PASSWORD ENDPOINT DETAILS
  /// ═══════════════════════════════════════════════════════════════════
  /// 
  /// FULL URL: POST http://localhost:3000/auth/forgot-password
  /// (Replace localhost:3000 with your actual backend URL)
  /// 
  /// REQUEST FORMAT:
  /// {
  ///   "email": "user@example.com"
  /// }
  /// 
  /// RESPONSE FORMAT (Success):
  /// {
  ///   "success": true,
  ///   "message": "Reset link sent to your email"
  /// }
  /// 
  /// RESPONSE FORMAT (Error):
  /// {
  ///   "success": false,
  ///   "message": "Email not found"
  /// }
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  Future<ForgotPasswordResponse> forgotPassword({
    required String email,
  }) async {
    try {
      final response = await _apiService.post(
        '/auth/forgot-password',
        data: {
          'email': email,
        },
      );

      if (response['success'] == true) {
        return ForgotPasswordResponse(
          success: true,
          message: 'Reset link sent to your email',
        );
      } else {
        return ForgotPasswordResponse(
          success: false,
          message: response['message'] ?? 'Failed to process request',
        );
      }
    } catch (e) {
      return ForgotPasswordResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  /// Logout user
  /// TODO: Implement when backend is ready
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  /// LOGOUT ENDPOINT DETAILS
  /// ═══════════════════════════════════════════════════════════════════
  /// 
  /// FULL URL: POST http://localhost:3000/auth/logout
  /// (Replace localhost:3000 with your actual backend URL)
  /// 
  /// Headers required:
  ///   Authorization: Bearer <user_token>
  ///   Content-Type: application/json
  /// 
  /// REQUEST FORMAT:
  /// {} (Empty body or send user_id if needed)
  /// 
  /// RESPONSE FORMAT (Success):
  /// {
  ///   "success": true,
  ///   "message": "Logged out successfully"
  /// }
  /// 
  /// ═══════════════════════════════════════════════════════════════════
  Future<void> logout() async {
    try {
      await _apiService.post('/auth/logout');
      // Clear local storage
      // TODO: Implement when backend is ready
      // await _secureStorage.delete(key: 'auth_token');
    } catch (e) {
      throw Exception('Logout failed: ${e.toString()}');
    }
  }
}

/// Response models for authentication

class LoginResponse {
  final bool success;
  final String? token;
  final String message;
  final UserData? user;

  LoginResponse({
    required this.success,
    this.token,
    required this.message,
    this.user,
  });
}

class RegisterResponse {
  final bool success;
  final String message;

  RegisterResponse({
    required this.success,
    required this.message,
  });
}

class ForgotPasswordResponse {
  final bool success;
  final String message;

  ForgotPasswordResponse({
    required this.success,
    required this.message,
  });
}

class UserData {
  final String id;
  final String email;
  final String name;

  UserData({
    required this.id,
    required this.email,
    required this.name,
  });
}
