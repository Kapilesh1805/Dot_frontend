import 'dart:math';

import 'package:dot_app/features/cognitive_games/alphabets/models/alphabet_models.dart';
import 'package:dot_app/features/cognitive_games/shared/models/game_session_result.dart';
import 'package:dot_app/features/cognitive_games/shared/services/game_tracking_service.dart';
import 'package:flutter/material.dart';

class AlphabetGameService {
  static const String _gameKey = 'alphabet_game';
  static const int _defaultQuestionCount = 8;

  final GameTrackingService _trackingService = GameTrackingService();

  final List<_LetterObject> _objects = const [
    _LetterObject(letter: 'A', label: 'Airplane', icon: Icons.flight, color: Color(0xFF3B82F6)),
    _LetterObject(letter: 'B', label: 'Ball', icon: Icons.sports_soccer, color: Color(0xFF10B981)),
    _LetterObject(letter: 'C', label: 'Car', icon: Icons.directions_car_filled, color: Color(0xFFF97316)),
    _LetterObject(letter: 'D', label: 'Dog', icon: Icons.pets, color: Color(0xFFEF4444)),
    _LetterObject(letter: 'E', label: 'Egg', icon: Icons.egg_alt, color: Color(0xFFFACC15)),
    _LetterObject(letter: 'F', label: 'Fish', icon: Icons.set_meal, color: Color(0xFF06B6D4)),
    _LetterObject(letter: 'G', label: 'Gift', icon: Icons.card_giftcard, color: Color(0xFF8B5CF6)),
    _LetterObject(letter: 'H', label: 'House', icon: Icons.home_rounded, color: Color(0xFFEC4899)),
    _LetterObject(letter: 'M', label: 'Moon', icon: Icons.nightlight_round, color: Color(0xFF6366F1)),
    _LetterObject(letter: 'N', label: 'Note', icon: Icons.music_note, color: Color(0xFF0EA5E9)),
    _LetterObject(letter: 'S', label: 'Star', icon: Icons.star_rounded, color: Color(0xFFF59E0B)),
    _LetterObject(letter: 'T', label: 'Tree', icon: Icons.park_rounded, color: Color(0xFF22C55E)),
  ];

  List<AlphabetQuestion> buildQuestions(AlphabetLevel level) {
    final random = Random(_dailySeed + level.index * 1009);
    final all = List<_LetterObject>.from(_objects)..shuffle(random);
    final count = _defaultQuestionCount.clamp(1, all.length);

    final questions = <AlphabetQuestion>[];
    for (int i = 0; i < count; i++) {
      final target = all[i];
      final distractors = List<_LetterObject>.from(all.where((item) => item.letter != target.letter))
        ..shuffle(random);

      final options = <AlphabetOption>[
        _toOption(target),
        _toOption(distractors[0]),
        _toOption(distractors[1]),
      ]..shuffle(random);

      final focusLetter = switch (level) {
        AlphabetLevel.uppercase => target.letter,
        AlphabetLevel.lowercase => target.letter.toLowerCase(),
        AlphabetLevel.letterToObject => target.letter,
      };

      final prompt = switch (level) {
        AlphabetLevel.uppercase =>
          'Tap the picture for letter ${target.letter}',
        AlphabetLevel.lowercase =>
          'Tap the picture for letter ${target.letter.toLowerCase()}',
        AlphabetLevel.letterToObject =>
          'Tap the object that starts with ${target.letter}',
      };

      questions.add(
        AlphabetQuestion(
          focusLetter: focusLetter,
          prompt: prompt,
          options: options,
          correctOptionId: target.letter,
        ),
      );
    }

    return questions;
  }

  Future<void> saveProgress(AlphabetProgressState state) async {
    await _trackingService.saveProgress(_gameKey, state.toMap());
  }

  Future<AlphabetProgressState?> loadProgress() async {
    final progress = await _trackingService.loadProgress(_gameKey);
    if (progress == null) return null;
    return AlphabetProgressState.fromMap(progress);
  }

  Future<void> clearProgress() async {
    await _trackingService.clearProgress(_gameKey);
  }

  Future<void> flushPendingTracking() async {
    await _trackingService.flushPendingSessions();
  }

  Future<bool> submitSession({
    required String childId,
    required AlphabetLevel level,
    required int attempts,
    required int correctAnswers,
    required int timeTakenSeconds,
  }) async {
    final result = GameSessionResult(
      childId: childId,
      activityType: 'alphabet',
      level: level.indexValue,
      attempts: attempts,
      correctAnswers: correctAnswers,
      timeTakenSeconds: timeTakenSeconds,
      timestamp: DateTime.now(),
    );
    return _trackingService.submitSession(result);
  }

  AlphabetOption _toOption(_LetterObject object) {
    return AlphabetOption(
      id: object.letter,
      label: object.label,
      icon: object.icon,
      color: object.color,
    );
  }

  int get _dailySeed {
    final now = DateTime.now();
    final yearStart = DateTime(now.year, 1, 1);
    return now.difference(yearStart).inDays + (now.year * 1000);
  }
}

class _LetterObject {
  final String letter;
  final String label;
  final IconData icon;
  final Color color;

  const _LetterObject({
    required this.letter,
    required this.label,
    required this.icon,
    required this.color,
  });
}
