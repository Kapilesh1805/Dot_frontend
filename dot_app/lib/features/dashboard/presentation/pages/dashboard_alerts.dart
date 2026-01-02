import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/data/providers/auth_provider.dart';

class DashboardAlerts extends StatefulWidget {
  const DashboardAlerts({Key? key}) : super(key: key);

  @override
  State<DashboardAlerts> createState() => _DashboardAlertsState();
}

class _DashboardAlertsState extends State<DashboardAlerts> {
  List<AlertItem> alerts = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    // TODO: Backend API Integration
    // GET /api/alerts?role={userRole}&userId={userId}
    // Description: Fetch all alerts for the current user based on their role
    // Supported for all user roles: superAdmin, therapist, children
    // Response: List of alert items with type, title, description, timestamp
    // Example Response:
    // {
    //   "alerts": [
    //     {
    //       "id": 1,
    //       "type": "SCHEDULE",
    //       "icon": "schedule",
    //       "title": "WEEKLY THERAPY SCHEDULE",
    //       "description": "Monday, 11:00 AM - Clay Landing\nWednesday, 1:00 PM - Obstacle Crossing\nFriday, 8:30 AM - Vegetable Prints",
    //       "timestamp": "2025-12-14T07:00:00Z",
    //       "priority": "high"
    //     },
    //     {
    //       "id": 2,
    //       "type": "ALERT",
    //       "icon": "notifications",
    //       "title": "MORNING DAILY ALERT",
    //       "description": "Good Morning!\nToday's therapy activity is Coin Drop at 11:00 AM. Place the coins and container in a quiet spot for focused play.",
    //       "timestamp": "2025-12-14T06:30:00Z",
    //       "priority": "medium"
    //     },
    //     {
    //       "id": 3,
    //       "type": "REMINDER",
    //       "icon": "pending_actions",
    //       "title": "MISSED SESSION FOLLOW-UP",
    //       "description": "Good Morning!\nYou missed a Session.\nIt looks like you missed Sand Play at 3:00 PM today. Would you like to reschedule?",
    //       "timestamp": "2025-12-14T07:15:00Z",
    //       "priority": "high"
    //     }
    //   ]
    // }

    setState(() => _isLoading = true);
    try {
      // TODO: Implement actual API call
      // final response = await apiService.get('/api/alerts?role=${authProvider.userRole}&userId=${userId}');
      // if (response.statusCode == 200) {
      //   final data = jsonDecode(response.body);
      //   setState(() {
      //     alerts = (data['alerts'] as List)
      //       .map((alert) => AlertItem.fromJson(alert))
      //       .toList();
      //   });
      // }

      // Demo data - Replace with actual API call
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        alerts = [
          AlertItem(
            id: '1',
            type: AlertType.schedule,
            title: 'WEEKLY THERAPY SCHEDULE',
            description:
                'Monday, 11:00 AM - Clay Landing\nWednesday, 1:00 PM - Obstacle Crossing\nFriday, 8:30 AM - Vegetable Prints',
            timestamp: DateTime.now(),
            priority: AlertPriority.high,
          ),
          AlertItem(
            id: '2',
            type: AlertType.alert,
            title: 'MORNING DAILY ALERT',
            description:
                'Good Morning!\nToday\'s therapy activity is Coin Drop at 11:00 AM. Place the coins and container in a quiet spot for focused play.',
            timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
            priority: AlertPriority.medium,
          ),
          AlertItem(
            id: '3',
            type: AlertType.reminder,
            title: 'MISSED SESSION FOLLOW-UP',
            description:
                'Good Morning!\nYou missed a Session.\nIt looks like you missed Sand Play at 3:00 PM today. Would you like to reschedule?',
            timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
            priority: AlertPriority.high,
          ),
        ];
      });
    } catch (e) {
      print('Error loading alerts: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Alerts',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Stay updated with your therapy schedule and activities',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),

                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search Alerts',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Alerts List
                if (_isLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  )
                else if (alerts.isEmpty)
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.notifications_none, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No Alerts',
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: alerts.length,
                    itemBuilder: (context, index) {
                      final alert = alerts[index];
                      return _buildAlertCard(alert, isMobile);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAlertCard(AlertItem alert, bool isMobile) {
    final bgColor = _getAlertColor(alert.type);
    final icon = _getAlertIcon(alert.type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title with Icon
            Row(
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    alert.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              alert.description,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getAlertColor(AlertType type) {
    switch (type) {
      case AlertType.schedule:
        return const Color(0xFF5B7FD6); // Blue
      case AlertType.alert:
        return const Color(0xFF5B9FD6); // Light Blue
      case AlertType.reminder:
        return const Color(0xFF5B8FD6); // Medium Blue
    }
  }

  IconData _getAlertIcon(AlertType type) {
    switch (type) {
      case AlertType.schedule:
        return Icons.event_note;
      case AlertType.alert:
        return Icons.notifications_active;
      case AlertType.reminder:
        return Icons.pending_actions;
    }
  }
}

enum AlertType { schedule, alert, reminder }

enum AlertPriority { low, medium, high }

class AlertItem {
  final String id;
  final AlertType type;
  final String title;
  final String description;
  final DateTime timestamp;
  final AlertPriority priority;

  AlertItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.priority,
  });

  // TODO: Implement fromJson for backend response parsing
  // factory AlertItem.fromJson(Map<String, dynamic> json) {
  //   return AlertItem(
  //     id: json['id'],
  //     type: AlertType.values.byName(json['type'].toLowerCase()),
  //     title: json['title'],
  //     description: json['description'],
  //     timestamp: DateTime.parse(json['timestamp']),
  //     priority: AlertPriority.values.byName(json['priority'].toLowerCase()),
  //   );
  // }
}
