import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:dot_app/features/dashboard/data/services/activity_service.dart';
import '../widgets/add_activity_dialog.dart';

class DashboardActivity extends StatefulWidget {
  const DashboardActivity({super.key});

  @override
  State<DashboardActivity> createState() => _DashboardActivityState();
}

class _DashboardActivityState extends State<DashboardActivity> {
  final ActivityService _activityService = ActivityService();
  List<dynamic> _games = [];
  bool _loading = true;
  String _searchQuery = '';

  // Sample game data with images (from your design)
  final List<Map<String, dynamic>> _sampleGames = [
    {
      'id': '1',
      'name': 'JUMPING',
      'category': 'Physical Development',
      'description': 'Jumping is a gross motor activity that helps develop lower body strength, coordination, balance and timing. It improves the child\'s ability to control their body movements and enhances spatial awareness. This activity also provides sensory input and helps build confidence in children.',
      'duration': '10 minutes',
      'difficulty': 'easy',
      'emoji': '🧗',
      'status': 'pending',
      'steps': [
        'Ask the child to stand with feet shoulder-width apart',
        'Demonstrate jumping motion and give a high five at the peak',
        'If the child cannot jump independently, provide a small stool or step for them to jump from',
        'Offer hand support and guidance while they jump',
        'Once they get comfortable, set targets (like touching a hanging object) for them to aim for while jumping',
        'Encourage and praise their efforts',
      ],
      'assistanceModification': [
        'Make the child jump from the last step on the stairs for easier jumping',
        'Hold the child\'s hand or hip and assist them to jump',
        'Use a lower surface initially and gradually increase height',
        'Provide verbal encouragement and visual targets',
        'Start with simple jumping and gradually increase complexity',
      ],
    },
    {
      'id': '2',
      'name': 'COLOR RECOGNITION',
      'category': 'Cognitive Development',
      'description': 'Color recognition is a fundamental cognitive skill that helps children identify and distinguish different colors. This activity supports visual perception, memory development, language skills, and cognitive organization. It forms the foundation for future learning in subjects like art, science, and mathematics.',
      'duration': '8 minutes',
      'difficulty': 'easy',
      'emoji': '🎨',
      'status': 'pending',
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
      'assistanceModification': [
        'Use brighter, more saturated colors for better visibility and distinction',
        'Start with only 2-3 colors instead of many at once',
        'Use real objects instead of just color cards',
        'Provide physical guidance by pointing to objects together',
        'Use songs or rhymes to help remember color names',
      ],
    },
    {
      'id': '3',
      'name': 'SHAPE SORTING',
      'category': 'Cognitive Development',
      'description': 'Shape sorting is an excellent activity for developing problem-solving skills, hand-eye coordination, and spatial awareness. It helps children understand the concept of shapes and how objects fit together. This activity also develops fine motor skills through manipulation and persistence in completing the task.',
      'duration': '12 minutes',
      'difficulty': 'medium',
      'emoji': '⬛',
      'status': 'pending',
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
      'assistanceModification': [
        'Start with just 2 shapes and gradually add more',
        'Use larger shape sorters with bigger holes',
        'Place the shape directly above the hole to guide the child',
        'Gently guide the child\'s hand to help them insert the shape',
        'Celebrate every successful insertion with praise',
      ],
    },
    {
      'id': '4',
      'name': 'FINE MOTOR SKILLS PRACTICE',
      'category': 'Physical Development',
      'description': 'Fine motor skills involve the coordination of small muscles, particularly in the hands and fingers. Drawing and writing activities strengthen these muscles and develop the precision needed for academic tasks. This activity improves pencil grip, hand-eye coordination, and lays the foundation for writing abilities.',
      'duration': '15 minutes',
      'difficulty': 'medium',
      'emoji': '✏️',
      'status': 'pending',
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
      'assistanceModification': [
        'Use thicker crayons that are easier to grip',
        'Provide pencil grip aids or foam grips',
        'Use shorter, triangular pencils for better control',
        'Tape the paper to the table to prevent it from moving',
        'Start with large surfaces and gradually reduce to smaller spaces',
      ],
    },
    {
      'id': '5',
      'name': 'SOCIAL INTERACTION SKILLS',
      'category': 'Social Development',
      'description': 'Social interaction skills are essential for a child\'s emotional and social development. Learning to greet others, make eye contact, and engage in turn-taking builds confidence and helps children develop healthy relationships. These skills form the foundation for all future social and academic success.',
      'duration': '10 minutes',
      'difficulty': 'easy',
      'emoji': '👋',
      'status': 'pending',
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
      'assistanceModification': [
        'Use visual cues or picture cards showing how to greet',
        'Practice in calm, familiar environments first',
        'Break down interactions into small, manageable steps',
        'Use mirrors to help the child practice eye contact',
        'Reward and praise every successful interaction',
      ],
    },
    {
      'id': '6',
      'name': 'MUSIC AND RHYTHM',
      'category': 'Emotional Development',
      'description': 'Explore music and develop rhythm sense through singing, clapping, and rhythm instruments. This activity enhances auditory perception and develops musical awareness.',
      'duration': '12 minutes',
      'difficulty': 'easy',
      'emoji': '🎵',
      'status': 'pending',
      'steps': [
        'Play soft music in the background',
        'Encourage natural movement to music',
        'Practice clapping along to the beat',
        'Introduce rhythm instruments like drums and maracas',
        'Dance together to songs with clear rhythms',
      ],
      'assistanceModification': [
        'Start with simple songs with clear beats',
        'Use louder, more pronounced rhythms initially',
        'Clap together to help the child follow the beat',
        'Celebrate all attempts at participation',
        'Use familiar songs the child enjoys',
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadGames();
  }

  Future<void> _loadGames() async {
    setState(() => _loading = true);
    try {
      // ========================================
      // 🔧 BACKEND CONNECTIVITY - ACTIVITY GAMES
      // ========================================
      // Endpoint: GET /games/list
      // Service Method: ActivityService.fetchAllGames()
      // Expected Response: List<Game>
      // Response Format: [
      //   {
      //     id: string,
      //     name: string,
      //     image: string (URL),
      //     category: string,
      //     description: string,
      //     difficulty: string ("easy" | "medium" | "hard"),
      //     ageGroup: string ("3-5" | "5-7" | "7-9"),
      //     duration: number (in minutes),
      //     benefits: string[],
      //     instructions: string,
      //     materials: string[]
      //   }
      // ]
      // On Error: Falls back to _sampleGames
      // ========================================
      final games = await _activityService.fetchAllGames();
      
      setState(() {
        _games = games.isNotEmpty ? games : _sampleGames;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Error loading games: $e');
      setState(() {
        _games = _sampleGames;
        _loading = false;
      });
    }
  }

  List<dynamic> _getFilteredGames() {
    if (_searchQuery.isEmpty) {
      return _games;
    }
    return _games
        .where((game) =>
            game['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
            game['category'].toString().toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void _showGameDetail(dynamic game) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: 320,
          constraints: const BoxConstraints(maxHeight: 420),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game['name'] ?? 'Game',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _buildDetailImageWidget(game),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Category: ${game['category'] ?? 'N/A'}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    game['description'] ?? 'No description available',
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // STEPS
                  if ((game['steps'] as List?)?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 8),
                    const Text(
                      '• STEPS',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(
                        (game['steps'] as List).length,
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
                                  game['steps'][index],
                                  style: const TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ASSISTANCE / MODIFICATION
                  if ((game['assistanceModification'] as List?)?.isNotEmpty ?? false) ...[
                    const Text(
                      '• ASSISTANCE/MODIFICATION',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(
                        (game['assistanceModification'] as List).length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(fontSize: 14)),
                              Expanded(
                                child: Text(
                                  game['assistanceModification'][index],
                                  style: const TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          _confirmDeleteActivity(game);
                        },
                        icon: const Icon(Icons.delete, size: 18),
                        label: const Text('Delete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                        },
                        child: const Text(
                          'Close',
                          style: TextStyle(
                            color: Color(0xFF5B8DEE),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddActivityDialog() async {
    final newActivity = await AddActivityDialog.show(
      context: context,
      currentActivities: _games,
    );

    if (newActivity != null && mounted) {
      setState(() {
        _games.add(newActivity);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Activity "${newActivity['name']}" added successfully'),
            backgroundColor: Colors.green[600],
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _confirmDeleteActivity(dynamic game) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Activity'),
        content: Text(
          'Are you sure you want to delete "${game['name']}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _deleteActivity(game);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _deleteActivity(dynamic game) {
    setState(() {
      _games.removeWhere((g) => g['id'] == game['id']);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Activity "${game['name']}" deleted successfully'),
        backgroundColor: Colors.green[600],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final filteredGames = _getFilteredGames();

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12 : 16,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Add Button
            isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Activities',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: const Color(0xFF1F2937),
                            ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _showAddActivityDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Activity'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Activities',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: const Color(0xFF1F2937),
                            ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showAddActivityDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Activity'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
            const SizedBox(height: 12),

            // Search Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4F8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search Activity',
                        hintStyle: TextStyle(
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      style: const TextStyle(
                        color: Color(0xFF1F2937),
                        fontWeight: FontWeight.w500,
                      ),
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Loading State
            if (_loading)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (filteredGames.isEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.sports_gymnastics,
                      size: 64,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No games found',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            else
              // Games Grid - Mobile Responsive (3 columns on mobile, 4 on tablet/desktop)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 3 : (screenWidth < 1000 ? 4 : 5),
                  crossAxisSpacing: isMobile ? 10 : 12,
                  mainAxisSpacing: isMobile ? 10 : 12,
                  childAspectRatio: 0.75,
                ),
                itemCount: filteredGames.length,
                itemBuilder: (context, index) {
                  final game = filteredGames[index];
                  return _buildGameCard(game, isMobile);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard(dynamic game, bool isMobile) {
    return GestureDetector(
      onTap: () => _showGameDetail(game),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  color: Colors.grey[200],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  child: _buildImageWidget(game, isMobile),
                ),
              ),
            ),
            // Game Name
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, top: 8, bottom: 2),
              child: Text(
                game['name'] ?? 'Game',
                style: TextStyle(
                  fontSize: isMobile ? 11 : 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            // Category Badge
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  game['category'] ?? 'Other',
                  style: TextStyle(
                    fontSize: isMobile ? 9 : 10,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3B82F6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailImageWidget(dynamic game) {
    // Check if the game has mediaBytes (uploaded image)
    if (game['mediaBytes'] != null && game['mediaType'] == 'image') {
      return Image.memory(
        game['mediaBytes'] as Uint8List,
        height: 140,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 140,
            width: double.infinity,
            color: Colors.grey[300],
            child: const Icon(Icons.image_not_supported),
          );
        },
      );
    }
    
    // Otherwise use asset image
    return Image.asset(
      game['image'] ?? 'assets/images/placeholder.png',
      height: 140,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 140,
          width: double.infinity,
          color: Colors.grey[300],
          child: const Icon(Icons.image_not_supported),
        );
      },
    );
  }

  Widget _buildImageWidget(dynamic game, bool isMobile) {
    // Check if the game has mediaBytes (uploaded image)
    if (game['mediaBytes'] != null && game['mediaType'] == 'image') {
      return Image.memory(
        game['mediaBytes'] as Uint8List,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[300],
            child: const Icon(Icons.image_not_supported),
          );
        },
      );
    }
    
    // Otherwise use asset image
    return Image.asset(
      game['image'] ?? 'assets/images/placeholder.png',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[300],
          child: const Icon(Icons.image_not_supported),
        );
      },
    );
  }
}

