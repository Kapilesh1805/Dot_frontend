import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import 'package:dot_app/core/constants/app_constants.dart';
import 'package:dot_app/core/utils/logger.dart';
import 'package:dot_app/shared/services/api_service.dart';
import 'package:dot_app/features/auth/presentation/pages/login_page.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/therapist_child_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/dashboard_navigation_provider.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_layout.dart';

void main() {
  AppLogger.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(create: (_) => ApiService()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TherapistChildProvider()),
        ChangeNotifierProvider(create: (_) => DashboardNavigationProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            // Show DashboardLayout if authenticated, otherwise show LoginPage
            if (authProvider.isAuthenticated && authProvider.userRole != null) {
              return const DashboardLayout();
            }
            return const LoginPage();
          },
        ),
      ),
    );
  }
}
