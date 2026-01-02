import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';

class DashboardSettings extends StatefulWidget {
  const DashboardSettings({Key? key}) : super(key: key);

  @override
  State<DashboardSettings> createState() => _DashboardSettingsState();
}

class _DashboardSettingsState extends State<DashboardSettings> {
  // Dummy user data
  Map<String, dynamic> _userProfile = {
    'name': 'Dr. Admin User',
    'id': 'ADMIN001',
    'email': 'admin@example.com',
    'phone': '+1 (555) 123-4567',
  };

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: Text(
                  'Settings',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppTheme.textPrimaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),

              // Profile Section with Glassy Light Blue Effect
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  // Light blue glassy gradient matching ADD THERAPIST button
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1FC7E9).withOpacity(0.95),
                      const Color(0xFF0A6BD8).withOpacity(0.95),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1FC7E9).withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Header with Avatar and Name
                    Row(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _userProfile['name'][0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userProfile['name'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _userProfile['id'],
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Divider
                    Container(
                      height: 1,
                      color: Colors.white.withOpacity(0.2),
                    ),
                    const SizedBox(height: 24),

                    // Settings Options - Removed Mode button
                    _buildSettingItem(
                      icon: Icons.person_outline,
                      title: 'General Settings',
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    _buildSettingOption(
                      icon: Icons.lock_outline,
                      title: 'Change Password',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Change password feature coming soon'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildSettingOption(
                      icon: Icons.language,
                      title: 'Language',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Language selection coming soon'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // Divider
                    Container(
                      height: 1,
                      color: Colors.white.withOpacity(0.2),
                    ),
                    const SizedBox(height: 24),

                    // Information Section
                    _buildSettingItem(
                      icon: Icons.info_outline,
                      title: 'Information',
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    _buildSettingOption(
                      icon: Icons.info,
                      title: 'About App',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('About App - v1.0.0'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildSettingOption(
                      icon: Icons.description_outlined,
                      title: 'Terms & Conditions',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Terms & Conditions'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildSettingOption(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Privacy Policy'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildSettingOption(
                      icon: Icons.share_outlined,
                      title: 'Share This App',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Share App'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFFB0C4DE),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingOption({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFB0C4DE),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ?? const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }

  // ========================================
  // 🔧 BACKEND CONNECTIVITY - GET USER PROFILE
  // ========================================
  // Backend Endpoint: GET /api/user/profile or GET /api/user/{userId}
  //
  // Expected Response:
  // {
  //   "success": true,
  //   "data": {
  //     "userId": "user_123",
  //     "name": "Dr. John Smith",
  //     "email": "john.smith@example.com",
  //     "phone": "+1 (555) 987-6543",
  //     "role": "super_admin"
  //   }
  // }
  //
  // Implementation:
  // Future<void> _loadUserData() async {
  //   try {
  //     final authProvider = context.read<AuthProvider>();
  //     final response = await apiService.get(
  //       '/user/profile',
  //       headers: {
  //         'Authorization': 'Bearer ${authProvider.authToken}',
  //       },
  //     );
  //
  //     if (response['success']) {
  //       setState(() {
  //         _userProfile = response['data'];
  //       });
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Error loading profile: $e')),
  //     );
  //   }
  // }
  // ========================================
}
