import 'package:flutter/material.dart';
import 'package:dot_app/core/models/user_role.dart';
import 'package:dot_app/shared/services/api_service.dart';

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

  /// Load stored authentication from local storage (if implemented)
  Future<void> _loadStoredAuth() async {
    // TODO: Implement with shared_preferences or similar
    // This would restore the user session if token is still valid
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
      // 🔴 BACKEND API CALL (Commented - No DB Yet)
      // ========================================
      // Uncomment when backend is ready:
      // final response = await _apiService.post('/auth/login', data: {
      //   'email': email,
      //   'password': password,
      // });
      // 
      // if (response is Map<String, dynamic>) {
      //   final success = response['success'] ?? false;
      //   if (success) {
      //     final data = response['data'] as Map<String, dynamic>;
      //     final roleString = data['role'] as String?;
      //     _userRole = UserRole.fromString(roleString);
      //     _authToken = data['token'] as String?;
      //     _userId = data['userId'] as String?;
      //     _userName = data['userName'] as String?;
      //     _userEmail = data['userEmail'] as String?;
      //     _isAuthenticated = true;
      //     if (_authToken != null) {
      //       _apiService.setAuthToken(_authToken!);
      //     }
      //     _isLoading = false;
      //     notifyListeners();
      //     return true;
      //   }
      // }
      // ========================================

      // ========================================
      // ✅ MOCK LOGIN (Demo Mode - No Backend)
      // ========================================
      // This is a demo implementation that assigns roles based on email domain
      // Once backend is ready, replace entire block with API call above
      if (email.isEmpty || password.isEmpty) {
        _errorMessage = 'Email and password are required';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Demo: Assign role based on email pattern
      UserRole? assignedRole;
      if (email.contains('admin')) {
        assignedRole = UserRole.superAdmin;
      } else if (email.contains('therapist')) {
        assignedRole = UserRole.therapist;
      } else if (email.contains('child')) {
        assignedRole = UserRole.children;
      } else {
        // Default role if no pattern match
        assignedRole = UserRole.therapist;
      }

      // Set user data from email (demo purposes)
      _userRole = assignedRole;
      _authToken = 'demo_token_${DateTime.now().millisecondsSinceEpoch}';
      _userId = 'user_${email.replaceAll('@', '_').replaceAll('.', '_')}';
      _userName = email.split('@')[0].replaceAll('.', ' ').toUpperCase();
      _userEmail = email;
      _isAuthenticated = true;

      // Set auth token in API service
      _apiService.setAuthToken(_authToken!);

      print('✅ LOGIN SUCCESS - Demo Mode');
      print('   Role: ${_userRole?.displayName}');
      print('   User: $_userName');
      print('   Email: $_userEmail');

      _isLoading = false;
      notifyListeners();
      return true;
      // ========================================
    } catch (e) {
      _errorMessage = 'Login error: $e';
      print('❌ LOGIN ERROR: $e');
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
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/register', data: {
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
      _errorMessage = 'Registration error: $e';
      print('Registration error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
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
      await _apiService.post('/auth/logout', data: {});
    } catch (e) {
      print('Logout error: $e');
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

      notifyListeners();
    }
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
