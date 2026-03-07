class GameSessionResult {
  final String childId;
  final String activityType;
  final int level;
  final int attempts;
  final int correctAnswers;
  final int timeTakenSeconds;
  final DateTime timestamp;

  const GameSessionResult({
    required this.childId,
    required this.activityType,
    required this.level,
    required this.attempts,
    required this.correctAnswers,
    required this.timeTakenSeconds,
    required this.timestamp,
  });

  double get accuracyPercent {
    if (attempts <= 0) return 0;
    return (correctAnswers / attempts) * 100;
  }

  int get score {
    if (attempts <= 0) return 0;
    final raw = ((correctAnswers / attempts) * 100).round();
    return raw.clamp(0, 100);
  }

  Map<String, dynamic> toTrackingPayload() {
    return <String, dynamic>{
      // Required tracking payload.
      'child_id': childId,
      'activity_type': activityType,
      'level': level,
      'attempts': attempts,
      'correct_answers': correctAnswers,
      'time_taken': timeTakenSeconds,
      'timestamp': timestamp.toIso8601String(),
      // Compatibility payload for existing backend score endpoint.
      'childId': childId,
      'gameType': activityType,
      'score': score,
      'accuracy': accuracyPercent,
      'timeSpent': timeTakenSeconds,
      'correctAnswers': correctAnswers,
    };
  }
}
