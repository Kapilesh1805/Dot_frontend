class OverdueAlertModel {
  final String assignmentId;
  final String childId;
  final String childName;
  final String activityId;
  final String activityName;
  final String therapistId;
  final String therapistName;
  final DateTime? dueDate;
  final int daysOverdue;
  final String completionStatus;

  const OverdueAlertModel({
    required this.assignmentId,
    required this.childId,
    required this.childName,
    required this.activityId,
    required this.activityName,
    required this.therapistId,
    required this.therapistName,
    required this.dueDate,
    required this.daysOverdue,
    required this.completionStatus,
  });

  factory OverdueAlertModel.fromJson(Map<String, dynamic> json) {
    return OverdueAlertModel(
      assignmentId: (json['assignmentId'] ?? '').toString(),
      childId: (json['childId'] ?? '').toString(),
      childName: (json['childName'] ?? 'Unknown Child').toString(),
      activityId: (json['activityId'] ?? '').toString(),
      activityName: (json['activityName'] ?? 'Unknown Activity').toString(),
      therapistId: (json['therapistId'] ?? '').toString(),
      therapistName: (json['therapistName'] ?? 'Not Assigned').toString(),
      dueDate: _toDate(json['dueDate']),
      daysOverdue: _toInt(json['daysOverdue']),
      completionStatus: (json['completionStatus'] ?? 'pending').toString(),
    );
  }
}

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
