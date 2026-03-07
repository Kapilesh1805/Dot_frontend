int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

DateTime? _toDate(dynamic value) {
  if (value == null) return null;
  final raw = value.toString().trim();
  if (raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

class ReportStats {
  final int total;
  final int completed;
  final int inProgress;
  final int pending;
  final int completionRate;

  const ReportStats({
    required this.total,
    required this.completed,
    required this.inProgress,
    required this.pending,
    required this.completionRate,
  });

  const ReportStats.empty()
      : total = 0,
        completed = 0,
        inProgress = 0,
        pending = 0,
        completionRate = 0;

  factory ReportStats.fromJson(Map<String, dynamic> json) {
    return ReportStats(
      total: _toInt(json['total']),
      completed: _toInt(json['completed']),
      inProgress: _toInt(json['inProgress']),
      pending: _toInt(json['pending']),
      completionRate: _toInt(json['completionRate']),
    );
  }
}

class ChildReportSummary {
  final String childId;
  final String childName;
  final String? therapistId;
  final String therapistName;
  final ReportStats stats;
  final DateTime? lastActivityDate;

  const ChildReportSummary({
    required this.childId,
    required this.childName,
    required this.therapistId,
    required this.therapistName,
    required this.stats,
    required this.lastActivityDate,
  });

  factory ChildReportSummary.fromJson(Map<String, dynamic> json) {
    return ChildReportSummary(
      childId: (json['childId'] ?? '').toString(),
      childName: (json['childName'] ?? 'Unknown').toString(),
      therapistId: json['therapistId']?.toString(),
      therapistName: (json['therapistName'] ?? 'Not Assigned').toString(),
      stats: ReportStats.fromJson(
        Map<String, dynamic>.from((json['stats'] as Map?) ?? const <String, dynamic>{}),
      ),
      lastActivityDate: _toDate(json['lastActivityDate']),
    );
  }
}

class ChildReportActivity {
  final String assignmentId;
  final String? activityId;
  final String activityName;
  final String description;
  final String completionStatus;
  final int? score;
  final DateTime? dueDate;
  final DateTime? startedDate;
  final DateTime? completedDate;
  final bool videoSubmitted;

  const ChildReportActivity({
    required this.assignmentId,
    required this.activityId,
    required this.activityName,
    required this.description,
    required this.completionStatus,
    required this.score,
    required this.dueDate,
    required this.startedDate,
    required this.completedDate,
    required this.videoSubmitted,
  });

  factory ChildReportActivity.fromJson(Map<String, dynamic> json) {
    return ChildReportActivity(
      assignmentId: (json['assignmentId'] ?? '').toString(),
      activityId: json['activityId']?.toString(),
      activityName: (json['activityName'] ?? 'Unknown Activity').toString(),
      description: (json['description'] ?? '').toString(),
      completionStatus: (json['completionStatus'] ?? 'pending').toString(),
      score: json['score'] == null ? null : _toInt(json['score']),
      dueDate: _toDate(json['dueDate']),
      startedDate: _toDate(json['startedDate']),
      completedDate: _toDate(json['completedDate']),
      videoSubmitted: json['videoSubmitted'] == true,
    );
  }
}

class ChildReportDetail {
  final String childId;
  final String childName;
  final String childEmail;
  final String? therapistId;
  final String therapistName;
  final String? therapistEmail;
  final ReportStats stats;
  final DateTime? lastActivityDate;
  final List<ChildReportActivity> activities;

  const ChildReportDetail({
    required this.childId,
    required this.childName,
    required this.childEmail,
    required this.therapistId,
    required this.therapistName,
    required this.therapistEmail,
    required this.stats,
    required this.lastActivityDate,
    required this.activities,
  });

  factory ChildReportDetail.fromJson(Map<String, dynamic> json) {
    final rawActivities = (json['activities'] as List?) ?? const [];
    return ChildReportDetail(
      childId: (json['childId'] ?? '').toString(),
      childName: (json['childName'] ?? 'Unknown').toString(),
      childEmail: (json['childEmail'] ?? '').toString(),
      therapistId: json['therapistId']?.toString(),
      therapistName: (json['therapistName'] ?? 'Not Assigned').toString(),
      therapistEmail: json['therapistEmail']?.toString(),
      stats: ReportStats.fromJson(
        Map<String, dynamic>.from((json['stats'] as Map?) ?? const <String, dynamic>{}),
      ),
      lastActivityDate: _toDate(json['lastActivityDate']),
      activities: rawActivities
          .whereType<Map>()
          .map((item) => ChildReportActivity.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}
