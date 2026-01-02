import 'package:flutter/material.dart';

class LoginRightSidebar extends StatelessWidget {
  final String imagePath;
  final String logoPath;

  const LoginRightSidebar({
    super.key,
    required this.imagePath,
    required this.logoPath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Image.asset(
            imagePath,
            width: 520,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
