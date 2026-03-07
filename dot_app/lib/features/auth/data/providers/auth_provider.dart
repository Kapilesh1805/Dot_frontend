import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:dot_app/core/models/user_role.dart';
import 'package:dot_app/shared/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  UserRole? _userRole;
  String? _userId;
  String? _userName;
  String? _userEmail;
  String? _authToken;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserRole? get userRole => _userRole;
  String? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get authToken => _authToken;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    // Initialize - check if user was previously logged in
    _loadStoredAuth();
  }

  /// Simple JWT format check (header.payload.signature)
  bool _isJwt(String? token) {
    if (token == null) return false;
    return token.split('.').length == 3;
  }

  /// Load stored authentication from local storage (if implemented)
  Future<void> _loadStoredAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');
      if (token != null && token.isNotEmpty) {
        _authToken = token;

        // Only set header and try to fetch profile when token looks like a JWT
        if (_isJwt(_authToken)) {
          _apiService.setAuthToken(_authToken!);

          final profile = await fetchProfile();
          if (profile != null) {
            // Map common profile keys to our local fields
            _userId = (profile['userId'] ?? profile['id'] ?? profile['user_id'] ?? profile['uid'])?.toString();
            _userName = (profile['userName'] ?? profile['name'] ?? profile['username'])?.toString();
            _userEmail = (profile['userEmail'] ?? profile['email'])?.toString();
            final roleString = profile['role'] ?? profile['userRole'] ?? profile['roleName'];
            if (roleString != null) {
              _userRole = UserRole.fromString(roleString.toString());
            }
            _isAuthenticated = true;
            debugPrint('✅ Restored session from stored auth token');
          }
        } else {
          debugPrint('⚠️ Stored auth token is not a JWT - skipping profile restore');
          // Remove non-JWT token to avoid repeated server errors
          try {
            await prefs.remove('authToken');
          } catch (e) {
            debugPrint('Warning removing invalid stored token: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('Error while loading stored auth: $e');
    } finally {
      notifyListeners();
    }
  }

  /// Login user with email and password
  /// 
  /// ========================================
  /// 🔧 BACKEND CONNECTIVITY - ROLE-BASED LOGIN
  /// ========================================
  /// Backend Endpoint: POST /auth/login
  /// 
  /// Request Body:
  /// {
  ///   "email": "user@example.com",
  ///   "password": "password123"
  /// }
  /// 
  /// Expected Response:
  /// {
  ///   "success": true,
  ///   "data": {
  ///     "token": "eyJhbGciOiJIUzI1NiIs...",
  ///     "userId": "user_123",
  ///     "userName": "John Doe",
  ///     "userEmail": "john@example.com",
  ///     "role": "super_admin" // or "therapist" or "children"
  ///   }
  /// }
  ///
  /// Role Options:
  /// - "super_admin" or "superadmin" → All pages access (Super Admin Dashboard)
  /// - "therapist" → Children, Activity, Reports pages
  /// - "children" or "child" → Activities, Progress, Profile pages
  /// 
  /// Role-Based Navigation:
  /// After successful login, main.dart Consumer checks isAuthenticated && userRole != null
  /// DashboardLayout receives userRole and routes to role-specific pages via _getPagesByRole()
  /// ========================================
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simulate delay for better UX
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      // ========================================
      // � BACKEND API LOGIN - attempt real backend login
      // ========================================
      try {
        final response = await _apiService.post('/api/auth/login', data: {
          'email': email,
          'password': password,
        });

        if (response is Map<String, dynamic>) {
          final success = response['success'] ?? true;
          if (success) {
            // Normalize data payload coming from backend
            Map<String, dynamic> data = {};
            if (response.containsKey('data') && response['data'] is Map) {
              data = Map<String, dynamic>.from(response['data']);
            } else if (response.containsKey('user') && response['user'] is Map) {
              data = Map<String, dynamic>.from(response['user']);
            } else {
              data = Map<String, dynamic>.from(response);
            }

            _authToken = (response['token'] ?? data['token'])?.toString();
            if (!_isJwt(_authToken)) {
              debugPrint('❌ Backend login did not return a valid JWT');
              _errorMessage = 'Login failed. Invalid authentication token received.';
            } else {
              final roleString = data['role'] ?? data['userRole'] ?? response['role'];
              if (roleString != null) {
                _userRole = UserRole.fromString(roleString.toString());
              }
              _userId = (data['userId'] ?? data['id'])?.toString();
              // Build a display name from available fields
              final firstName = data['firstName'] ?? data['first_name'];
              final lastName = data['lastName'] ?? data['last_name'];
              _userName = (data['userName'] ?? data['name'] ?? ((firstName != null || lastName != null) ? '${firstName ?? ''} ${lastName ?? ''}'.trim() : null))?.toString();
              _userEmail = (data['userEmail'] ?? data['email'])?.toString();
              _isAuthenticated = true;

              _apiService.setAuthToken(_authToken!);
              try {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('authToken', _authToken!);
              } catch (e) {
                debugPrint('Warning: failed to persist auth token: $e');
              }

              // Try to fetch full profile after login and populate provider state
              try {
                final prof = await fetchProfile();
                if (prof != null) {
                  debugPrint('✅ Profile loaded after login: ${prof['email'] ?? prof['id']}');
                }
              } catch (e) {
                debugPrint('⚠️ Failed to fetch profile after login: $e');
              }

              _isLoading = false;
              debugPrint('✅ LOGIN SUCCESS - Backend');
              debugPrint('   Role: ${_userRole?.displayName}');
              debugPrint('   User: $_userName');
              notifyListeners();
              return true;
            }
          } else {
            debugPrint('⚠️ Backend login returned success=false: ${response['message'] ?? response}');
            _errorMessage = (response['message'] ?? response['error'] ?? 'Invalid email or password').toString();
          }
        } else {
          _errorMessage = 'Unexpected response from server';
        }
      } catch (e) {
        debugPrint('❌ Backend login request failed: $e');
        _errorMessage = 'Unable to login. Please check your connection and try again.';
      }
      // Backend login failed: ensure auth state remains unauthenticated
      _userRole = null;
      _userId = null;
      _userName = null;
      _userEmail = null;
      _authToken = null;
      _isAuthenticated = false;
      _apiService.clearAuthToken();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('authToken');
      } catch (e) {
        debugPrint('Warning: failed to clear stored auth token after login failure: $e');
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Login error: $e';
      debugPrint('❌ LOGIN ERROR: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register new user
  /// 
  /// Backend Endpoint: POST /auth/register
  /// 
  /// Request Body:
  /// {
  ///   "name": "John Doe",
  ///   "email": "john@example.com",
  ///   "password": "password123",
  ///   "role": "therapist" // "super_admin", "therapist", "children"
  /// }
  /// 
  /// Expected Response:
  /// {
  ///   "success": true,
  ///   "message": "User registered successfully",
  ///   "data": {
  ///     "userId": "user_123",
  ///     "token": "eyJhbGciOiJIUzI1NiIs..."
  ///   }
  /// }
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? adminToken, // Optional: token of an authenticated superuser performing this action
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Save previous token to restore later
    final prevToken = _authToken;
    bool usedTempAdminToken = false;

    try {
      // If an adminToken is provided and looks like a JWT, temporarily set it on the ApiService
      if (adminToken != null && _isJwt(adminToken)) {
        _apiService.setAuthToken(adminToken);
        usedTempAdminToken = true;
      }

      final response = await _apiService.post('/api/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'role': role.backendValue,
      });

      if (response is Map<String, dynamic>) {
        final success = response['success'] ?? false;
        if (success) {
          _errorMessage = null;
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage = response['message'] ?? 'Registration failed';
        }
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      // Improve error messaging for Dio responses (show backend message/details)
      String message = 'Registration error';
      try {
        if (e is DioException) {
          final responseData = e.response?.data;
          if (responseData is Map<String, dynamic>) {
            // If backend provided validation errors array, convert to readable string
            if (responseData['errors'] is List) {
              final errors = (responseData['errors'] as List)
                  .map((err) {
                    if (err is Map<String, dynamic>) {
                      final field = err['field'] ?? 'field';
                      final msg = err['message'] ?? err['msg'] ?? err.toString();
                      return '$field: $msg';
                    }
                    return err.toString();
                  })
                  .join('; ');
              final top = responseData['message'] ?? 'Validation failed';
              message = '$top: $errors';
            } else {
              message = responseData['message']?.toString() 
                  ?? responseData['error']?.toString() 
                  ?? responseData.toString();
            }
          } else if (responseData != null) {
            message = responseData.toString();
          } else {
            message = e.message ?? e.toString();
          }
        } else {
          message = e.toString();
        }
      } catch (_) {
        message = e.toString();
      }

      _errorMessage = message;
      debugPrint('Registration error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    } finally {
      // Restore previous auth header (if it was overridden by adminToken)
      if (usedTempAdminToken) {
        if (prevToken != null && _isJwt(prevToken)) {
          _apiService.setAuthToken(prevToken);
        } else {
          _apiService.clearAuthToken();
        }
      }
    }
  }

  /// Logout user
  /// 
  /// Backend Endpoint: POST /auth/logout
  /// 
  /// Expected Response:
  /// {
  ///   "success": true,
  ///   "message": "Logged out successfully"
  /// }
  Future<void> logout() async {
    try {
      await _apiService.post('/api/auth/logout', data: {});
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      // Clear local state regardless of backend response
      _userRole = null;
      _userId = null;
      _userName = null;
      _userEmail = null;
      _authToken = null;
      _isAuthenticated = false;
      _errorMessage = null;

      // Clear auth token from API service
      _apiService.clearAuthToken();

      // Remove persisted auth token if present
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('authToken');
      } catch (e) {
        debugPrint('Warning: failed to remove stored auth token: $e');
      }

      notifyListeners();
    }
  }

  /// Helper: fetch current profile from backend
  Map<String, dynamic>? _profile;

  Map<String, dynamic>? get userProfile => _profile;

  Future<Map<String, dynamic>?> fetchProfile() async {
    // If no valid JWT is present, skip calling protected endpoint
    if (!_isJwt(_authToken)) {
      print('⚠️ fetchProfile: no valid JWT present, skipping profile fetch');
      return null;
    }

    try {
      final response = await _apiService.get('/api/auth/profile');
      if (response is Map<String, dynamic>) {
        final success = response['success'];
        if (success == null || success == true) {
          final data = response['data'] ?? response;
          if (data is Map<String, dynamic>) {
            print('✅ fetchProfile: $data');
            // Update local auth fields from profile
            _profile = Map<String, dynamic>.from(data);
            _userId = _profile?['id']?.toString() ?? _profile?['userId']?.toString() ?? _userId;
            _userName = _profile?['fullName'] ?? _profile?['name'] ?? _userName;
            _userEmail = _profile?['email']?.toString() ?? _userEmail;
            final roleString = _profile?['role'] as String?;
            if (roleString != null) _userRole = UserRole.fromString(roleString);
            notifyListeners();
            return Map<String, dynamic>.from(data);
          }
        } else {
          print('⚠️ fetchProfile returned success=false: ${response['message']}');
        }
      }
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 401) {
        // Production token can change across environments; clear stale auth state on 401.
        _authToken = null;
        _isAuthenticated = false;
        _apiService.clearAuthToken();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('authToken');
        } catch (_) {}
        notifyListeners();
      }
      print('fetchProfile error: $e');
    }
    return null;
  }

  /// Reset theme to light mode
  /// 
  /// This is called from auth/logout to ensure theme resets when user logs out
  /// and logs back in as a different role
  void resetThemeOnLogout() {
    // No direct access to ThemeProvider here, so we document this is meant to be called
    // from dashboard_layout after logout is triggered
    // The actual reset happens in dashboard_layout's auth state listener
  }

  /// Verify current user role has access to a page
  bool hasAccessToPage(String page) {
    if (_userRole == null) return false;
    return _userRole!.canAccess(page);
  }

  /// Get list of accessible pages for current user
  List<String> getAccessiblePages() {
    switch (_userRole) {
      case UserRole.superAdmin:
        return ['home', 'activity', 'therapist', 'children', 'report'];
      case UserRole.therapist:
        return ['children', 'activity', 'profile'];
      case UserRole.children:
        return ['therapist', 'activity', 'profile'];
      default:
        return [];
    }
  }
}
