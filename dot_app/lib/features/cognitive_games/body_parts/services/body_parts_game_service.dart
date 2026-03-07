import 'dart:math';

import 'package:dot_app/features/cognitive_games/body_parts/models/body_parts_models.dart';
import 'package:dot_app/features/cognitive_games/shared/models/game_session_result.dart';
import 'package:dot_app/features/cognitive_games/shared/services/game_tracking_service.dart';

class BodyPartsGameService {
  static const String _gameKey = 'body_parts_game';

  final GameTrackingService _trackingService = GameTrackingService();

  final Map<String, String> _partLabels = const {
    'eyes': 'eyes',
    'nose': 'nose',
    'mouth': 'mouth',
    'hands': 'hands',
    'legs': 'legs',
    'ears': 'ears',
    'shoulders': 'shoulders',
    'elbows': 'elbows',
    'knees': 'knees',
    'feet': 'feet',
  };

  final List<BodyPartHotspot> hotspots = const [
    BodyPartHotspot(partKey: 'eyes', semanticLabel: 'left eye', leftFactor: 0.39, topFactor: 0.12, sizeFactor: 0.06),
    BodyPartHotspot(partKey: 'eyes', semanticLabel: 'right eye', leftFactor: 0.55, topFactor: 0.12, sizeFactor: 0.06),
    BodyPartHotspot(partKey: 'ears', semanticLabel: 'left ear', leftFactor: 0.32, topFactor: 0.13, sizeFactor: 0.07),
    BodyPartHotspot(partKey: 'ears', semanticLabel: 'right ear', leftFactor: 0.61, topFactor: 0.13, sizeFactor: 0.07),
    BodyPartHotspot(partKey: 'nose', semanticLabel: 'nose', leftFactor: 0.47, topFactor: 0.18, sizeFactor: 0.07),
    BodyPartHotspot(partKey: 'mouth', semanticLabel: 'mouth', leftFactor: 0.45, topFactor: 0.24, sizeFactor: 0.09),
    BodyPartHotspot(partKey: 'shoulders', semanticLabel: 'left shoulder', leftFactor: 0.29, topFactor: 0.35, sizeFactor: 0.09),
    BodyPartHotspot(partKey: 'shoulders', semanticLabel: 'right shoulder', leftFactor: 0.61, topFactor: 0.35, sizeFactor: 0.09),
    BodyPartHotspot(partKey: 'hands', semanticLabel: 'left hand', leftFactor: 0.12, topFactor: 0.53, sizeFactor: 0.1),
    BodyPartHotspot(partKey: 'hands', semanticLabel: 'right hand', leftFactor: 0.75, topFactor: 0.53, sizeFactor: 0.1),
    BodyPartHotspot(partKey: 'elbows', semanticLabel: 'left elbow', leftFactor: 0.2, topFactor: 0.46, sizeFactor: 0.09),
    BodyPartHotspot(partKey: 'elbows', semanticLabel: 'right elbow', leftFactor: 0.69, topFactor: 0.46, sizeFactor: 0.09),
    BodyPartHotspot(partKey: 'legs', semanticLabel: 'left leg', leftFactor: 0.4, topFactor: 0.68, sizeFactor: 0.1),
    BodyPartHotspot(partKey: 'legs', semanticLabel: 'right leg', leftFactor: 0.51, topFactor: 0.68, sizeFactor: 0.1),
    BodyPartHotspot(partKey: 'knees', semanticLabel: 'left knee', leftFactor: 0.4, topFactor: 0.8, sizeFactor: 0.09),
    BodyPartHotspot(partKey: 'knees', semanticLabel: 'right knee', leftFactor: 0.52, topFactor: 0.8, sizeFactor: 0.09),
    BodyPartHotspot(partKey: 'feet', semanticLabel: 'left foot', leftFactor: 0.35, topFactor: 0.93, sizeFactor: 0.11),
    BodyPartHotspot(partKey: 'feet', semanticLabel: 'right foot', leftFactor: 0.54, topFactor: 0.93, sizeFactor: 0.11),
  ];

  List<BodyPartQuestion> buildQuestions(BodyPartsLevel level) {
    final random = Random(_dailySeed + level.index * 919);
    final keys = switch (level) {
      BodyPartsLevel.basic => const ['eyes', 'nose', 'mouth'],
      BodyPartsLevel.limbs => const ['hands', 'legs', 'feet'],
      BodyPartsLevel.advanced => const ['ears', 'shoulders', 'elbows', 'knees', 'feet'],
    };

    final repeated = <String>[];
    while (repeated.length < 8) {
      repeated.addAll(keys);
    }
    repeated.shuffle(random);

    return repeated
        .take(8)
        .map(
          (key) => BodyPartQuestion(
            targetPartKey: key,
            prompt: 'Touch the ${labelForPart(key)}',
          ),
        )
        .toList();
  }

  String labelForPart(String partKey) {
    return _partLabels[partKey] ?? partKey;
  }

  Future<void> saveProgress(BodyPartsProgressState state) async {
    await _trackingService.saveProgress(_gameKey, state.toMap());
  }

  Future<BodyPartsProgressState?> loadProgress() async {
    final progress = await _trackingService.loadProgress(_gameKey);
    if (progress == null) return null;
    return BodyPartsProgressState.fromMap(progress);
  }

  Future<void> clearProgress() async {
    await _trackingService.clearProgress(_gameKey);
  }

  Future<void> flushPendingTracking() async {
    await _trackingService.flushPendingSessions();
  }

  Future<bool> submitSession({
    required String childId,
    required BodyPartsLevel level,
    required int attempts,
    required int correctAnswers,
    required int timeTakenSeconds,
  }) async {
    final result = GameSessionResult(
      childId: childId,
      activityType: 'body_parts',
      level: level.indexValue,
      attempts: attempts,
      correctAnswers: correctAnswers,
      timeTakenSeconds: timeTakenSeconds,
      timestamp: DateTime.now(),
    );
    return _trackingService.submitSession(result);
  }

  int get _dailySeed {
    final now = DateTime.now();
    final yearStart = DateTime(now.year, 1, 1);
    return now.difference(yearStart).inDays + (now.year * 1000);
  }
}
