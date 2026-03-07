class AppConstants {
  // App Info
  static const String appName = 'DOT Frontend';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  static const String baseUrl = 'https://dot-complete-backend.onrender.com';
  static const int connectionTimeout = 30; // seconds
  static const int receiveTimeout = 30; // seconds
  
  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String themeKey = 'theme_mode';
  
  // Pagination
  static const int pageSize = 20;
  
  // Animation Durations
  static const Duration shortAnimDuration = Duration(milliseconds: 300);
  static const Duration mediumAnimDuration = Duration(milliseconds: 500);
  static const Duration longAnimDuration = Duration(milliseconds: 1000);
}
