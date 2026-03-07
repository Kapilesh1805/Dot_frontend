enum UserRole {
  superAdmin('Super Admin', 'super_admin'),
  therapist('Therapist', 'therapist'),
  children('Children', 'children');

  final String displayName;
  final String backendValue;

  const UserRole(this.displayName, this.backendValue);

  /// Convert string from backend to UserRole enum
  /// 
  /// Accepts: "super_admin", "superadmin", "therapist", "children", "child"
  static UserRole fromString(String? roleString) {
    if (roleString == null) return UserRole.children;

    // Normalize common variants (strip underscores/spaces and to lower)
    final normalized = roleString.toLowerCase().replaceAll('_', '').replaceAll(' ', '');

    switch (normalized) {
      case 'superadmin':
      case 'superuser':
      case 'admin':
        return UserRole.superAdmin;
      case 'therapist':
        return UserRole.therapist;
      case 'children':
      case 'child':
        return UserRole.children;
      default:
        return UserRole.children; // default to lowest access
    }
  }

  /// Check if current role can access a specific page
  bool canAccess(String page) {
    switch (this) {
      case UserRole.superAdmin:
        // Super admin can access everything
        return true;
      case UserRole.therapist:
        // Therapist can access: children, activity, profile
        return ['children', 'activity', 'profile'].contains(page);
      case UserRole.children:
        // Children can access: therapist, activity, profile
        return ['therapist', 'activity', 'profile'].contains(page);
    }
  }
}
