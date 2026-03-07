enum ChildAlertType {
  newAssignment,
  overdue,
}

class ChildAlertModel {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final ChildAlertType type;

  const ChildAlertModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
  });
}
