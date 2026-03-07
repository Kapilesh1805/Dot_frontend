import 'package:flutter/material.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import 'package:dot_app/core/utils/responsive.dart';
import 'package:dot_app/core/models/user_role.dart';
import 'package:dot_app/shared/widgets/login_password_field.dart';
import 'package:dot_app/shared/widgets/login_button.dart';
import 'package:dot_app/shared/widgets/login_email_field.dart';
import 'package:dot_app/shared/widgets/login_right_sidebar.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import 'package:dot_app/features/dashboard/data/providers/therapist_child_provider.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _isLoading = false;
  String _selectedRole = UserRole.therapist.backendValue; // Default role (therapist)

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    if (username.isEmpty || email.isEmpty || pass.isEmpty || confirm.isEmpty) {
      _showError('Please fill all fields');
      return;
    }
    if (pass.length < 6) {
      _showError('Password must be at least 6 characters');
      return;
    }
    if (pass != confirm) {
      _showError('Passwords do not match');
      return;
    }

    // Client-side password complexity check
    if (!_isPasswordStrong(pass)) {
      _showError('Password must contain at least one lowercase letter, one uppercase letter, and one number');
      return;
    }

    setState(() => _isLoading = true);
    
    // ========================================
    // 🔧 BACKEND CONNECTIVITY - CREATE ACCOUNT
    // ========================================
    // Endpoint: POST /auth/register
    // Request: {
    //   "username": string,
    //   "email": string,
    //   "password": string,
    //   "role": "super_admin" | "therapist" | "children"
    // }
    // Response: { success: true, message: "Account created successfully" }
    // On Success: Account created, user can login
    // ========================================
    
    try {
      // Call AuthProvider register to create account on backend
      final authProvider = context.read<AuthProvider>();
      final roleEnum = UserRole.fromString(_selectedRole);

      // If Super Admin, ask for confirmation (we no longer collect existing admin credentials in UI)
      String? adminToken;
      if (roleEnum == UserRole.superAdmin) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Create Super Admin'),
            content: const Text('You are about to create a Super Admin account. Proceed? Note: backend may reject this if configuration disallows public super admin creation.'),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Proceed')),
            ],
          ),
        );

        if (proceed != true) {
          setState(() => _isLoading = false);
          return; // user canceled
        }
        // adminToken intentionally left null; backend controls whether this is permitted
      }

      // Proceed with registration (adminToken may be null for non-superadmin registrations)
      final success = await authProvider.register(
        name: username,
        email: email,
        password: pass,
        role: roleEnum,
        adminToken: adminToken,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

    if (success) {
      // Registration successful
      if (!mounted) return;

      // If a therapist or child account was created, refresh provider lists so UI reflects the new record
      try {
        final provider = Provider.of<TherapistChildProvider>(context, listen: false);
        if (roleEnum == UserRole.therapist) {
          await provider.loadTherapistsFromServer();
        } else if (roleEnum == UserRole.children) {
          await provider.loadChildrenFromServer();
        }
      } catch (e) {
        // ignore provider errors
      }

      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Success'),
          content: const Text('Account created successfully. You can now log in.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } else {
      // Show error from provider if available
      final message = authProvider.errorMessage ?? 'Registration failed';
      if (!mounted) return;
      _showError(message);
    }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to create account: ${e.toString()}');
    }
  }

  // Simple password strength check: at least one lowercase, one uppercase, one number
  bool _isPasswordStrong(String p) {
    final hasLower = RegExp(r'[a-z]').hasMatch(p);
    final hasUpper = RegExp(r'[A-Z]').hasMatch(p);
    final hasNumber = RegExp(r'[0-9]').hasMatch(p);
    return hasLower && hasUpper && hasNumber;
  }

  Widget _buildForm(BuildContext context, double width) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Name / Username
          TextField(
            controller: _usernameController,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textPrimaryColor),
            decoration: InputDecoration(
              labelText: 'Name',
              hintText: 'Enter your name',
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textTertiaryColor),
              prefixIcon: Icon(Icons.person_outline, color: AppTheme.textTertiaryColor),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppTheme.borderColor, width: 1)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppTheme.borderColor, width: 1)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),

          // Email (reuse LoginEmailField)
          LoginEmailField(
            controller: _emailController,
            hintText: 'Enter your email',
            label: 'Email',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),

          // Password
          LoginPasswordField(
            controller: _passwordController,
            label: 'Password',
            hintText: 'Enter your password',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),

          // Confirm Password
          LoginPasswordField(
            controller: _confirmController,
            label: 'Confirm Password',
            hintText: 'Re-enter your password',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),

          // Role Selection
          Text(
            'Select your role',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimaryColor,
                ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppTheme.borderColor, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButton<String>(
              value: _selectedRole,
              isExpanded: true,
              underline: const SizedBox(),
              dropdownColor: Colors.white,
              items: [
                DropdownMenuItem(
                  value: UserRole.therapist.backendValue,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      UserRole.therapist.displayName,
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                ),
                DropdownMenuItem(
                  value: UserRole.superAdmin.backendValue,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      UserRole.superAdmin.displayName,
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                ),
                DropdownMenuItem(
                  value: UserRole.children.backendValue,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      UserRole.children.displayName,
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedRole = value);
                }
              },
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 24),

          LoginButton(
            label: 'CREATE ACCOUNT',
            isLoading: _isLoading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text('Create Account', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.textPrimaryColor)),
      ),
      body: isMobile
          ? SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                  child: _buildForm(context, double.infinity),
                ),
              ),
            )
          : Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 60.0, vertical: 40.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(width: 360, child: _buildForm(context, 360)),
                        ],
                      ),
                    ),
                  ),
                ),
                // Right side logo
                const Expanded(
                  child: LoginRightSidebar(
                    imagePath: 'assets/images/DOT.png',
                    logoPath: 'assets/images/DOT.png',
                  ),
                ),
              ],
            ),
    );
  }
}
