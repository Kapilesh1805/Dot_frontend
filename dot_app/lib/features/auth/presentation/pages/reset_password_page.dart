import 'package:flutter/material.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import 'package:dot_app/shared/widgets/login_password_field.dart';
import 'package:dot_app/shared/widgets/login_button.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({Key? key}) : super(key: key);

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final newPass = _newPasswordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    if (newPass.isEmpty || confirm.isEmpty) {
      _showError('Please fill both fields');
      return;
    }
    if (newPass.length < 6) {
      _showError('Password must be at least 6 characters');
      return;
    }
    if (newPass != confirm) {
      _showError('Passwords do not match');
      return;
    }

    setState(() => _isLoading = true);

    // TEMP: simulate API call, replace with real backend integration
    await Future.delayed(const Duration(seconds: 1));

    setState(() => _isLoading = false);

    // Pop and return true to indicate success to the caller
    Navigator.of(context).pop(true);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text('Reset Password', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.textPrimaryColor)),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  'Create a new password',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppTheme.textPrimaryColor),
                ),
                const SizedBox(height: 16),

                // New password
                LoginPasswordField(
                  controller: _newPasswordController,
                  label: 'New Password',
                  hintText: 'Enter new password',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                // Confirm password
                LoginPasswordField(
                  controller: _confirmPasswordController,
                  label: 'Confirm Password',
                  hintText: 'Re-enter new password',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 28),

                LoginButton(
                  label: 'SET PASSWORD',
                  isLoading: _isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
