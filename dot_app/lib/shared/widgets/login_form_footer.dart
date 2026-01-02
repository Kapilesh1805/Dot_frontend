import 'package:flutter/material.dart';
import 'package:dot_app/core/themes/app_theme.dart';

class LoginFormFooter extends StatelessWidget {
  final bool rememberMe;
  final Function(bool)? onRememberMeChanged;
  final VoidCallback? onForgotPassword;
  final VoidCallback? onCreateAccount;

  const LoginFormFooter({
    Key? key,
    this.rememberMe = false,
    this.onRememberMeChanged,
    this.onForgotPassword,
    this.onCreateAccount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Theme(
              data: Theme.of(context).copyWith(
                unselectedWidgetColor: Colors.black,
              ),
              child: Checkbox(
                value: rememberMe,
                onChanged: (value) {
                  onRememberMeChanged?.call(value ?? false);
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                side: const BorderSide(
                  color: Colors.black,
                  width: 1.2,
                ),
                activeColor: AppTheme.primaryColor,
                checkColor: Colors.white,
              ),
            ),
            Text(
              'Remember me',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textPrimaryColor,
                  ),
            ),
          ],
        ),
        GestureDetector(
          onTap: onForgotPassword,
          child: Text(
            'Forgot Password',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.primaryColor,
                  decoration: TextDecoration.underline,
                ),
          ),
        ),
      ],
    );
  }
}
