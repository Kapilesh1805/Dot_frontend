import 'package:flutter/foundation.dart';
import 'package:dot_app/features/dashboard/data/models/overdue_alert_model.dart';
import 'package:dot_app/features/dashboard/data/services/alert_service.dart';

class AlertProvider extends ChangeNotifier {
  final AlertService _alertService = AlertService();

  final List<OverdueAlertModel> _alerts = [];
  final List<Map<String, dynamic>> _childAlerts = [];
  bool _isLoading = false;
  String? _error;

  int _page = 1;
  int _limit = 10;
  int _total = 0;
  bool _hasMore = true;
  String _currentRole = '';

  List<OverdueAlertModel> get alerts => List.unmodifiable(_alerts);
  List<Map<String, dynamic>> get childAlerts => List.unmodifiable(_childAlerts);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get errorMessage => _error;
  int get page => _page;
  int get limit => _limit;
  int get total => _total;
  bool get hasMore => _hasMore;
  int get overdueCount => _alerts.length;
  int get childAlertCount => _childAlerts.length;

  void setRole(String role) {
    _currentRole = role.trim().toLowerCase();
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is int) {
      // Support both seconds and milliseconds epoch values.
      final isMilliseconds = value > 1000000000000;
      return DateTime.fromMillisecondsSinceEpoch(
        isMilliseconds ? value : value * 1000,
        isUtc: true,
      );
    }
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return parsed;
    final epoch = int.tryParse(raw);
    if (epoch == null) return null;
    final isMilliseconds = epoch > 1000000000000;
    return DateTime.fromMillisecondsSinceEpoch(
      isMilliseconds ? epoch : epoch * 1000,
      isUtc: true,
    );
  }

  String _normalizeStatus(Map assignment) {
    final raw = assignment['completionStatus'] ?? assignment['status'];
    if (raw == null) return '';
    return raw
        .toString()
        .trim()
        .toLowerCase()
        .replaceAll('_', '-');
  }

  String _extractActivityName(Map assignment) {
    final raw =
        assignment['activityName'] ??
        assignment['name'] ??
        (assignment['activity'] is Map
            ? (assignment['activity'] as Map)['name']
            : null);
    final value = raw?.toString().trim() ?? '';
    return value.isEmpty ? 'Activity' : value;
  }

  DateTime _extractTimestamp(Map assignment, DateTime fallbackNow) {
    return _parseDate(assignment['updatedAt']) ??
        _parseDate(assignment['createdAt']) ??
        _parseDate(assignment['assignedAt']) ??
        _parseDate(assignment['dueDate']) ??
        fallbackNow;
  }

  bool _isOverdue(Map assignment) {
    final status = _normalizeStatus(assignment);
    if (status != 'pending' && status != 'not-completed') return false;
    final dueDate = _parseDate(assignment['dueDate']);
    if (dueDate == null) return false;
    return dueDate.isBefore(DateTime.now());
  }

  bool _isNewAssignment(Map assignment) {
    final status = _normalizeStatus(assignment);
    if (status != 'pending') return false;
    final dueDate = _parseDate(assignment['dueDate']);
    if (dueDate == null) return false;
    return !dueDate.isBefore(DateTime.now());
  }

  Future<void> loadChildAlerts(List<Map<String, dynamic>> assignments) async {
    _error = null;
    _childAlerts.clear();

    final now = DateTime.now();
    final generated = <Map<String, dynamic>>[];

    for (final assignment in assignments) {
      final activityName = _extractActivityName(assignment);

      if (_isOverdue(assignment)) {
        generated.add({
          'type': 'overdue',
          'title': 'Overdue Activity',
          'message': 'Activity overdue: $activityName',
          'timestamp': _parseDate(assignment['dueDate']) ?? now,
          'activityName': activityName,
        });
        continue;
      }

      if (_isNewAssignment(assignment)) {
        generated.add({
          'type': 'new',
          'title': 'New Assignment',
          'message': 'You have a new activity assigned: $activityName',
          'timestamp': _extractTimestamp(assignment, now),
          'activityName': activityName,
        });
      }
    }

    generated.sort((a, b) {
      final aTime = a['timestamp'];
      final bTime = b['timestamp'];
      final aDate = aTime is DateTime ? aTime : now;
      final bDate = bTime is DateTime ? bTime : now;
      return bDate.compareTo(aDate);
    });

    _childAlerts.addAll(generated);
    notifyListeners();
  }

  Future<void> loadAlerts({bool refresh = false}) async {
    if (_isLoading) return;
    if (_currentRole.isEmpty) return;
    if (!refresh && !_hasMore) return;

    _isLoading = true;
    _error = null;

    if (refresh) {
      _alerts.clear();
      _page = 1;
      _hasMore = true;
    }

    notifyListeners();

    try {
      final response = _currentRole == 'therapist'
          ? await _alertService.fetchOverdueAlerts(
              page: _page,
              limit: _limit,
            )
          : await _alertService.fetchOverdueAlertsForRole(
              role: _currentRole,
              page: _page,
              limit: _limit,
            );

      final rawData = (response['data'] as List?) ?? const [];
      final items = rawData.whereType<OverdueAlertModel>().toList();

      if (refresh) {
        _alerts
          ..clear()
          ..addAll(items);
      } else {
        _alerts.addAll(items);
      }

      final total = response['total'];
      if (total is num) {
        _total = total.toInt();
      } else if (total is String) {
        _total = int.tryParse(total) ?? _alerts.length;
      } else {
        _total = _alerts.length;
      }

      _hasMore = _alerts.length < _total;
      if (items.isEmpty) {
        _hasMore = false;
      } else if (_hasMore) {
        _page += 1;
      }

      print('🔔 Alerts loaded: ${_alerts.length}');
    } catch (e) {
      _error = _cleanError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadInitial({required String role, int limit = 10}) async {
    _currentRole = role.trim().toLowerCase();
    _page = 1;
    _limit = limit;
    await loadAlerts(refresh: true);
  }

  Future<void> fetchOverdueAlerts() async {
    if (_currentRole.isEmpty) {
      _currentRole = 'therapist';
    }
    await loadAlerts(refresh: true);
  }

  Future<void> loadMore() async {
    await loadAlerts(refresh: false);
  }

  Future<void> refresh() async {
    if (_currentRole.isEmpty) return;
    await loadAlerts(refresh: true);
  }

  void clearUnsupportedRole() {
    _currentRole = '';
    _page = 1;
    _limit = 10;
    _total = 0;
    _hasMore = true;
    _error = null;
    _isLoading = false;
    _alerts.clear();
    _childAlerts.clear();
    notifyListeners();
  }
}
