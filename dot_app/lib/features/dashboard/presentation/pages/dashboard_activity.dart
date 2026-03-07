import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:dot_app/features/dashboard/data/services/activity_service.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import 'package:dot_app/core/models/user_role.dart';
import 'package:dot_app/shared/services/api_service.dart';
import '../../data/providers/therapist_child_provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:dot_app/shared/widgets/video_preview.dart';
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
  List<dynamic> _submissions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadGames());
  }

  Future<void> _loadGames() async {
    debugPrint('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('📥 LOADING ACTIVITIES FROM SERVER');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    setState(() => _loading = true);
    try {
      final authProvider = context.read<AuthProvider>();
      final role = authProvider.userRole;
      
      String? roleString;
      if (role != null) {
        roleString = role.backendValue ?? role.toString();
        debugPrint('👤 User Role: $roleString');
      }

      final activities = await _activityService.fetchActivities(role: roleString);
      debugPrint('✅ FETCH SUCCESSFUL');
      debugPrint('📊 Total activities loaded: ${activities.length}');
      debugPrint('\n📋 ACTIVITY LIST:');
      for (var i = 0; i < activities.length; i++) {
        final id = activities[i]['_id'] ?? activities[i]['id'];
        final name = activities[i]['name'] ?? 'Unknown';
        debugPrint('   [$i] $name (ID: $id)');
      }

      if (mounted) {
        setState(() {
          _games = activities;
          _loading = false;
        });
        debugPrint('\n✓ UI updated with ${activities.length} activities');
      }
    } catch (e) {
      debugPrint('❌ ERROR: $e');
      if (mounted) {
        setState(() {
          _games = [];
          _loading = false;
        });
      }
    }
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  }

  Future<void> _loadSubmissionsForActivity(String? activityId) async {
    try {
      final subs = await _activityService.fetchTherapistSubmissions();
      if (mounted) setState(() => _submissions = subs);
    } catch (e) {
      debugPrint('Error loading submissions: $e');
    }
  }

  List<dynamic> _getFilteredGames(List<dynamic> source) {
    if (_searchQuery.isEmpty) {
      return source;
    }
    return source
        .where((game) =>
            (game['name'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (game['category'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void _showGameDetail(dynamic game) {
    final auth = context.read<AuthProvider>();
    final isTherapist = auth.userRole?.backendValue.toString().toLowerCase() == 'therapist' ||
        auth.userRole?.toString().toLowerCase().contains('therapist') == true;
    if (isTherapist) _loadSubmissionsForActivity(game['id']);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final dialogSize = MediaQuery.of(dialogContext).size;
        final dialogMaxWidth = dialogSize.width < 380 ? dialogSize.width * 0.95 : 320.0;
        final dialogMaxHeightRaw = dialogSize.height * 0.85;
        final dialogMaxHeight = dialogMaxHeightRaw > 420 ? 420.0 : dialogMaxHeightRaw;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: dialogMaxWidth,
              maxHeight: dialogMaxHeight,
            ),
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
                  if (_submissions.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Submissions',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 8),
                        ..._submissions
                            .where((s) =>
                                s['activityId']?.toString() == (game['id']?.toString() ?? ''))
                            .map((sub) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  title: Text(sub['childId']?['Name'] ?? 'Child',
                                      style: const TextStyle(color: Colors.white)),
                                  subtitle: Text(
                                      sub['completedDate'] != null
                                          ? DateTime.tryParse(sub['completedDate']).toString()
                                          : '',
                                      style: const TextStyle(color: Colors.white70)),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.play_circle_outline,
                                            color: Colors.white),
                                        onPressed: () async {
                                          final url = sub['completionVideoUrl'];
                                          if (url != null) {
                                            showDialog(
                                              context: context,
                                              builder: (ctx) {
                                                final size = MediaQuery.of(ctx).size;
                                                final maxWidth =
                                                    size.width < 420 ? size.width * 0.95 : 360.0;
                                                final maxHeight = size.height * 0.85;
                                                final previewHeight = size.height < 500 ? 180.0 : 240.0;

                                                return Dialog(
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  child: ConstrainedBox(
                                                    constraints: BoxConstraints(
                                                      maxWidth: maxWidth,
                                                      maxHeight: maxHeight,
                                                    ),
                                                    child: SingleChildScrollView(
                                                      child: Padding(
                                                        padding: const EdgeInsets.all(12),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                            Text(
                                                              sub['childId']?['Name'] ?? 'Child',
                                                              style: const TextStyle(
                                                                fontWeight: FontWeight.bold,
                                                              ),
                                                            ),
                                                            const SizedBox(height: 8),
                                                            SizedBox(
                                                              height: previewHeight,
                                                              child: VideoPreview(url: url),
                                                            ),
                                                            const SizedBox(height: 8),
                                                            Text(
                                                              'Uploaded at: ${sub['completedDate'] ?? ''}',
                                                              style: const TextStyle(
                                                                color: Colors.grey,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          } else {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                    content: Text('No video URL available')));
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ))
                      ],
                    ),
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
                                decoration: const BoxDecoration(
                                  color: Color(0xFF1976D2),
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
        );
      },
    );
  }

  void _showAddActivityDialog() async {
    final newActivity = await AddActivityDialog.show(
      context: context,
      currentActivities: _games,
      onCreatedRefresh: _loadGames,
    );

    if (newActivity != null && mounted) {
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

  /// ULTRA-DETAILED DELETE - EXPLICIT _id HANDLING
  Future<void> _deleteActivity(dynamic game) async {
    // Extract IDs - prioritize _id (MongoDB format)
    final mongoId = game['_id'];
    final regularId = game['id'];
    final activityId = mongoId ?? regularId;
    final activityName = game['name'] ?? 'Unknown';

    debugPrint('\n╔════════════════════════════════════════════════════════════════════════════╗');
    debugPrint('║                    🗑️ DELETE ACTIVITY PROCESS                             ║');
    debugPrint('╚════════════════════════════════════════════════════════════════════════════╝');
    
    debugPrint('\n📌 ACTIVITY IDENTIFICATION:');
    debugPrint('   Activity Name: $activityName');
    debugPrint('   MongoDB ID (_id): $mongoId');
    debugPrint('   Regular ID (id): $regularId');
    debugPrint('   Selected ID to use: $activityId');
    debugPrint('   ID Type: ${activityId.runtimeType}');

    if (activityId == null) {
      debugPrint('\n❌ CRITICAL ERROR: Activity has NO ID!');
      debugPrint('   Available fields: ${game.keys.toList()}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Cannot delete: No ID found in activity data'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    // Show loading dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => WillPopScope(
          onWillPop: () async => false,
          child: const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Deleting activity...'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    try {
      // Count before
      final countBefore = _games.length;
      debugPrint('\n📊 BEFORE DELETION:');
      debugPrint('   Total activities: $countBefore');
      debugPrint('   Activities:');
      for (var i = 0; i < _games.length; i++) {
        final id = _games[i]['_id'] ?? _games[i]['id'];
        final name = _games[i]['name'];
        debugPrint('      [$i] $name (ID: $id)');
      }

      // Call API
      debugPrint('\n🌐 CALLING BACKEND API:');
      debugPrint('   Method: DELETE');
      debugPrint('   Activity ID: $activityId');
      debugPrint('   Endpoint: /api/therapist/activities/$activityId');

      final response = await _activityService.deleteActivity(activityId.toString());

      debugPrint('\n📡 BACKEND RESPONSE RECEIVED:');
      debugPrint('   Response type: ${response.runtimeType}');
      debugPrint('   Response value: $response');
      debugPrint('   Response == true: ${response == true}');
      debugPrint('   Response == false: ${response == false}');

      // Close loading
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (response == true) {
        debugPrint('\n✅ BACKEND CONFIRMED DELETION!');

        // Update local immediately
        debugPrint('\n🔄 UPDATING LOCAL STATE:');
        final idString = activityId.toString();
        
        if (mounted) {
          setState(() {
            final beforeRemove = _games.length;
            _games.removeWhere((g) {
              final gMongoId = (g['_id'] ?? '').toString();
              final gRegularId = (g['id'] ?? '').toString();
              final matches = gMongoId == idString || gRegularId == idString;
              
              if (matches) {
                debugPrint('   ✓ Removing: ${g['name']} (ID: ${g['_id'] ?? g['id']})');
              }
              return matches;
            });
            final afterRemove = _games.length;
            debugPrint('   Activities: $beforeRemove → $afterRemove');
          });
        }

        // Reload from server
        debugPrint('\n🔄 RELOADING FROM SERVER:');
        await _loadGames();

        debugPrint('\n✅ FINAL VERIFICATION:');
        final stillExists = _games.any((g) {
          final gMongoId = (g['_id'] ?? '').toString();
          final gRegularId = (g['id'] ?? '').toString();
          return gMongoId == idString || gRegularId == idString;
        });
        debugPrint('   Activity "$activityName" still exists: $stillExists');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text('✓ "$activityName" deleted successfully')),
                ],
              ),
              backgroundColor: Colors.green[600],
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        debugPrint('\n❌ BACKEND DID NOT CONFIRM DELETION!');
        debugPrint('   Response was: $response (not TRUE)');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Failed to delete "$activityName"')),
                ],
              ),
              backgroundColor: Colors.red[600],
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint('\n💥 EXCEPTION THROWN:');
      debugPrint('   Error: $e');
      debugPrint('   Type: ${e.runtimeType}');
      debugPrint('\n📋 Stack Trace:');
      debugPrint(stackTrace.toString());

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Error: $e')),
              ],
            ),
            backgroundColor: Colors.red[600],
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }

    debugPrint('\n╔════════════════════════════════════════════════════════════════════════════╗');
    debugPrint('║                    🏁 PROCESS COMPLETED                                    ║');
    debugPrint('╚════════════════════════════════════════════════════════════════════════════╝\n');
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final filteredGames = _getFilteredGames(_games);

    return Scaffold(
      body: SingleChildScrollView(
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Activities',
                              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                    color: const Color(0xFF1F2937),
                                  ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh),
                              onPressed: _loadGames,
                              tooltip: 'Refresh',
                            ),
                          ],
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
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.refresh),
                              onPressed: _loadGames,
                              tooltip: 'Refresh',
                            ),
                            const SizedBox(width: 8),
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
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (filteredGames.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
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
                          'No activities found',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create your first activity to get started!',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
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
    return _buildPlaceholder(140);
  }

  Widget _buildImageWidget(dynamic game, bool isMobile) {
    return _buildPlaceholder(null);
  }

  Widget _buildPlaceholder(double? height) {
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.grey[300],
      child: const Icon(
        Icons.image_not_supported,
        color: Colors.grey,
        size: 48,
      ),
    );
  }

  String? _extractImageUrl(dynamic game) {
    final mediaUrls = game['mediaUrls'];
    if (mediaUrls is List) {
      for (final media in mediaUrls) {
        if (media is Map) {
          final type = media['type']?.toString().toLowerCase();
          final candidateUrl = media['url']?.toString().trim();
          if (type == 'image' &&
              candidateUrl != null &&
              candidateUrl.isNotEmpty) {
            return candidateUrl;
          }
        }
      }
    }
    return null;
  }

  String _resolveImageUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return trimmed;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final baseUri = Uri.parse(ApiService.BASE_URL);
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return baseUri.resolve(normalizedPath).toString();
  }
}
