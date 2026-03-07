import 'package:flutter/material.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import 'package:dot_app/core/models/user_role.dart';

class DashboardSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final UserRole? userRole;
  final VoidCallback? onSignOut;

  const DashboardSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.userRole,
    this.onSignOut,
  });

  List<({IconData icon, String label, int index})> _getMenuItems() {
    // Filter based on role - indices must match the pages array in _getPagesByRole()
    switch (userRole) {
      case UserRole.superAdmin:
        // Pages: Dashboard (0), Activity (1), Therapist (2), Child (3), Report (4), Alerts (5), Settings (6)
        return [
          (icon: Icons.dashboard_outlined, label: 'Dashboard', index: 0),
          (icon: Icons.history, label: 'Activity', index: 1),
          (icon: Icons.person_outline, label: 'Therapist', index: 2),
          (icon: Icons.child_care_outlined, label: 'Child', index: 3),
          (icon: Icons.insert_chart_outlined, label: 'Report', index: 4),
          (icon: Icons.notifications_none, label: 'Alerts', index: 5),
          (icon: Icons.settings_outlined, label: 'Settings', index: 6),
        ];
      case UserRole.therapist:
        // Pages: Dashboard (0), Activity (1), Child (2), Report (3), Alerts (4), Submissions (5), My Account (6)
        return [
          (icon: Icons.dashboard_outlined, label: 'Dashboard', index: 0),
          (icon: Icons.history, label: 'Activity', index: 1),
          (icon: Icons.child_care_outlined, label: 'Child', index: 2),
          (icon: Icons.insert_chart_outlined, label: 'Report', index: 3),
          (icon: Icons.notifications_none, label: 'Alerts', index: 4),
          (icon: Icons.video_library, label: 'Submissions', index: 5),
          (icon: Icons.person, label: 'My Account', index: 6),
        ];
      case UserRole.children:
        // Pages: Home (0), Activities (1), Report (2), Alerts (3), Discover (4), Profile (5)
        return [
          (icon: Icons.home_outlined, label: 'Home', index: 0),
          (icon: Icons.assignment, label: 'Activities', index: 1),
          (icon: Icons.insert_chart_outlined, label: 'Report', index: 2),
          (icon: Icons.notifications_none, label: 'Alerts', index: 3),
          (icon: Icons.explore, label: 'Discover', index: 4),
          (icon: Icons.person, label: 'Profile', index: 5),
        ];
      default:
        // Default to superAdmin items if role not set
        return [
          (icon: Icons.dashboard_outlined, label: 'Dashboard', index: 0),
          (icon: Icons.history, label: 'Activity', index: 1),
          (icon: Icons.person_outline, label: 'Therapist', index: 2),
          (icon: Icons.child_care_outlined, label: 'Child', index: 3),
          (icon: Icons.insert_chart_outlined, label: 'Report', index: 4),
          (icon: Icons.notifications_none, label: 'Alerts', index: 5),
          (icon: Icons.settings_outlined, label: 'Settings', index: 6),
        ];
    }
  }

  Widget _buildItem(BuildContext context, int index, IconData icon, String label, {VoidCallback? onTap}) {
    final bool selected = index == selectedIndex;
    return InkWell(
      onTap: onTap ?? () => onItemSelected(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: selected ? AppTheme.primaryColor : AppTheme.textSecondaryColor),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: selected ? AppTheme.primaryColor : AppTheme.textPrimaryColor)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = _getMenuItems();
    
    return Container(
      width: 220,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo area
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Image.asset(
              'assets/images/DOT.png',
              height: 100,
              width: 220,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 24),

          // Menu
          Expanded(
            child: ListView(
              children: [
                ...menuItems.map((item) => [
                  _buildItem(context, item.index, item.icon, item.label),
                  const SizedBox(height: 6),
                ]).expand((e) => e),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                _buildItem(context, -1, Icons.logout, 'Sign Out', onTap: onSignOut),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
