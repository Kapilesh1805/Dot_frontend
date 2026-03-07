import 'package:flutter/foundation.dart';
import 'package:dot_app/features/dashboard/data/services/activity_service.dart';

class TherapistSubmissionsProvider extends ChangeNotifier {
  final ActivityService _activityService = ActivityService();

  final List<Map<String, dynamic>> _submissions = [];
  final Set<String> _approvingAssignmentIds = <String>{};
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get submissions => List.unmodifiable(_submissions);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool isApproving(String assignmentId) =>
      _approvingAssignmentIds.contains(assignmentId);

  Future<void> loadSubmissions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _activityService.fetchTherapistSubmissions();
      _submissions
        ..clear()
        ..addAll(
          response
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item)),
        );
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _submissions.clear();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> approveSubmission(String assignmentId) async {
    if (_approvingAssignmentIds.contains(assignmentId)) return false;

    _approvingAssignmentIds.add(assignmentId);
    _error = null;
    notifyListeners();

    try {
      final success = await _activityService.approveTherapistSubmission(
        assignmentId: assignmentId,
      );
      if (success) {
        _submissions.removeWhere(
          (item) => item['assignmentId']?.toString() == assignmentId,
        );
      }
      return success;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _approvingAssignmentIds.remove(assignmentId);
      notifyListeners();
    }
  }
}
