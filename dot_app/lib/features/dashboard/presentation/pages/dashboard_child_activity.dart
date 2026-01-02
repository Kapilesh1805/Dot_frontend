import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../../../auth/data/providers/auth_provider.dart';
import '../../../dashboard/data/providers/therapist_child_provider.dart';
import '../widgets/add_activity_dialog.dart';


class DashboardChildActivity extends StatefulWidget {
  final bool showAddButton;
  final VoidCallback? onAddActivity;
  
  const DashboardChildActivity({super.key, this.showAddButton = false, this.onAddActivity});

  @override
  State<DashboardChildActivity> createState() => _DashboardChildActivityState();
}

class _DashboardChildActivityState extends State<DashboardChildActivity> {
  String _searchQuery = '';
  bool _isUploadingVideo = false;
  final Map<String, dynamic> _selectedVideos = {}; // Track selected videos by activity ID

  // TODO: Backend API Integration for Child Activities
  // GET /api/child/activities
  // Description: Fetch all activities assigned to the child
  // Response: {
  //   "activities": [
  //     {
  //       "activityId": 1,
  //       "name": "Walking Practice",
  //       "category": "Physical Development",
  //       "description": "Practice walking exercises",
  //       "instructions": [
  //         "Stand straight with feet apart",
  //         "Walk forward slowly",
  //         "Maintain balance throughout"
  //       ],
  //       "duration": "10 minutes",
  //       "difficulty": "easy",
  //       "imageUrl": "https://...",
  //       "status": "pending",
  //       "dueDate": "2025-12-20"
  //     },
  //     ...
  //   ]
  // }
  //
  // POST /api/child/activity/{activityId}/upload-video
  // Description: Upload completed activity video
  // Body: FormData {
  //   "videoFile": File,
  //   "activityId": 1,
  //   "childId": {childId},
  //   "uploadDate": "2025-12-14T10:30:00Z"
  // }
  // Response: {
  //   "uploadId": "upload_123",
  //   "activityId": 1,
  //   "status": "completed",
  //   "uploadedAt": "2025-12-14T10:30:00Z",
  //   "approvalStatus": "pending"
  // }

