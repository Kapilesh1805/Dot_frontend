import 'package:flutter/foundation.dart';
import 'dart:io' show File;
import 'package:dot_app/features/dashboard/data/models/activity_model.dart';
import 'package:dot_app/features/dashboard/data/models/child_alert_model.dart';
import 'package:dot_app/features/dashboard/data/services/activity_service.dart';

class ChildActivityProvider with ChangeNotifier {
  final ActivityService _activityService = ActivityService();

  List<ActivityModel> _activities = [];
  bool _isLoading = false;
  bool _hasLoadedOnce = false;
  String? _error;
  final Set<String> _uploadingAssignmentIds = <String>{};

  List<ActivityModel> get activities => List.unmodifiable(_activities);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool isUploadingAssignment(String assignmentId) =>
      _uploadingAssignmentIds.contains(assignmentId);

  List<ChildAlertModel> get derivedAlerts {
    final now = DateTime.now();
    final alerts = <ChildAlertModel>[];
    final dedupe = <String>{};

    for (final activity in _activities) {
      final baseId = activity.id.isNotEmpty
          ? activity.id
          : '${activity.title}:${activity.dueDate?.millisecondsSinceEpoch ?? 0}:${activity.createdAt?.millisecondsSinceEpoch ?? 0}';

      if (_isOverdue(activity, now)) {
        final alertId = 'overdue:$baseId';
        if (dedupe.add(alertId)) {
          alerts.add(
            ChildAlertModel(
              id: alertId,
              title: 'Activity Overdue',
              message: '${activity.title} is overdue',
              timestamp: activity.dueDate ?? activity.createdAt ?? now,
              type: ChildAlertType.overdue,
            ),
          );
        }
        continue;
      }

      if (_isNewAssignment(activity, now)) {
        final alertId = 'new:$baseId';
        if (dedupe.add(alertId)) {
          alerts.add(
            ChildAlertModel(
              id: alertId,
              title: 'New Activity Assigned',
              message: 'You have a new activity: ${activity.title}',
              timestamp: activity.createdAt ?? activity.dueDate ?? now,
              type: ChildAlertType.newAssignment,
            ),
          );
        }
      }
    }

    alerts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return alerts;
  }

  bool _isOverdue(ActivityModel activity, DateTime now) {
    if (activity.dueDate == null) return false;
    if (activity.status != 'pending' && activity.status != 'not-completed') {
      return false;
    }
    return activity.dueDate!.isBefore(now);
  }

  bool _isNewAssignment(ActivityModel activity, DateTime now) {
    if (activity.status != 'pending') return false;
    if (activity.dueDate == null) return true;
    return !activity.dueDate!.isBefore(now);
  }

  Future<void> loadChildActivities({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoadedOnce && !forceRefresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final mappedActivities = await _activityService.fetchActivityModels(
        role: 'child',
      );
      for (final activity in mappedActivities) {
        debugPrint('Provider mapped activity dueDate: ${activity.dueDate}');
      }
      _activities = mappedActivities;
      _hasLoadedOnce = true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _activities = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadChildActivities(forceRefresh: true);
  }

  Future<bool> uploadActivityVideo({
    required String assignmentId,
    required File videoFile,
  }) async {
    if (_uploadingAssignmentIds.contains(assignmentId)) return false;

    _error = null;
    _uploadingAssignmentIds.add(assignmentId);
    notifyListeners();

    try {
      final success = await _activityService.uploadActivityVideo(
        assignmentId: assignmentId,
        videoFile: videoFile,
      );

      if (!success) return false;

      final index = _activities.indexWhere((item) => item.id == assignmentId);
      if (index != -1) {
        final current = _activities[index];
        _activities[index] = ActivityModel(
          id: current.id,
          title: current.title,
          status: 'submitted',
          dueDate: current.dueDate,
          durationMinutes: current.durationMinutes,
          createdAt: current.createdAt,
          assistanceModification: current.assistanceModification,
          rawData: Map<String, dynamic>.from(current.rawData)
            ..['completionStatus'] = 'submitted'
            ..['status'] = 'submitted',
        );
      }

      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _uploadingAssignmentIds.remove(assignmentId);
      notifyListeners();
    }
  }
}
