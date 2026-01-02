import 'package:flutter/material.dart';
import 'package:dot_app/core/themes/app_theme.dart';

class LoginSignupPrompt extends StatelessWidget {
  final VoidCallback? onCreateAccount;

  const LoginSignupPrompt({
    Key? key,
    this.onCreateAccount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have account? ",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondaryColor,
              ),
        ),
        GestureDetector(
          onTap: onCreateAccount,
          child: Text(
            'Create a new account',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
          ),
        ),
      ],
    );
  }
}
