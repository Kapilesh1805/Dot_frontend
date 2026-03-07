class ActivityModel {
  final String id;
  final String title;
  final String status;
  final DateTime? dueDate;
  final int? durationMinutes;
  final String? assistanceModification;
  final DateTime? createdAt;
  final Map<String, dynamic> rawData;

  ActivityModel({
    required this.id,
    required this.title,
    required this.status,
    required this.dueDate,
    this.durationMinutes,
    this.assistanceModification,
    required this.createdAt,
    required this.rawData,
  });

  dynamic operator [](String key) => rawData[key];

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    final activityMap = json['activity'] is Map
        ? Map<String, dynamic>.from(json['activity'] as Map)
        : null;
    final dueDate = _readDate(
          json,
          ['dueDate', 'due_date'],
        ) ??
        _readDate(activityMap, ['dueDate', 'due_date']);
    print('Parsed activity dueDate: $dueDate');

    return ActivityModel(
      id: _readString(
            json,
            ['assignmentId', '_id', 'id', 'activityId'],
          ) ??
          '',
      title: _readString(
            json,
            ['title', 'name', 'activityName'],
          ) ??
          _readString(activityMap, ['title', 'name', 'activityName']) ??
          'Activity',
      status: _normalizeStatus(
        _readString(json, ['status', 'completionStatus', 'completion_status']) ??
            _readString(activityMap, ['status', 'completionStatus', 'completion_status']) ??
            '',
      ),
      dueDate: dueDate,
      durationMinutes: _readInt(
            json,
            ['durationMinutes'],
          ) ??
          _readInt(activityMap, ['durationMinutes']),
      assistanceModification: _readString(
            json,
            ['assistanceModification', 'assistance_modification', 'assistance'],
          ) ??
          _readString(
            activityMap,
            ['assistanceModification', 'assistance_modification', 'assistance'],
          ),
      createdAt: _readDate(
            json,
            ['createdAt', 'assignedAt', 'updatedAt'],
          ) ??
          _readDate(activityMap, ['createdAt', 'assignedAt', 'updatedAt']),
      rawData: Map<String, dynamic>.from(json),
    );
  }
}

String _normalizeStatus(String value) {
  final normalized = value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\s_]+'), '-');

  if (normalized.isEmpty) return 'pending';

  switch (normalized) {
    case 'pending':
      return 'pending';
    case 'completed':
    case 'complete':
    case 'submitted':
      return 'completed';
    case 'not-completed':
    case 'notcompleted':
      return 'not-completed';
    case 'in-progress':
    case 'inprogress':
      return 'not-completed';
    default:
      return 'pending';
  }
}

String? _readString(Map<String, dynamic>? map, List<String> keys) {
  if (map == null) return null;
  for (final key in keys) {
    final value = map[key];
    if (value == null) continue;
    final parsed = value.toString().trim();
    if (parsed.isNotEmpty) return parsed;
  }
  return null;
}

DateTime? _readDate(Map<String, dynamic>? map, List<String> keys) {
  if (map == null) return null;
  for (final key in keys) {
    final parsed = _parseDate(map[key]);
    if (parsed != null) return parsed;
  }
  return null;
}

int? _readInt(Map<String, dynamic>? map, List<String> keys) {
  if (map == null) return null;
  for (final key in keys) {
    final parsed = _parseInt(map[key]);
    if (parsed != null) return parsed;
  }
  return null;
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is int) {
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

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();

  final raw = value.toString().trim();
  if (raw.isEmpty) return null;
  return int.tryParse(raw);
}
