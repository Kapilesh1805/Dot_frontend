import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/models/user_role.dart';
import '../../../auth/data/providers/auth_provider.dart';
import '../../data/providers/alert_provider.dart';
import '../../data/providers/therapist_child_provider.dart';
import '../../data/providers/dashboard_navigation_provider.dart';
import '../../data/providers/dashboard_summary_provider.dart';


class DashboardHome extends StatefulWidget {
  const DashboardHome({super.key});

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  bool _isTherapistDataLoading = false;
  String? _therapistDataError;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Consumer3<AuthProvider, TherapistChildProvider, DashboardSummaryProvider>(
      builder: (context, authProvider, provider, dashboardSummaryProvider, _) {
        final alertProvider = context.watch<AlertProvider>();
        // Check user role
        final isTherapist = authProvider.userRole == UserRole.therapist;
        final isSuperAdmin = authProvider.userRole == UserRole.superAdmin;
        final isChild = authProvider.userRole == UserRole.children;

        if (isSuperAdmin) {
          // Admin Dashboard Page
          return _buildAdminDashboard(context, isMobile, dashboardSummaryProvider);
        }

        if (isChild) {
          // Child Dashboard Page
          return _buildChildDashboard(context, isMobile, authProvider, provider);
        }

        if (!isTherapist) {
          // For other roles, show placeholder
          return Center(
            child: Text(
              'Home Page',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          );
        }

        // Therapist Home Page
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Welcome and Search
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date
                    Text(
                      _getFormattedDate(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Hero Image with Text Overlay
                    Container(
                      width: double.infinity,
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        image: const DecorationImage(
                          image: AssetImage('assets/images/therapy_hero.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Dark overlay for better text visibility
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.3),
                                  Colors.black.withValues(alpha: 0.5),
                                ],
                              ),
                            ),
                          ),
                          // Text overlay centered on image
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Medicine adds days to lives,',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isMobile ? 18 : 24,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'occupational therapy adds life to days.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isMobile ? 18 : 24,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Welcome Message with Therapist Name
                    Text(
                      'Welcome ${authProvider.userName ?? "Therapist"}',
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Quick Action Cards (My Clients, Activities, Missed)
                Builder(
                  builder: (context) {
                    final childrenCount = provider.children.length;
                    final activitiesCount = provider.activities.length;
                    final missedCount =
                        alertProvider.isLoading || _isTherapistDataLoading
                            ? 0
                            : alertProvider.overdueCount;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildQuickActionCard(
                          icon: Icons.people,
                          label: 'My Clients\n$childrenCount',
                          isMobile: isMobile,
                          onTap: () => _navigateToPage(context, 2),
                        ),
                        _buildQuickActionCard(
                          icon: Icons.games,
                          label: 'Activities\n$activitiesCount',
                          isMobile: isMobile,
                          onTap: () => _navigateToPage(context, 1),
                        ),
                        _buildQuickActionCard(
                          icon: Icons.notifications_active,
                          label: 'Missed\n$missedCount',
                          isMobile: isMobile,
                          onTap: () => _navigateToPage(context, 4),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                if (_therapistDataError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
                      ),
                      child: Text(
                        _therapistDataError!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  ),
                if (_isTherapistDataLoading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                _buildTherapistRecentActivitiesSection(
                  isMobile: isMobile,
                  activities: provider.activities,
                ),
                const SizedBox(height: 32),

                // Missed List Section
                Builder(
                  builder: (context) {
                    if (_isTherapistDataLoading &&
                        provider.children.isEmpty &&
                        alertProvider.alerts.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (alertProvider.alerts.isEmpty) {
                      return const Center(
                        child: Text(
                          'No missed activities.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Missed List',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                        ),
                        const SizedBox(height: 8),
                        ...alertProvider.alerts.take(8).map((alert) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                alert.activityName.trim().isEmpty
                                    ? 'Unknown'
                                    : alert.activityName.trim(),
                              ),
                              subtitle: Text(
                                '${alert.childName.trim().isEmpty ? 'Unknown' : alert.childName.trim()}'
                                '${alert.dueDate != null ? ' - Due ${_formatShortDate(alert.dueDate!.toLocal())}' : ''}',
                              ),
                            )),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Activities List Section
                Builder(
                  builder: (context) {
                    if (_isTherapistDataLoading && provider.activities.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (provider.activities.isEmpty) {
                      return const Center(
                        child: Text(
                          'No activities available.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Activities List',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                        ),
                        const SizedBox(height: 16),
                        _buildActivitiesListTable(provider.activities, isMobile),
                      ],
                    );
                  },
                ),

                // Therapist Created Activities Section
                Builder(
                  builder: (context) {
                    if (_isTherapistDataLoading && provider.activities.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (provider.activities.isEmpty) {
                      return const Center(
                        child: Text(
                          'No activities created by the therapist.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    }
                    final recent = _buildRecentTherapistActivities(provider.activities);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Therapist Created Activities',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 200,
                          child: ListView.builder(
                            itemCount: recent.length,
                            itemBuilder: (context, index) {
                              final activity = recent[index];
                              final name = (activity['name'] ??
                                      activity['activityName'] ??
                                      'Unnamed Activity')
                                  .toString();
                              final timestamp = _parseDate(
                                activity['updatedAt'] ?? activity['createdAt'],
                              );
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text(name),
                                subtitle: Text(
                                  'Updated on: ${_formatDateTimeLabel(timestamp)}',
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String label,
    required bool isMobile,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: isMobile ? 60 : 80,
            height: isMobile ? 60 : 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1976D2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1976D2).withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: isMobile ? 30 : 40,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTherapistRecentActivitiesSection({
    required bool isMobile,
    required List<Map<String, dynamic>> activities,
  }) {
    final recentActivities = _buildRecentTherapistActivities(activities);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: isMobile ? 18 : 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 14 : 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1FC7E9), Color(0xFF2BD4E3)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: recentActivities.isEmpty
              ? const Text(
                  'No recent activity available.',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: recentActivities.map((activity) {
                    final name = (activity['name'] ?? activity['activityName'] ?? 'Activity').toString();
                    final timestamp = _parseDate(activity['updatedAt'] ?? activity['createdAt']);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 6, right: 10),
                            child: Icon(
                              Icons.circle,
                              size: 8,
                              color: Colors.white,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Activity "$name" updated',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatDateTimeLabel(timestamp),
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _buildRecentTherapistActivities(List<Map<String, dynamic>> activities) {
    final sorted = List<Map<String, dynamic>>.from(activities);
    sorted.sort((a, b) {
      final bDate = _parseDate(b['updatedAt'] ?? b['createdAt']);
      final aDate = _parseDate(a['updatedAt'] ?? a['createdAt']);
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });
    return sorted.take(5).toList();
  }

  String _normalizeStatus(dynamic rawStatus) {
    final status = rawStatus?.toString().trim().toLowerCase() ?? '';
    if (status == 'not completed') return 'not-completed';
    return status;
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  String _formatShortDate(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  String _formatDateTimeLabel(DateTime? value) {
    if (value == null) return 'Unknown time';
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.year}-$month-$day $hour:$minute';
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    final months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return '${now.day.toString().padLeft(2, '0')}-${months[now.month - 1]}-${now.year}';
  }

  void _navigateToPage(BuildContext context, int pageIndex) {
    // Use the DashboardNavigationProvider to update the selected page
    try {
      final navigationProvider = context.read<DashboardNavigationProvider>();
      navigationProvider.selectPage(pageIndex);
    } catch (e) {
      debugPrint('Navigation error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Navigation failed')),
      );
    }
  }

  // ADMIN DASHBOARD BUILDER
  Widget _buildAdminDashboard(
    BuildContext context,
    bool isMobile,
    DashboardSummaryProvider summaryProvider,
  ) {
    // Admin-only summary source: GET /api/admin/dashboard-summary

    if (!summaryProvider.hasLoaded && !summaryProvider.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<DashboardSummaryProvider>().loadSummary();
      });
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            _buildAdminHeader(context, isMobile),
            const SizedBox(height: 32),

            // Feature Cards Section (4 stat cards in a grid)
            _buildFeatureCards(isMobile, summaryProvider),
            const SizedBox(height: 32),

            // Recent Activity Section
            _buildRecentActivitySection(isMobile, summaryProvider),
            const SizedBox(height: 32),

            // Hospital Location Section
            _buildHospitalLocationSection(isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminHeader(BuildContext context, bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Feature',
              style: TextStyle(
                fontSize: isMobile ? 20 : 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sri Ramachandra Hospital',
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () {
            // Navigate to see all or show more features
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1FC7E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'See All',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCards(bool isMobile, DashboardSummaryProvider summaryProvider) {
    final stats = summaryProvider.stats;
    final cardData = [
      {'value': stats.totalTherapists.toString(), 'label': 'Total\nTherapist'},
      {'value': stats.totalChildren.toString(), 'label': 'Children\nEnrolled'},
      {'value': stats.activePrograms.toString(), 'label': 'Active\nHome Program'},
      {'value': stats.pendingPrograms.toString(), 'label': 'Pending\nHome Program'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: isMobile ? 2 : 4,
          crossAxisSpacing: isMobile ? 12 : 16,
          mainAxisSpacing: isMobile ? 12 : 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cardData.map((data) {
            return _buildStatCard(
              value: data['value']!,
              label: data['label']!,
              isMobile: isMobile,
            );
          }).toList(),
        ),
        if (summaryProvider.isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        if (summaryProvider.errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    summaryProvider.errorMessage!,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () => summaryProvider.refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required bool isMobile,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1FC7E9), Color(0xFF2BD4E3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1FC7E9).withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 20 : 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivitySection(bool isMobile, DashboardSummaryProvider summaryProvider) {
    final activities = summaryProvider.recentActivities;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: isMobile ? 18 : 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            GestureDetector(
              onTap: () {
                // Navigate to see all activities
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1FC7E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'See All',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF1FC7E9),
                const Color(0xFF2BD4E3),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: activities.isEmpty
                ? [
                    Text(
                      summaryProvider.isLoading
                          ? 'Loading recent activity...'
                          : 'No recent activity available.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 13 : 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ]
                : activities.map((activity) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 4, right: 12),
                            child: Text(
                              '•',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activity.message,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isMobile ? 13 : 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatRecentActivityTime(activity.timestamp),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
          ),
        ),
      ],
    );
  }

  String _formatRecentActivityTime(DateTime? timestamp) {
    if (timestamp == null) return 'Unknown time';
    final local = timestamp.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$minute';
  }

  Widget _buildHospitalLocationSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Hospital Location',
              style: TextStyle(
                fontSize: isMobile ? 18 : 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            GestureDetector(
              onTap: () {
                // Navigate to full map view
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1FC7E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'See All',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          height: 250,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[400]!),
          ),
          child: Stack(
            children: [
              // Placeholder for map - would be replaced with actual Google Maps widget
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.map,
                      size: 60,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sri Ramachandra Hospital\nLocation Map',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // CHILD DASHBOARD BUILDER
  Widget _buildChildDashboard(
    BuildContext context,
    bool isMobile,
    AuthProvider authProvider,
    TherapistChildProvider provider,
  ) {
    // TODO: Backend API Integration for Child Dashboard
    // GET /api/child/profile
    // Description: Fetch child profile details (name, age, assigned therapist, etc.)
    // Response: {
    //   "childId": 1,
    //   "name": "Alex Johnson",
    //   "age": 5,
    //   "assignedTherapist": "Dr. Sarah Johnson",
    //   "therapistContact": "sarah@example.com"
    // }
    //
    // GET /api/child/assigned-modules
    // Description: Fetch all modules/therapy areas assigned to the child
    // Response: [
    //   {
    //     "moduleId": 1,
    //     "name": "Physical Development",
    //     "icon": "movement",
    //     "image": "url_to_image",
    //     "description": "Improve motor skills and coordination"
    //   },
    //   {
    //     "moduleId": 2,
    //     "name": "Cognitive Development",
    //     "icon": "brain",
    //     "image": "url_to_image",
    //     "description": "Enhance thinking and learning abilities"
    //   },
    //   ...
    // ]
    //
    // GET /api/child/activities-today
    // Description: Fetch activities scheduled for today
    // Response: [
    //   {"activityId": 1, "name": "Walking Practice", "moduleId": 1, "status": "pending"},
    //   ...
    // ]

    // Sample modules data with images
    final modules = [
      {
        'name': 'Physical\nDevelopment',
        'emoji': '🧒',
        'color': const Color(0xFF4CAF50)
      },
      {
        'name': 'Cognitive\nDevelopment',
        'emoji': '🧠',
        'color': const Color(0xFF2196F3)
      },
      {
        'name': 'Social\nDevelopment',
        'emoji': '👥',
        'color': const Color(0xFFFF9800)
      },
      {
        'name': 'Emotional\nDevelopment',
        'emoji': '❤️',
        'color': const Color(0xFFE91E63)
      },
      {
        'name': 'Language\nDevelopment',
        'emoji': '💬',
        'color': const Color(0xFF9C27B0)
      },
    ];

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Image with Text Overlay
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: const DecorationImage(
                  image: AssetImage('assets/images/therapy_hero.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  // Dark overlay for better text visibility
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.3),
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                  ),
                  // Text overlay
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'medicine adds days to lives,\noccupational therapy adds life to days.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Welcome Message with Child Name
            Text(
              'welcome ${authProvider.userName ?? "child"}',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),

            // Core Modules Section
            const Text(
              'core modules',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),

            // Modules Grid - 2 rows, wrap layout
            Wrap(
              spacing: isMobile ? 12 : 16,
              runSpacing: isMobile ? 12 : 16,
              children: List.generate(modules.length, (index) {
                final module = modules[index];
                return _buildChildModuleCard(
                  context: context,
                  name: module['name'] as String,
                  emoji: module['emoji'] as String,
                  color: module['color'] as Color,
                  isMobile: isMobile,
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildModuleCard({
    required BuildContext context,
    required String name,
    required String emoji,
    required Color color,
    required bool isMobile,
  }) {
    return GestureDetector(
      onTap: () {
        // Child MVP: all core modules route to Activities tab.
        context.read<DashboardNavigationProvider>().selectPage(1);
      },
      child: Container(
        width: isMobile ? 100 : 120,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              emoji,
              style: TextStyle(
                fontSize: isMobile ? 32 : 40,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isMobile ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Define _buildActivitiesListTable
  Widget _buildActivitiesListTable(List<Map<String, dynamic>> activities, bool isMobile) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Activity Name')),
          DataColumn(label: Text('Status')),
        ],
        rows: activities.map((activity) {
          final name = (activity['name'] ?? activity['activityName'] ?? 'Unknown').toString();
          final status = _normalizeStatus(activity['completionStatus'] ?? activity['status']);
          final displayStatus = status.isEmpty ? 'pending' : status;

          return DataRow(cells: [
            DataCell(Text(name)),
            DataCell(Text(displayStatus)),
          ]);
        }).toList(),
      ),
    );
  }

  // Example backend API integration
  Future<void> _fetchData() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.userRole != UserRole.therapist) {
      return;
    }

    try {
      if (mounted) {
        setState(() {
          _isTherapistDataLoading = true;
          _therapistDataError = null;
        });
      }

      final provider = context.read<TherapistChildProvider>();
      final alertProvider = context.read<AlertProvider>();
      final role = authProvider.userRole?.backendValue ?? 'therapist';
      final userId = authProvider.userId ?? '';
      alertProvider.setRole('therapist');

      await Future.wait([
        provider.loadChildrenByRole(role: role, userId: userId),
        provider.loadActivitiesFromServer(role: role),
        alertProvider.fetchOverdueAlerts(),
      ]);
    } catch (e) {
      debugPrint('Error fetching data: $e');
      if (mounted) {
        setState(() {
          _therapistDataError = 'Unable to load therapist dashboard data.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isTherapistDataLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
  }
}
