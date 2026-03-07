class DashboardSummaryModel {
  final DashboardSummaryStats stats;
  final List<DashboardRecentActivity> recentActivities;

  const DashboardSummaryModel({
    required this.stats,
    required this.recentActivities,
  });

  const DashboardSummaryModel.empty()
      : stats = const DashboardSummaryStats.empty(),
        recentActivities = const [];

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawRecent = (json['recentActivities'] as List?) ?? const [];
    return DashboardSummaryModel(
      stats: DashboardSummaryStats.fromJson(
        Map<String, dynamic>.from((json['stats'] as Map?) ?? const <String, dynamic>{}),
      ),
      recentActivities: rawRecent
          .whereType<Map>()
          .map((item) => DashboardRecentActivity.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}

class DashboardSummaryStats {
  final int totalTherapists;
  final int totalChildren;
  final int activePrograms;
  final int pendingPrograms;

  const DashboardSummaryStats({
    required this.totalTherapists,
    required this.totalChildren,
    required this.activePrograms,
    required this.pendingPrograms,
  });

  const DashboardSummaryStats.empty()
      : totalTherapists = 0,
        totalChildren = 0,
        activePrograms = 0,
        pendingPrograms = 0;

  factory DashboardSummaryStats.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryStats(
      totalTherapists: _toInt(json['totalTherapists']),
      totalChildren: _toInt(json['totalChildren']),
      activePrograms: _toInt(json['activePrograms']),
      pendingPrograms: _toInt(json['pendingPrograms']),
    );
  }
}

class DashboardRecentActivity {
  final String type;
  final String message;
  final DateTime? timestamp;

  const DashboardRecentActivity({
    required this.type,
    required this.message,
    required this.timestamp,
  });

  factory DashboardRecentActivity.fromJson(Map<String, dynamic> json) {
    return DashboardRecentActivity(
      type: (json['type'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      timestamp: _toDate(json['timestamp']),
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