  final List<Map<String, dynamic>> activities = [
    {
      'id': '1',
      'name': 'Jumping',
      'category': 'Physical Development',
      'description': 'Jumping is a gross motor activity that helps develop lower body strength, coordination, balance and timing. It improves the child\'s ability to control their body movements and enhances spatial awareness. This activity also provides sensory input and helps build confidence in children.',
      'duration': '10 minutes',
      'difficulty': 'easy',
      'emoji': '🧗',
      'status': 'pending',
      'instructions': [
        'Stand straight with feet apart',
        'Jump and give high five',
        'If child is not able, perform some small stool and ask the child to jump from stool and give high five',
        'Once child performs the activities give some targets to touch',
      ],
      'materialsNeeded': [
        'Not necessary',
      ],
      'steps': [
        'Ask the child to stand with feet shoulder-width apart',
        'Demonstrate jumping motion and give a high five at the peak',
        'If the child cannot jump independently, provide a small stool or step for them to jump from',
        'Offer hand support and guidance while they jump',
        'Once they get comfortable, set targets (like touching a hanging object) for them to aim for while jumping',
        'Encourage and praise their efforts',
      ],
      'howCanWeUseIt': [
        'Level 1: Ask the child to jump by holding parents hands by following their commands. The parent provides full support.',
        'Level 2: Ask the child to jump with minimal assistance. The parent holds one hand or provides light hip support.',
        'Level 3: Ask the child to jump independently. The parent is ready to catch them if needed.',
      ],
      'assistanceModification': [
        'Make the child jump from the last step on the stairs for easier jumping',
        'Hold the child\'s hand or hip and assist them to jump',
        'Use a lower surface initially and gradually increase height',
        'Provide verbal encouragement and visual targets',
        'Start with simple jumping and gradually increase complexity',
      ],
      'dueDate': '2025-12-20',
    },
    {
      'id': '2',
      'name': 'Color Recognition',
      'category': 'Cognitive Development',
      'description': 'Color recognition is a fundamental cognitive skill that helps children identify and distinguish different colors. This activity supports visual perception, memory development, language skills, and cognitive organization. It forms the foundation for future learning in subjects like art, science, and mathematics.',
      'duration': '8 minutes',
      'difficulty': 'easy',
      'emoji': '🎨',
      'status': 'pending',
      'instructions': [],
      'materialsNeeded': [
        'Color cards or colored objects (red, blue, yellow, green)',
        'Everyday objects matching these colors',
      ],
      'steps': [
        'Gather colored cards or objects in basic colors (red, blue, yellow, green)',
        'Sit with the child in a comfortable position',
        'Show one color card and name it clearly',
        'Ask the child to repeat the color name',
        'Point to objects in the surroundings that match that color',
        'Ask the child to find other items of the same color',
        'Practice with one color at a time before moving to the next',
        'Repeat this activity daily for better retention',
      ],
      'howCanWeUseIt': [
        'Level 1: Show color cards and ask the child to name them. Provide lots of visual examples.',
        'Level 2: Hide colored objects around the room and ask the child to find all red items, blue items, etc.',
        'Level 3: Describe objects using colors and ask the child to identify them (e.g., "Find something blue")',
      ],
      'assistanceModification': [
        'Use brighter, more saturated colors for better visibility and distinction',
        'Start with only 2-3 colors instead of many at once',
        'Use real objects instead of just color cards',
        'Provide physical guidance by pointing to objects together',
        'Use songs or rhymes to help remember color names',
      ],
      'dueDate': '2025-12-19',
    },
    {
      'id': '3',
      'name': 'Shape Sorting',
      'category': 'Cognitive Development',
      'description': 'Shape sorting is an excellent activity for developing problem-solving skills, hand-eye coordination, and spatial awareness. It helps children understand the concept of shapes and how objects fit together. This activity also develops fine motor skills through manipulation and persistence in completing the task.',
      'duration': '12 minutes',
      'difficulty': 'medium',
      'emoji': '⬛',
      'status': 'pending',
      'instructions': [],
      'materialsNeeded': [
        'Shape sorter toy',
        'Shape blocks (circles, squares, triangles)',
        'Storage container',
      ],
      'steps': [
        'Place the shape sorter toy on a flat table at the child\'s eye level',
        'Arrange the shape blocks in front of the child',
        'Show the child how to hold a shape block properly',
        'Demonstrate inserting a shape slowly and clearly',
        'Let the child watch as the shape goes inside',
        'Retrieve the shape from the storage compartment',
        'Encourage the child to try with your guidance',
        'Repeat with different shapes',
        'Allow the child to explore and try independently',
      ],
      'howCanWeUseIt': [
        'Level 1: Use a sorter with large holes and shapes. The parent shows which shape goes where.',
        'Level 2: Use standard-sized sorters. The child tries to match shapes with minimal help.',
        'Level 3: Use complex sorters with multiple shapes. The child solves the problem independently.',
      ],
      'assistanceModification': [
        'Start with just 2 shapes and gradually add more',
        'Use larger shape sorters with bigger holes',
        'Place the shape directly above the hole to guide the child',
        'Gently guide the child\'s hand to help them insert the shape',
        'Celebrate every successful insertion with praise',
      ],
      'dueDate': '2025-12-21',
    },
    {
      'id': '4',
      'name': 'Fine Motor Skills Practice',
      'category': 'Physical Development',
      'description': 'Fine motor skills involve the coordination of small muscles, particularly in the hands and fingers. Drawing and writing activities strengthen these muscles and develop the precision needed for academic tasks. This activity improves pencil grip, hand-eye coordination, and lays the foundation for writing abilities.',
      'duration': '15 minutes',
      'difficulty': 'medium',
      'emoji': '✏️',
      'status': 'pending',
      'instructions': [],
      'materialsNeeded': [
        'Paper (A4 or larger)',
        'Crayons or colored pencils',
        'Pencils with proper grip',
        'Pencil grip aids (optional)',
      ],
      'steps': [
        'Prepare the workspace with plenty of paper',
        'Arrange crayons and pencils within the child\'s reach',
        'Show the child how to hold the crayon or pencil correctly (tripod grip)',
        'Encourage free scribbling and drawing without pressure',
        'Gradually introduce simple shapes like lines, circles, and dots',
        'Help the child draw horizontal and vertical lines',
        'Introduce basic shapes like squares and triangles',
        'Praise all attempts and display their artwork',
      ],
      'howCanWeUseIt': [
        'Level 1: Free scribbling and coloring large areas. Let the child explore colors and marks.',
        'Level 2: Guided lines and simple shapes. Provide outlines for the child to color.',
        'Level 3: Drawing and copying simple shapes. The child creates their own drawings.',
      ],
      'assistanceModification': [
        'Use thicker crayons that are easier to grip',
        'Provide pencil grip aids or foam grips',
        'Use shorter, triangular pencils for better control',
        'Tape the paper to the table to prevent it from moving',
        'Start with large surfaces and gradually reduce to smaller spaces',
      ],
      'dueDate': '2025-12-18',
    },
    {
      'id': '5',
      'name': 'Social Interaction Skills',
      'category': 'Social Development',
      'description': 'Social interaction skills are essential for a child\'s emotional and social development. Learning to greet others, make eye contact, and engage in turn-taking builds confidence and helps children develop healthy relationships. These skills form the foundation for all future social and academic success.',
      'duration': '10 minutes',
      'difficulty': 'easy',
      'emoji': '👋',
      'status': 'pending',
      'instructions': [],
      'materialsNeeded': [
        'Family members or peers to interact with',
        'Optional: Picture cards showing greetings',
      ],
      'steps': [
        'Start by teaching simple greetings like "Hello" and "Goodbye"',
        'Practice saying these words together multiple times',
        'Demonstrate waving while saying goodbye',
        'Teach handshakes or high-fives as greeting gestures',
        'Practice making eye contact during interactions',
        'Introduce turn-taking in simple conversations',
        'Role-play greeting scenarios with family members',
        'Practice with different people in different settings',
      ],
      'howCanWeUseIt': [
        'Level 1: Practice greetings with family members in the home environment. The parent guides every step.',
        'Level 2: Greet familiar people in familiar settings. The child initiates some greetings independently.',
        'Level 3: Practice in social settings with peers. The child engages in conversation exchanges.',
      ],
      'assistanceModification': [
        'Use visual cues or picture cards showing how to greet',
        'Practice in calm, familiar environments first',
        'Break down interactions into small, manageable steps',
        'Use mirrors to help the child practice eye contact',
        'Reward and praise every successful interaction',
      ],
      'dueDate': '2025-12-22',
    },
    {
      'id': '6',
      'name': 'Music and Rhythm',
      'category': 'Emotional Development',
      'description': 'Explore music and develop rhythm sense',
      'duration': '12 minutes',
      'difficulty': 'easy',
      'emoji': '🎵',
      'status': 'pending',
      'instructions': [
        'Play soft music',
        'Encourage movement to music',
        'Practice clapping along',
        'Introduce rhythm instruments',
        'Dance together to songs',
      ],
      'dueDate': '2025-12-20',
    },
  ];

