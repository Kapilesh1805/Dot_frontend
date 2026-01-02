import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/models/user_role.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';

class DashboardMyAccount extends StatefulWidget {
  const DashboardMyAccount({Key? key}) : super(key: key);

  @override
  State<DashboardMyAccount> createState() => _DashboardMyAccountState();
}

class _DashboardMyAccountState extends State<DashboardMyAccount> {
  // Dummy data for demonstration
  final Map<String, String> _userProfile = {
    'name': 'John Therapist',
    'email': 'therapist@example.com',
    'phone': '+1 (555) 234-5678',
    'qualification': 'M.Sc Psychology',
    'experience': '5 years',
    'joinDate': '2023-03-20',
  };

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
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
    //     "name": "John Therapist",
    //     "email": "therapist@example.com",
    //     "phone": "+1 (555) 234-5678",
    //     "qualification": "M.Sc Psychology",
    //     "experience": "5 years",
    //     "joinDate": "2023-03-20",
    //     "role": "therapist"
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

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  authProvider.userRole == UserRole.superAdmin ? 'Settings' : 'My Profile',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                ),
              ),
              const SizedBox(height: 20),

              // Main Profile Container with Glassy Light Blue Effect
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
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
                  children: [
                    // Profile Header with Avatar
                    Row(
                      children: [
                        // Avatar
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
                              _userProfile['name']!.isNotEmpty
                                  ? _userProfile['name']![0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // User Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userProfile['name']!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'User ID: ${_userProfile['email']?.split('@')[0] ?? 'U001'}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 13,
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
                    const SizedBox(height: 20),

                    // Personal Information Section
                    _buildSettingItem('Personal Information'),
                    const SizedBox(height: 16),
                    _buildSettingOption(
                      icon: Icons.person_outline,
                      title: 'Name',
                      subtitle: _userProfile['name'],
                    ),
                    const SizedBox(height: 12),
                    _buildSettingOption(
                      icon: Icons.email_outlined,
                      title: 'Email',
                      subtitle: _userProfile['email'],
                    ),
                    const SizedBox(height: 12),
                    _buildSettingOption(
                      icon: Icons.phone_outlined,
                      title: 'Phone',
                      subtitle: _userProfile['phone'],
                    ),
                    const SizedBox(height: 12),
                    _buildSettingOption(
                      icon: Icons.school_outlined,
                      title: 'Qualification',
                      subtitle: _userProfile['qualification'],
                    ),
                    const SizedBox(height: 20),

                    // Divider
                    Container(
                      height: 1,
                      color: Colors.white.withOpacity(0.2),
                    ),
                    const SizedBox(height: 20),

                    // Information Section
                    _buildSettingItem('Information'),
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

  Widget _buildSettingItem(String title) {
    return Row(
      children: [
        Icon(Icons.info_outline, color: Colors.white, size: 20),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: 0.3,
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
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
