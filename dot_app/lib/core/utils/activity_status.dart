class ActivityStatus {
  static const String pending = 'pending';
  static const String inProgress = 'in-progress';
  static const String submitted = 'submitted';
  static const String completed = 'completed';
  static const String notCompleted = 'not-completed';

  static const Set<String> values = {
    pending,
    inProgress,
    submitted,
    completed,
    notCompleted,
  };
}

String normalizeActivityStatus(String? raw) {
  if (raw == null) return ActivityStatus.pending;

  final normalized = raw
      .trim()
      .toLowerCase()
      .replaceAll('_', '-')
      .replaceAll(RegExp(r'\s+'), '-');

  if (normalized.isEmpty) return ActivityStatus.pending;
  if (ActivityStatus.values.contains(normalized)) return normalized;

  return ActivityStatus.pending;
}
