import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import 'package:dot_app/core/utils/responsive.dart';
import 'package:dot_app/shared/widgets/login_email_field.dart';
import 'package:dot_app/shared/widgets/login_password_field.dart';
import 'package:dot_app/shared/widgets/login_form_footer.dart';
import 'package:dot_app/shared/widgets/login_button.dart';
import 'package:dot_app/shared/widgets/login_signup_prompt.dart';
import 'package:dot_app/shared/widgets/login_right_sidebar.dart';
import 'package:dot_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:dot_app/features/auth/presentation/pages/create_account_page.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// ========================================
  /// 🔧 BACKEND CONNECTIVITY - LOGIN WITH AUTHPROVIDER
  /// ========================================
  /// This method now integrates with AuthProvider for role-based authentication
  /// Backend Endpoint: POST /auth/login
  /// Expected Request: { email: string, password: string }
  /// Expected Response: { token: string, userId: string, userName: string, role: "super_admin" | "therapist" | "children" }
  /// Role-Based Navigation: AuthProvider maps role to UserRole enum, main.dart shows DashboardLayout if authenticated
  /// ========================================

  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showErrorDialog('Please enter email and password');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Call AuthProvider's login method which handles backend API call
      // Backend: POST /auth/login with email and password
      // Returns: { token, userId, userName, role } where role is mapped to UserRole enum
      await context.read<AuthProvider>().login(
        _emailController.text,
        _passwordController.text,
      );

      // Check if login was successful and role was assigned
      final authProvider = context.read<AuthProvider>();
      if (authProvider.isAuthenticated && authProvider.userRole != null) {
        // Authentication successful, navigation handled by main.dart's Consumer
        // DashboardLayout will automatically show based on role-based navigation
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Welcome ${authProvider.userName}!')),
        );
      } else {
        _showErrorDialog('Login failed. Please try again.');
      }
    } catch (e) {
      _showErrorDialog('Login failed: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// ========================================
  /// END OF BACKEND CONNECTIVITY SECTION
  /// ========================================

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleForgotPassword() {
    // Navigate to reset password page and show a confirmation when completed
    () async {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const ResetPasswordPage()),
      );

      if (result == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password changed successfully. Please login with your new password.')),
        );
      }
    }();
  }

  void _handleCreateAccount() {
    // Navigate to create account page and show a confirmation when completed
    () async {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const CreateAccountPage()),
      );

      if (result == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created successfully. Please login.')),
        );
      }
    }();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
    );
  }

  // Mobile Layout
  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo
              Center(
                child: Image.asset(
                  'assets/images/DOT.png',
                  height: 60,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 48),

              // Welcome text
              Text(
                'Welcome',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.textPrimaryColor,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sign in to continue',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondaryColor,
                    ),
              ),
              const SizedBox(height: 32),

              // Email field
              LoginEmailField(
                controller: _emailController,
                hintText: 'Enter your email',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              // Password field
              LoginPasswordField(
                controller: _passwordController,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              // Form footer (Remember me + Forgot password)
              LoginFormFooter(
                rememberMe: _rememberMe,
                onRememberMeChanged: (value) {
                  setState(() => _rememberMe = value);
                },
                onForgotPassword: _handleForgotPassword,
              ),
              const SizedBox(height: 32),

              // Login button
              LoginButton(
                label: 'LOGIN',
                isLoading: _isLoading,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 24),

              // Sign up prompt
              LoginSignupPrompt(
                onCreateAccount: _handleCreateAccount,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Desktop Layout
  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Left side - Login form
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 60.0, vertical: 40.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Grouped content with fixed width so the whole block is centered
                  SizedBox(
                    width: 360,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Welcome text
                        Text(
                          'Welcome',
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                color: AppTheme.textPrimaryColor,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sign in to continue',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondaryColor,
                              ),
                        ),
                        const SizedBox(height: 40),

                        // Email field
                        SizedBox(
                          width: 328,
                          child: LoginEmailField(
                            controller: _emailController,
                            hintText: 'Enter your email',
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Password field
                        SizedBox(
                          width: 328,
                          child: LoginPasswordField(
                            controller: _passwordController,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Form footer
                        SizedBox(
                          width: 328,
                          child: LoginFormFooter(
                            rememberMe: _rememberMe,
                            onRememberMeChanged: (value) {
                              setState(() => _rememberMe = value);
                            },
                            onForgotPassword: _handleForgotPassword,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Login button
                        SizedBox(
                          width: 328,
                          child: LoginButton(
                            label: 'LOGIN',
                            isLoading: _isLoading,
                            onPressed: _handleLogin,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Sign up prompt
                        SizedBox(
                          width: 328,
                          child: LoginSignupPrompt(
                            onCreateAccount: _handleCreateAccount,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Right side - Image and logo
        Expanded(
          child: LoginRightSidebar(
            imagePath: 'assets/images/DOT.png',
            logoPath: 'assets/images/DOT.png',
          ),
        ),
      ],
    );
  }
}
