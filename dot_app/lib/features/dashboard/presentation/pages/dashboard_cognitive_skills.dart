import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/data/providers/auth_provider.dart';
import 'game_routes.dart';


class DashboardCognitiveSkills extends StatefulWidget {
  final String moduleName;

  const DashboardCognitiveSkills({
    super.key,
    this.moduleName = 'Cognitive Skills',
  });

  @override
  State<DashboardCognitiveSkills> createState() =>
      _DashboardCognitiveSkillsState();
}

class _DashboardCognitiveSkillsState extends State<DashboardCognitiveSkills> {
  String _searchQuery = '';

  // TODO: Backend API Integration for Cognitive Skills
  // GET /api/child/modules/{moduleId}/activities
  // Description: Fetch all activities/games for a specific module (e.g., Cognitive Skills)
  // Path Parameters:
  //   - moduleId: 2 (for Cognitive Development)
  // Query Parameters:
  //   - childId: {childId}
  //   - status: all (or filter by 'completed', 'pending', 'in-progress')
  // Response: {
  //   "moduleId": 2,
  //   "moduleName": "Cognitive Skills",
  //   "activities": [
  //     {
  //       "activityId": 1,
  //       "categoryId": 1,
  //       "categoryName": "Education",
  //       "activityName": "Alphabets",
  //       "imageUrl": "https://...",
  //       "description": "Learn alphabets",
  //       "difficulty": "easy",
  //       "status": "pending",
  //       "completionPercentage": 0
  //     },
  //     ...
  //   ]
  // }
  //
  // GET /api/child/modules/{moduleId}/categories
  // Description: Fetch all activity categories within a module
  // Response: [
  //   {"categoryId": 1, "categoryName": "Education", "icon": "book"},
  //   {"categoryId": 2, "categoryName": "Games", "icon": "games"},
  //   ...
  // ]
  //
  // POST /api/child/activity/{activityId}/start
  // Description: Start an activity/game session
  // Body: {
  //   "activityId": 1,
  //   "childId": {childId},
  //   "startTime": "2025-12-14T10:30:00Z"
  // }
  // Response: {
  //   "sessionId": "sess_123",
  //   "activityId": 1,
  //   "status": "in-progress",
  //   "startTime": "2025-12-14T10:30:00Z"
  // }

  final List<Map<String, dynamic>> activities = [
    // Education Category
    {
      'categoryName': 'Education',
      'activities': [
        {
          'name': 'Alphabets',
          'emoji': '🔤',
          'icon': Icons.text_fields,
        },
        {
          'name': 'Numbers',
          'emoji': '🔢',
          'icon': Icons.numbers,
        },
        {
          'name': 'Body parts',
          'emoji': '👤',
          'icon': Icons.accessibility_new,
        },
      ],
    },
    // Games Category - Combined Games, Activities, and Fun Games
    {
      'categoryName': 'Games',
      'activities': [
        {
          'name': 'Colors',
          'emoji': '🎨',
          'icon': Icons.palette,
        },
        {
          'name': 'Shapes',
          'emoji': '⬛',
          'icon': Icons.square,
        },
        {
          'name': 'Flash Cards',
          'emoji': '📇',
          'icon': Icons.card_membership,
        },
        {
          'name': 'ADL',
          'emoji': '🧑‍🍳',
          'icon': Icons.emoji_food_beverage,
        },
        {
          'name': 'Coloring',
          'emoji': '🖍️',
          'icon': Icons.edit,
        },
        {
          'name': 'Matching',
          'emoji': '🔗',
          'icon': Icons.link,
        },
        {
          'name': 'Puzzles',
          'emoji': '🧩',
          'icon': Icons.dashboard_customize,
        },
        {
          'name': 'Star Games',
          'emoji': '⭐',
          'icon': Icons.star,
        },
        {
          'name': 'Identifying',
          'emoji': '🔍',
          'icon': Icons.search,
        },
      ],
    },
  ];

  List<Map<String, dynamic>> _getFilteredActivities() {
    if (_searchQuery.isEmpty) {
      return activities;
    }

    return activities
        .map((category) {
          final filteredActivities =
              (category['activities'] as List<Map<String, dynamic>>)
                  .where((activity) =>
                      activity['name']
                          .toString()
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase()) ||
                      category['categoryName']
                          .toString()
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase()))
                  .toList();

          if (filteredActivities.isEmpty) {
            return null;
          }

          return {
            'categoryName': category['categoryName'],
            'activities': filteredActivities,
          };
        })
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  void _startActivity(String activityName) {
    final routeName = GameRoutes.routeForActivity(activityName);
    if (routeName != null) {
      Navigator.pushNamed(
        context,
        routeName,
        arguments: {'gameName': activityName},
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Starting $activityName...'),
        duration: const Duration(seconds: 2),
      ),
    );

    // In production, navigate to the activity game screen
    // Navigator.push(context, MaterialPageRoute(
    //   builder: (context) => ActivityGameScreen(activityId: activityId),
    // ));
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        const bgColor = Colors.white;
        const textColor = Colors.black;
        const appBarColor = Colors.white;
        final filteredActivities = _getFilteredActivities();

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: appBarColor,
            elevation: 0,
            title: Text(
              widget.moduleName,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () {
                  // Show menu options
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Options'),
                      content: const Text('Module options menu'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Icon(Icons.more_vert, size: 24, color: textColor),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Search Bar
              Padding(
                padding: EdgeInsets.all(isMobile ? 12 : 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search activity',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
              // Activities Content
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 12 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Activities by Category
                        if (filteredActivities.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 48,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No activities found',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: filteredActivities.map((category) {
                              final categoryName =
                                  category['categoryName'] as String;
                              final categoryActivities = category['activities']
                                  as List<Map<String, dynamic>>;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Category Title
                                  Text(
                                    categoryName,
                                    style: TextStyle(
                                      fontSize: isMobile ? 14 : 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Activities Grid - Responsive based on screen width
                                  GridView.builder(
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: isMobile ? 3 : (screenWidth > 1200 ? 6 : screenWidth > 900 ? 5 : 4),
                                      crossAxisSpacing: isMobile ? 10 : 12,
                                      mainAxisSpacing: isMobile ? 10 : 12,
                                      childAspectRatio: 1.0,
                                    ),
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: categoryActivities.length,
                                    itemBuilder: (context, index) {
                                      final activity =
                                          categoryActivities[index];
                                      return _buildActivityCard(
                                        context: context,
                                        activityName:
                                            activity['name'] as String,
                                        emoji: activity['emoji'] as String,
                                        isMobile: isMobile,
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                ],
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActivityCard({
    required BuildContext context,
    required String activityName,
    required String emoji,
    required bool isMobile,
  }) {
    return GestureDetector(
      onTap: () => _startActivity(activityName),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              emoji,
              style: TextStyle(
                fontSize: isMobile ? 36 : 48,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                activityName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isMobile ? 11 : 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
