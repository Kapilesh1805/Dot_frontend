import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/data/providers/auth_provider.dart';
import '../../../dashboard/data/providers/therapist_child_provider.dart';
import 'package:dot_app/features/dashboard/data/services/activity_service.dart';
import 'package:dot_app/features/dashboard/data/models/activity_model.dart';
import 'package:dot_app/shared/services/api_service.dart';
import '../widgets/add_activity_dialog.dart';
import 'package:dot_app/shared/widgets/video_preview.dart';
import 'package:dot_app/core/utils/activity_status.dart';
import 'dart:typed_data';
import 'package:intl/intl.dart';

class DashboardChildActivity extends StatefulWidget {
  final bool showAddButton;
  final VoidCallback? onAddActivity;

  const DashboardChildActivity(
      {super.key, this.showAddButton = false, this.onAddActivity});

  @override
  State<DashboardChildActivity> createState() => _DashboardChildActivityState();
}

class _DashboardChildActivityState extends State<DashboardChildActivity> {
  String _searchQuery = '';
  final ScrollController _activityScrollController = ScrollController();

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

  List<ActivityModel> activities = [];
  bool _loadingActivities = true;

  // Helper: Convert various possible types (String, Map, List) to a readable string
  String _toDisplayString(dynamic v) {
    if (v == null) return '';
    if (v is String) return v;
    if (v is Map) {
      // Common keys used by backend payloads
      return (v['description'] ??
              v['desc'] ??
              v['text'] ??
              v['name'] ??
              v['url'] ??
              v.toString())
          .toString();
    }
    if (v is List) return v.map((e) => _toDisplayString(e)).join(', ');
    return v.toString();
  }

  List<String> _toStringList(dynamic value) {
    if (value == null) return const <String>[];
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? const <String>[] : <String>[trimmed];
    }
    if (value is List) {
      return value
          .map((item) => _toDisplayString(item).trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    final parsed = _toDisplayString(value).trim();
    return parsed.isEmpty ? const <String>[] : <String>[parsed];
  }

  String _getDueDateDisplay(ActivityModel activity) {
    print('UI dueDate final: ${activity.dueDate}');
    final raw = activity.dueDate;
    if (raw == null) return 'N/A';
    return DateFormat('dd MMM yyyy').format(raw.toLocal());
  }

  String buildImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';

    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final base = ApiService.BASE_URL.trim();
    if (base.isEmpty) return '';

    final normalizedBase =
        base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$normalizedBase$normalizedPath';
  }

  String _extractActivityImagePath(ActivityModel activity) {
    final directCandidates = <dynamic>[
      activity['image'],
      activity['imageUrl'],
      activity['mediaUrl'],
    ];

    for (final candidate in directCandidates) {
      final value = candidate?.toString().trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }

    final mediaUrls = activity['mediaUrls'];
    if (mediaUrls is List) {
      for (final media in mediaUrls) {
        if (media is Map) {
          final type = media['type']?.toString().toLowerCase();
          final value = (media['url'] ?? media['path'])?.toString().trim();
          if (value != null &&
              value.isNotEmpty &&
              (type == null || type.isEmpty || type == 'image')) {
            return value;
          }
        } else if (media is String) {
          final value = media.trim();
          if (value.isNotEmpty) return value;
        }
      }
    }

    return '';
  }

  Future<void> _handleAddActivity() async {
    // Get current activities list from provider BEFORE showing dialog
    final provider =
        Provider.of<TherapistChildProvider>(context, listen: false);
    final currentActivities = provider.activities;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final roleStr = auth.userRole?.backendValue ?? auth.userRole?.toString();

    // Show dialog and await result
    final newActivity = await AddActivityDialog.show(
      context: context,
      currentActivities: currentActivities,
      onCreatedRefresh: () async {
        await provider.loadActivitiesFromServer(role: roleStr);
        await _loadChildActivities();
      },
    );

    // Dialog has fully closed - safe to update UI
    if (newActivity != null && mounted) {
      final activityName = newActivity['name'] ?? 'Activity';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadChildActivities());
  }

