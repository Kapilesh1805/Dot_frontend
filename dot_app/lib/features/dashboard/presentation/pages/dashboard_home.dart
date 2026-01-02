import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/models/user_role.dart';
import '../../../auth/data/providers/auth_provider.dart';
import '../../data/providers/therapist_child_provider.dart';
import '../../data/providers/dashboard_navigation_provider.dart';


class DashboardHome extends StatefulWidget {
  const DashboardHome({super.key});

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Consumer2<AuthProvider, TherapistChildProvider>(
      builder: (context, authProvider, provider, _) {
        // Check user role
        final isTherapist = authProvider.userRole == UserRole.therapist;
        final isSuperAdmin = authProvider.userRole == UserRole.superAdmin;
        final isChild = authProvider.userRole == UserRole.children;

        if (isSuperAdmin) {
          // Admin Dashboard Page
          return _buildAdminDashboard(context, isMobile, provider);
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
        final children = provider.children;
        final activities = provider.activities;
        
        // TODO: Backend API Integration
        // GET /api/therapist/profile
        // Description: Fetch therapist profile details (name, email, qualification, etc.)
        // Response: {therapistId: 1, name: "Dr. Sarah Johnson", email: "sarah@example.com", qualification: "OT", contact: "123456"}
        // Note: Therapist name should be stored in AuthProvider's userName field on login
        
        // TODO: Backend API Integration
        // GET /api/therapist/missed-activities
        // Description: Fetch all activities that children assigned to this therapist haven't completed
        // Response: List of missed activities with child names and activity details
        // Example: [{childId: 1, childName: "John", activityId: 5, activityName: "Speech Therapy", dueDate: "2025-12-15"}, ...]
        
        // TODO: Backend API Integration
        // GET /api/therapist/children/incomplete-activities
        // Description: Get all children assigned to this therapist and their incomplete activities count
        // Response: List of children with their incomplete activity status
        // Example: [{childId: 1, name: "John", age: 5, incompleteActivities: 3}, ...]
        
        // TODO: Backend API Integration  
        // POST /api/therapist/activity/mark-complete
        // Description: Mark an activity as completed for a child
        // Params: {activityId, childId, completionDate}
        // Response: {success: true/false, message: "Activity marked complete"}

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

                // Quick Action Cards (My Clients, Activities, Alerts)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickActionCard(
                      icon: Icons.people,
                      label: 'My Clients',
                      isMobile: isMobile,
                      onTap: () {
                        // Navigate to Child page
                        // For therapist: Dashboard (0), Activity (1), Child (2), Report (3), My Account (4)
                        // Child is at index 2
                        _navigateToPage(context, 2);
                      },
                    ),
                    _buildQuickActionCard(
                      icon: Icons.games,
                      label: 'Activities',
                      isMobile: isMobile,
                      onTap: () {
                        // Navigate to Activity page (index 1 for therapist)
                        _navigateToPage(context, 1);
                      },
                    ),
                    _buildQuickActionCard(
                      icon: Icons.notifications_active,
                      label: 'Alerts',
                      isMobile: isMobile,
                      onTap: () {
                        // Alerts: Show snackbar or navigate if available
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Alerts page coming soon')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Missed List Section
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Missed List',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // Missed Activities by Children
                    _buildMissedListTable(children, activities, isMobile),
                  ],
                ),
                const SizedBox(height: 32),

                // Activities List Section
                Column(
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

                    // List of activities
                    if (activities.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'No activities added yet',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      )
                    else
                      Column(
                        children: activities.asMap().entries.map((entry) {
                          final activity = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              '• ${activity['gameName'] ?? 'Activity'}',
                              style: const TextStyle(fontSize: 14, color: Colors.black87),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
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

  Widget _buildMissedListTable(
    List<Map<String, dynamic>> children,
    List<Map<String, dynamic>> activities,
    bool isMobile,
  ) {
    // Calculate who missed which activities
    final missedData = _calculateMissedActivities(children, activities);

    if (missedData.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            'No missed activities',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: isMobile ? Axis.horizontal : Axis.vertical,
      child: Table(
        border: TableBorder.all(color: Colors.grey[300]!),
        columnWidths: {
          0: FixedColumnWidth(isMobile ? 150 : 200),
          1: FixedColumnWidth(isMobile ? 150 : 200),
        },
        children: [
          // Header Row
          TableRow(
            decoration: BoxDecoration(color: Colors.grey[100]),
            children: [
              _buildTableCell('Child Name', isHeader: true),
              _buildTableCell('Missed Activity', isHeader: true),
            ],
          ),
          // Data Rows
          ...missedData.asMap().entries.map((entry) {
            final data = entry.value;
            return TableRow(
              children: [
                _buildTableCell(data['childName']!),
                _buildTableCell(data['missedActivity']!),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
          color: isHeader ? Colors.black : Colors.black87,
        ),
      ),
    );
  }

  List<Map<String, String>> _calculateMissedActivities(
    List<Map<String, dynamic>> children,
    List<Map<String, dynamic>> activities,
  ) {
    // TODO: BACKEND INTEGRATION - Replace with real API call
    // This is a demo implementation showing the data structure
    // 
    // Production Implementation:
    // 1. Call: GET /api/therapist/{therapistId}/children/{childId}/missed-activities
    // 2. Returns: List of activities not completed by each child assigned to therapist
    // 3. Process: Filter activities where completionStatus = 'incomplete' or 'pending'
    // 
    // Example Backend Response:
    // {
    //   "missedActivities": [
    //     {"childId": 1, "childName": "John", "activityId": 5, "activityName": "Speech Therapy", "dueDate": "2025-12-15", "status": "incomplete"},
    //     {"childId": 2, "childName": "Sarah", "activityId": 8, "activityName": "Fine Motor Skills", "dueDate": "2025-12-14", "status": "pending"},
    //     ...
    //   ]
    // }
    //
    // Current Demo Logic:
    // Shows first few children with first few activities as "missed" for testing UI
    
    final missed = <Map<String, String>>[];

    for (int i = 0; i < children.length && i < 5; i++) {
      for (int j = 0; j < activities.length && j < 2; j++) {
        // Demo logic: every other combination is "missed"
        if ((i + j) % 3 == 0) {
          missed.add({
            'childName': children[i]['name'] ?? 'Child $i',
            'missedActivity': activities[j]['gameName'] ?? 'Activity $j',
          });
        }
      }
    }

    return missed.take(5).toList(); // Show max 5 missed items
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
    TherapistChildProvider provider,
  ) {
    // TODO: Backend API Integration for Admin Dashboard
    // GET /api/admin/dashboard/stats
    // Description: Fetch dashboard statistics (total therapists, children enrolled, active programs, pending programs)
    // Response: {
    //   "totalTherapists": 20,
    //   "childrenEnrolled": 40,
    //   "activeProgramsCount": 35,
    //   "pendingProgramsCount": 20
    // }
    //
    // GET /api/admin/dashboard/recent-activity
    // Description: Fetch recent activities across the platform
    // Response: [
    //   {"timestamp": "2025-12-14T10:30:00", "message": "Therapist Jane updated a therapy program", "type": "therapist_update"},
    //   {"timestamp": "2025-12-14T09:15:00", "message": "Child Alex completed 3 new activities", "type": "child_activity"},
    //   ...
    // ]
    //
    // GET /api/admin/dashboard/hospital-location
    // Description: Fetch hospital details and location for map display
    // Response: {
    //   "hospitalName": "Sri Ramachandra Hospital",
    //   "location": {"lat": 13.0087, "lng": 80.2462},
    //   "address": "Chennai, Tamil Nadu, India"
    // }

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
            _buildFeatureCards(isMobile),
            const SizedBox(height: 32),

            // Recent Activity Section
            _buildRecentActivitySection(isMobile),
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

  Widget _buildFeatureCards(bool isMobile) {
    final cardData = [
      {'value': '20', 'label': 'Total\nTherapist'},
      {'value': '40', 'label': 'Children\nEnrolled'},
      {'value': '35', 'label': 'Active\nHome Program'},
      {'value': '20', 'label': 'Pending\nHome Program'},
    ];

    return GridView.count(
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

  Widget _buildRecentActivitySection(bool isMobile) {
    final activities = [
      'Therapist Jane updated a therapy program',
      'Child Alex completed 3 new activities',
      'New alert: Safety guidelines updated',
      'Child danny completed 3 new activities',
    ];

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
            children: activities.map((activity) {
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
                      child: Text(
                        activity,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 13 : 14,
                          fontWeight: FontWeight.w500,
                        ),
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
        // Navigate to module details based on module name
        String moduleName = name.replaceAll('\n', ' ');
        
        if (moduleName.contains('Cognitive')) {
          // Use the DashboardNavigationProvider to navigate to Discover page (index 4)
          try {
            final navigationProvider = context.read<DashboardNavigationProvider>();
            navigationProvider.selectPage(4);
          } catch (e) {
            debugPrint('Navigation error: $e');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Navigation failed')),
            );
          }
        } else {
          // For other modules, show a message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$moduleName page coming soon')),
          );
        }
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
}