  Future<void> _handleAddActivity() async {
    // Get current activities list from provider BEFORE showing dialog
    final provider = Provider.of<TherapistChildProvider>(context, listen: false);
    final currentActivities = provider.activities;

    // Show dialog and await result
    final newActivity = await AddActivityDialog.show(
      context: context,
      currentActivities: currentActivities,
    );

    // Dialog has fully closed - safe to update UI
    if (newActivity != null && mounted) {
      // Get fresh provider reference after dialog closes
      final freshProvider = Provider.of<TherapistChildProvider>(context, listen: false);
      final activityName = newActivity['name'] ?? 'Activity';
      
      // Add to provider
      freshProvider.addActivity(newActivity);
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Activity "$activityName" added successfully'),
            backgroundColor: Colors.green[600],
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  List<Map<String, dynamic>> _getFilteredActivities() {
    // Combine hardcoded activities with provider activities
    final provider = Provider.of<TherapistChildProvider>(context, listen: false);
    final allActivities = [...activities, ...provider.activities];
    
    if (_searchQuery.isEmpty) {
      return allActivities;
    }

    return allActivities
        .where((activity) =>
            activity['name']
                .toString()
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            activity['category']
                .toString()
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void _showActivityDetails(Map<String, dynamic> activity) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildActivityDetailsSheet(activity),
    );
  }

  Widget _buildActivityDetailsSheet(Map<String, dynamic> activity) {
    const textColor = Colors.black;
    final subtextColor = Colors.grey[600];

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => SingleChildScrollView(
        controller: scrollController,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Activity Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity['name'] ?? 'Unknown Activity',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activity['category'] ?? 'General',
                          style: TextStyle(
                            fontSize: 14,
                            color: subtextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      // Delete Button (only for admin/therapist)
                      if (widget.showAddButton)
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Delete Activity'),
                                content: const Text('Are you sure you want to delete this activity?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogContext),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      final provider = Provider.of<TherapistChildProvider>(context, listen: false);
                                      final index = provider.activities.indexWhere((a) => a['id'] == activity['id']);
                                      if (index >= 0) {
                                        provider.removeActivity(index);
                                      }
                                      Navigator.pop(dialogContext);
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Activity deleted successfully'),
                                          backgroundColor: Colors.red,
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: const Padding(
                            padding: EdgeInsets.only(right: 12),
                            child: Icon(Icons.delete, size: 24, color: Colors.red),
                          ),
                        ),
                      // Close Button
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.close, size: 28),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Emoji Display
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  activity['emoji'] ?? '⭐',
                  style: const TextStyle(fontSize: 64),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),

              // Activity Info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoCard('Duration', activity['duration'] ?? '15 minutes'),
                  _buildInfoCard('Difficulty', activity['difficulty'] ?? 'medium'),
                  _buildInfoCard('Due Date', activity['dueDate']?.toString().split('-').skip(2).join('-') ?? 'N/A'),
                ],
              ),
              const SizedBox(height: 20),

              // Media Display (if available)
              if (activity['mediaBytes'] != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Demonstration Media',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey[200],
                      ),
                      child: () {
                        try {
                          final mediaBytes = activity['mediaBytes'];
                          if (mediaBytes != null && (mediaBytes is List || mediaBytes is Uint8List)) {
                            if (activity['mediaType'] == 'image') {
                              return Image.memory(
                                mediaBytes is Uint8List ? mediaBytes : Uint8List.fromList(mediaBytes),
                                fit: BoxFit.cover,
                              );
                            } else {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.videocam,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      activity['mediaName'] ?? 'Video Media',
                                      style: const TextStyle(color: Colors.grey),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            }
                          }
                          return Center(
                            child: Text(
                              'Media unavailable',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          );
                        } catch (e) {
                          return Center(
                            child: Text(
                              'Error loading media',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          );
                        }
                      }(),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),

              // Description
              Text(
                'Description',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                activity['description'] ?? 'No description available',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),

              // MATERIALS NEEDED
              Text(
                '• MATERIALS NEEDED',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(
                  (activity['materialsNeeded'] as List?)?.length ?? 0,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontSize: 14)),
                        Expanded(
                          child: Text(
                            activity['materialsNeeded'][index],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // STEPS
              Text(
                '• STEPS',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(
                  (activity['steps'] as List?)?.length ?? 0,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1976D2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            activity['steps'][index],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[800],
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // HOW CAN WE USE IT?
              Text(
                '• HOW CAN WE USE IT?',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(
                  (activity['howCanWeUseIt'] as List?)?.length ?? 0,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4CAF50),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            activity['howCanWeUseIt'][index],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[800],
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ASSISTANCE/MODIFICATION
              Text(
                '• ASSISTANCE/MODIFICATION',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(
                  (activity['assistanceModification'] as List?)?.length ?? 0,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontSize: 14)),
                        Expanded(
                          child: Text(
                            activity['assistanceModification'][index],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Upload Video Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isUploadingVideo ? null : () => _pickAndUploadVideo(activity),
                  icon: _isUploadingVideo
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.cloud_upload, size: 20),
                  label: Text(
                    _selectedVideos[activity['id']] != null
                        ? 'Video Selected: ${(_selectedVideos[activity['id']]?['name'] as String?) ?? 'unknown'}'
                        : 'Upload Completed Video',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1FC7E9),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    disabledBackgroundColor: Colors.grey[400],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Mark Complete Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Implement mark as complete
                    // POST /api/child/activity/{activityId}/mark-complete
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Activity marked as complete!'),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check_circle, size: 20),
                  label: const Text(
                    'Mark as Complete',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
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

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: appBarColor,
            elevation: 0,
            title: Text(
              'Games',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
          body: Column(
            children: [
              // Add Activity Button (only for admin/therapist)
              if (widget.showAddButton)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 12 : 20,
                    vertical: 12,
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _handleAddActivity,
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text(
                        'Add Activity',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1FC7E9),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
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

              // Activities List
              Expanded(
                child: Consumer<TherapistChildProvider>(
                  builder: (context, therapistChildProvider, _) {
                    final filteredActivities = _getFilteredActivities();
                    
                    return filteredActivities.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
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
                          )
                        : GridView.builder(
                            padding: EdgeInsets.all(isMobile ? 12 : 20),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isMobile
                                  ? 1
                                  : (screenWidth > 1200
                                      ? 3
                                      : screenWidth > 900
                                          ? 2
                                          : 1),
                              crossAxisSpacing: isMobile ? 0 : 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: isMobile ? 0.85 : 1.0,
                            ),
                            itemCount: filteredActivities.length,
                            itemBuilder: (context, index) {
                              final activity = filteredActivities[index];
                              return _buildActivityCard(activity);
                            },
                          );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActivityCard(Map<String, dynamic> activity) {
    const cardColor = Colors.white;
    final borderColor = Colors.grey[300];
    const textColor = Colors.black;

    return GestureDetector(
      onTap: () => _showActivityDetails(activity),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor!, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Activity Media Header (Image or Emoji)
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: activity['mediaBytes'] != null
                  ? () {
                      try {
                        final mediaBytes = activity['mediaBytes'];
                        if (mediaBytes != null && (mediaBytes is List || mediaBytes is Uint8List)) {
                          return Image.memory(
                            mediaBytes is Uint8List ? mediaBytes : Uint8List.fromList(mediaBytes),
                            fit: BoxFit.cover,
                          );
                        }
                        return Center(
                          child: Text(
                            activity['emoji'] ?? '⭐',
                            style: const TextStyle(fontSize: 56),
                          ),
                        );
                      } catch (e) {
                        return Center(
                          child: Text(
                            activity['emoji'] ?? '⭐',
                            style: const TextStyle(fontSize: 56),
                          ),
                        );
                      }
                    }()
                  : Center(
                      child: Text(
                        activity['emoji'] ?? '⭐',
                        style: const TextStyle(fontSize: 56),
                      ),
                    ),
            ),

            // Activity Name and Button
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    activity['name'] ?? 'Unknown Activity',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _showActivityDetails(activity),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1FC7E9),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'View Details',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Video Upload Implementation
  Future<void> _pickAndUploadVideo(Map<String, dynamic> activity) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? video = await picker.pickVideo(
        source: ImageSource.gallery,
      );
      
      if (video != null) {
        // Update UI to show selected video
        setState(() {
          _selectedVideos[activity['id']] = {
            'name': video.name,
            'path': video.path,
          };
        });
        
        // Get video bytes
        final videoBytes = await video.readAsBytes();
        
        // Upload the video
        await _uploadVideoToBackend(videoBytes, activity);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting video: $e'),
            backgroundColor: Colors.red[600],
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _uploadVideoToBackend(List<int> videoBytes, Map<String, dynamic> activity) async {
    try {
      setState(() => _isUploadingVideo = true);

      // TODO: Implement actual HTTP upload
      // Use dio or http package with progress tracking
      // Example with dio:
      // final dio = Dio();
      // FormData formData = FormData.fromMap({
      //   'videoFile': MultipartFile.fromBytes(videoBytes),
      //   'activityId': activity['id'],
      //   'childId': childId,
      // });
      // final response = await dio.post(
      //   'https://api.dot-app.com/api/child/activity/${activity['id']}/upload-video',
      //   data: formData,
      //   onSendProgress: (int sent, int total) {
      //     double progress = sent / total;
      //     // Update progress: progress * 100 = percentage
      //   },
      // );

      // Simulate upload delay
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        setState(() => _isUploadingVideo = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Video uploaded successfully for ${activity['name']}!'),
            backgroundColor: Colors.green[600],
            duration: const Duration(seconds: 3),
          ),
        );

        // Clear the selected video after successful upload
        setState(() {
          _selectedVideos[activity['id']] = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploadingVideo = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload video: $e'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    }
  }
}
