import 'dart:math';

import 'package:dot_app/features/cognitive_games/numbers/models/number_models.dart';
import 'package:dot_app/features/cognitive_games/shared/models/game_session_result.dart';
import 'package:dot_app/features/cognitive_games/shared/services/game_tracking_service.dart';
import 'package:flutter/material.dart';

class NumberGameService {
  static const String _gameKey = 'number_game';
  static const int _defaultQuestionCount = 9;

  final GameTrackingService _trackingService = GameTrackingService();

  final List<_ObjectTheme> _objectThemes = const [
    _ObjectTheme(name: 'Stars', icon: Icons.star_rounded, color: Color(0xFFF59E0B)),
    _ObjectTheme(name: 'Apples', icon: Icons.emoji_nature_rounded, color: Color(0xFFEF4444)),
    _ObjectTheme(name: 'Balloons', icon: Icons.celebration_rounded, color: Color(0xFF8B5CF6)),
    _ObjectTheme(name: 'Bugs', icon: Icons.bug_report_rounded, color: Color(0xFF10B981)),
    _ObjectTheme(name: 'Cars', icon: Icons.directions_car_filled, color: Color(0xFF3B82F6)),
  ];

  List<NumberQuestion> buildQuestions(NumberLevel level) {
    final random = Random(_dailySeed + level.index * 409);
    final questions = <NumberQuestion>[];

    for (int i = 0; i < _defaultQuestionCount; i++) {
      final theme = _objectThemes[random.nextInt(_objectThemes.length)];
      final target = random.nextInt(level.maxNumber) + 1;
      final mode = i.isEven ? NumberGameMode.countObjects : NumberGameMode.tapNumber;
      final options = _generateOptions(
        target: target,
        maxNumber: level.maxNumber,
        random: random,
      );

      questions.add(
        NumberQuestion(
          mode: mode,
          targetNumber: target,
          objectName: theme.name,
          objectIcon: theme.icon,
          objectColor: theme.color,
          options: options,
        ),
      );
    }

    return questions;
  }

  Future<void> saveProgress(NumberProgressState state) async {
    await _trackingService.saveProgress(_gameKey, state.toMap());
  }

  Future<NumberProgressState?> loadProgress() async {
    final progress = await _trackingService.loadProgress(_gameKey);
    if (progress == null) return null;
    return NumberProgressState.fromMap(progress);
  }

  Future<void> clearProgress() async {
    await _trackingService.clearProgress(_gameKey);
  }

  Future<void> flushPendingTracking() async {
    await _trackingService.flushPendingSessions();
  }

  Future<bool> submitSession({
    required String childId,
    required NumberLevel level,
    required int attempts,
    required int correctAnswers,
    required int timeTakenSeconds,
  }) async {
    final result = GameSessionResult(
      childId: childId,
      activityType: 'numbers',
      level: level.indexValue,
      attempts: attempts,
      correctAnswers: correctAnswers,
      timeTakenSeconds: timeTakenSeconds,
      timestamp: DateTime.now(),
    );
    return _trackingService.submitSession(result);
  }

  List<int> _generateOptions({
    required int target,
    required int maxNumber,
    required Random random,
  }) {
    final options = <int>{target};
    final candidatePool = <int>[];

    for (int offset = -3; offset <= 3; offset++) {
      final value = target + offset;
      if (value >= 1 && value <= maxNumber && value != target) {
        candidatePool.add(value);
      }
    }

    while (options.length < 3 && candidatePool.isNotEmpty) {
      final pickIndex = random.nextInt(candidatePool.length);
      options.add(candidatePool.removeAt(pickIndex));
    }

    while (options.length < 3) {
      options.add(random.nextInt(maxNumber) + 1);
    }

    final output = options.toList()..shuffle(random);
    return output;
  }

  int get _dailySeed {
    final now = DateTime.now();
    final yearStart = DateTime(now.year, 1, 1);
    return now.difference(yearStart).inDays + (now.year * 1000);
  }
}

class _ObjectTheme {
  final String name;
  final IconData icon;
  final Color color;

  const _ObjectTheme({
    required this.name,
    required this.icon,
    required this.color,
  });
}