  @override
  void dispose() {
    _activityScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadChildActivities() async {
    setState(() => _loadingActivities = true);
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final role = auth.userRole;
      final roleStr = role?.backendValue ?? role?.toString();
      final fetchRole = widget.showAddButton ? roleStr : 'child';
      debugPrint('DashboardChildActivity fetch role: $fetchRole');
      final mapped =
          await ActivityService().fetchActivityModels(role: fetchRole);
      if (mounted) setState(() => activities = mapped);
    } catch (e) {
      debugPrint('Error loading child activities: $e');
      if (mounted) setState(() => activities = []);
    } finally {
      if (mounted) setState(() => _loadingActivities = false);
    }
  }

  List<ActivityModel> _getFilteredActivities() {
    // Use only backend-fetched activities (assignments for this child)
    final allActivities = List<ActivityModel>.from(activities);

    if (_searchQuery.isEmpty) return allActivities;

    final q = _searchQuery.toLowerCase();
    return allActivities.where((activity) {
      final name = activity.title.toLowerCase();
      final category = (activity['category'] ?? '').toString().toLowerCase();
      return name.contains(q) || category.contains(q);
    }).toList();
  }

  void _showActivityDetails(ActivityModel activity) {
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

  Widget _buildActivityDetailsSheet(ActivityModel activity) {
    const textColor = Colors.black;
    final subtextColor = Colors.grey[600];
    final detailImageUrl = buildImageUrl(_extractActivityImagePath(activity));
    bool isDeleting = false;
    final roleStr = (context.read<AuthProvider>().userRole?.backendValue ?? '')
        .toLowerCase()
        .trim();
    final canDelete = roleStr.contains('therapist');
    final isChildRole = roleStr.contains('child');
    final rawStatus =
        (activity['completionStatus'] ?? activity['status'])?.toString();
    final normalizedStatus = normalizeActivityStatus(rawStatus);
    final shouldShowSubmitButton = isChildRole &&
        (normalizedStatus == ActivityStatus.pending ||
            normalizedStatus == ActivityStatus.notCompleted);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => RawScrollbar(
        controller: scrollController,
        thumbVisibility: true,
        trackVisibility: true,
        minThumbLength: 40,
        thumbColor: Colors.grey.shade600,
        trackColor: Colors.grey.shade300.withValues(alpha: 0.5),
        trackBorderColor: Colors.transparent,
        thickness: 8,
        radius: const Radius.circular(8),
        child: SingleChildScrollView(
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
                  child: detailImageUrl.isEmpty
                      ? Text(
                          activity['emoji'] ?? 'â­',
                          style: const TextStyle(fontSize: 64),
                          textAlign: TextAlign.center,
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 220,
                            width: double.infinity,
                            child: Image.network(
                              detailImageUrl,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                    child: CircularProgressIndicator());
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child:
                                      Icon(Icons.image_not_supported, size: 50),
                                );
                              },
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 16),

                // Activity Info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildInfoCard(
                        'Difficulty', activity['difficulty'] ?? 'medium'),
                    _buildInfoCard('Due Date', _getDueDateDisplay(activity)),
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
                            if (mediaBytes != null &&
                                (mediaBytes is List ||
                                    mediaBytes is Uint8List)) {
                              if (activity['mediaType'] == 'image') {
                                return Image.memory(
                                  mediaBytes is Uint8List
                                      ? mediaBytes
                                      : Uint8List.fromList(mediaBytes),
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
                                        style:
                                            const TextStyle(color: Colors.grey),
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
                  'MATERIALS NEEDED',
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
                          const Text('â€¢ ', style: TextStyle(fontSize: 14)),
                          Expanded(
                            child: Text(
                              _toDisplayString(
                                  activity['materialsNeeded'][index]),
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
                  ' STEPS',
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
                              _toDisplayString(activity['steps'][index]),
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
                  ' HOW CAN WE USE IT?',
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
                              _toDisplayString(
                                  activity['howCanWeUseIt'][index]),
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
                  ' ASSISTANCE/MODIFICATION',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    final assistanceItems = _toStringList(
                      activity['assistanceModification'] ??
                          activity['assistance_modification'] ??
                          activity['assistance'],
                    );

                    if (assistanceItems.isEmpty) {
                      return Text(
                        'No assistance notes provided',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(
                        assistanceItems.length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('- ', style: TextStyle(fontSize: 14)),
                              Expanded(
                                child: Text(
                                  assistanceItems[index],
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
                    );
                  },
                ),
                const SizedBox(height: 24),

                // VIDEO PREVIEW (if uploaded)
                if (activity['completionVideoUrl'] != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Uploaded Video',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                  ),
                  const SizedBox(height: 8),
                  // Use embedded video preview widget
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 220,
                      child: Builder(builder: (context) {
                        try {
                          final url = activity['completionVideoUrl'] as String;
                          return Column(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: VideoPreview(url: url, height: 200),
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                      'Uploaded by: ${activity['uploadedBy'] ?? 'You'}',
                                      style:
                                          TextStyle(color: Colors.grey[800])),
                                  Text(
                                      activity['completedDate'] != null
                                          ? activity['completedDate']
                                              .toString()
                                              .split('T')
                                              .first
                                          : '',
                                      style: TextStyle(color: Colors.grey[500]))
                                ],
                              )
                            ],
                          );
                        } catch (e) {
                          return Center(
                              child: Text('Unable to load video preview',
                                  style: TextStyle(color: Colors.grey[600])));
                        }
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                if (shouldShowSubmitButton) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final assignmentId =
                            activity['assignmentId'] ?? activity['id'];
                        if (!_isValidAssignmentId(assignmentId)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'This activity is not assigned on the server.'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }

                        _submitVideoLinkDialog(
                          assignmentId: assignmentId.toString(),
                        );
                      },
                      icon: const Icon(Icons.link, size: 20),
                      label: const Text(
                        'Submit Video Link',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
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
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Dummy submit for child flow: close details sheet and return to activity page.
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.check_circle, size: 20),
                      label: const Text(
                        'Submit',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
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
                ],

                if (!isChildRole) ...[
                  // Mark Complete Button (legacy non-child flow only)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _markComplete(activity),
                      icon: const Icon(Icons.check_circle, size: 20),
                      label: const Text(
                        'Mark as Complete',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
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
                  if (canDelete) ...[
                    const SizedBox(height: 12),
                    StatefulBuilder(
                      builder: (buttonContext, setDeleteState) {
                        return SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: isDeleting
                                ? null
                                : () async {
                                    final shouldDelete = await showDialog<bool>(
                                      context: buttonContext,
                                      builder: (dialogContext) => AlertDialog(
                                        title: const Text('Delete Activity?'),
                                        content: const Text(
                                            'This action cannot be undone.'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(
                                                dialogContext, false),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () => Navigator.pop(
                                                dialogContext, true),
                                            child: const Text(
                                              'Delete',
                                              style:
                                                  TextStyle(color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (shouldDelete != true) return;

                                    final activityId =
                                        (activity['activityId'] ??
                                                activity['id'] ??
                                                activity.id)
                                            .toString()
                                            .trim();
                                    if (activityId.isEmpty) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Unable to delete activity: missing activity ID'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                      return;
                                    }

                                    setDeleteState(() => isDeleting = true);
                                    try {
                                      final success = await _activityService
                                          .deleteActivity(activityId);

                                      if (!mounted) return;

                                      if (success) {
                                        if (Navigator.of(buttonContext)
                                            .canPop()) {
                                          Navigator.of(buttonContext).pop();
                                        }
                                        await _loadChildActivities();
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Activity deleted successfully'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                        return;
                                      }

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            _activityService
                                                        .lastDeleteStatusCode ==
                                                    403
                                                ? 'You don’t have permission to delete this activity.'
                                                : 'Failed to delete activity',
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Error deleting activity: $e'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }

                                    if (buttonContext.mounted) {
                                      setDeleteState(() => isDeleting = false);
                                    }
                                  },
                            icon: isDeleting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : const Icon(Icons.delete_outline, size: 20),
                            label: Text(
                              isDeleting ? 'Deleting...' : 'Delete Activity',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD32F2F),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: const Color(0xFFE57373),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 20),
                ],
              ],
            ),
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
                    if (_loadingActivities) {
                      return const Center(child: CircularProgressIndicator());
                    }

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
                        : RawScrollbar(
                            controller: _activityScrollController,
                            thumbVisibility: true,
                            trackVisibility: true,
                            minThumbLength: 40,
                            thumbColor: Colors.grey.shade600,
                            trackColor:
                                Colors.grey.shade300.withValues(alpha: 0.5),
                            trackBorderColor: Colors.transparent,
                            thickness: 8,
                            radius: const Radius.circular(8),
                            child: GridView.builder(
                              controller: _activityScrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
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
                            ),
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

  Widget _buildActivityCard(ActivityModel activity) {
    const cardColor = Colors.white;
    final borderColor = Colors.grey[300];
    const textColor = Colors.black;
    final imageUrl = buildImageUrl(_extractActivityImagePath(activity));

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
            // Activity Media Header (Network Image with safe fallback)
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: imageUrl.isEmpty
                  ? const Center(
                      child: Icon(Icons.image_not_supported, size: 50))
                  : ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: Image.network(
                        imageUrl,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                              child: CircularProgressIndicator());
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                              child: Icon(Icons.image_not_supported, size: 50));
                        },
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
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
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
  final _activityService = ActivityService();

  // Validate assignment id looks like a Mongo ObjectId before calling protected endpoints
  bool _isValidAssignmentId(dynamic id) {
    if (id == null) return false;
    final s = id.toString();
    return RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(s);
  }

  Future<void> _submitVideoLinkDialog({
    required String assignmentId,
  }) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var isSubmitting = false;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Submit Video Link'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                hintText: 'https://example.com/video',
                labelText: 'Video URL',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Video URL is required';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  isSubmitting ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (formKey.currentState?.validate() != true) return;

                      final url = controller.text.trim();
                      setDialogState(() => isSubmitting = true);
                      try {
                        final success =
                            await _activityService.submitChildActivity(
                          assignmentId: assignmentId,
                          videoUrl: url,
                        );

                        if (!mounted) return;

                        if (success) {
                          await _loadChildActivities();
                          Navigator.pop(dialogContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Video link submitted successfully'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } else {
                          setDialogState(() => isSubmitting = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Failed to submit video link'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          setDialogState(() => isSubmitting = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to submit video link: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              child: isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  // Updated Mark Complete to call submit endpoint if we already have an uploaded URL
  Future<void> _markComplete(ActivityModel activity) async {
    final assignmentId = activity['assignmentId'] ?? activity['id'];
    if (!_isValidAssignmentId(assignmentId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Cannot mark complete: activity is not assigned on server.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final url = (activity['completionVideoUrl'] ?? '').toString().trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please submit a video link first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Rely on backend to validate presence of a video and mark complete
    final success = await _activityService.submitChildActivity(
      assignmentId: assignmentId,
      videoUrl: url,
    );

    if (success) {
      if (mounted) {
        // Refresh activities so UI reflects backend state
        await _loadChildActivities();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Activity marked as complete!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to mark activity complete'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // TODO: Implement backend API integration
  Future<void> fetchChildActivities() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final role = auth.userRole;
      final roleStr = role?.backendValue ?? role?.toString();
      final fetchRole = widget.showAddButton ? roleStr : 'child';
      debugPrint('fetchChildActivities role: $fetchRole');
      final mapped =
          await ActivityService().fetchActivityModels(role: fetchRole);
      setState(() {
        activities = mapped;
      });
    } catch (e) {
      debugPrint('Error fetching activities: $e');
    }
  }
}
