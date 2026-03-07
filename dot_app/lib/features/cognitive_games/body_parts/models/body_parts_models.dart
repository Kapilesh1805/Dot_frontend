class BodyPartQuestion {
  final String targetPartKey;
  final String prompt;

  const BodyPartQuestion({
    required this.targetPartKey,
    required this.prompt,
  });
}

class BodyPartHotspot {
  final String partKey;
  final String semanticLabel;
  final double leftFactor;
  final double topFactor;
  final double sizeFactor;

  const BodyPartHotspot({
    required this.partKey,
    required this.semanticLabel,
    required this.leftFactor,
    required this.topFactor,
    required this.sizeFactor,
  });
}

enum BodyPartsLevel {
  basic,
  limbs,
  advanced,
}

extension BodyPartsLevelX on BodyPartsLevel {
  int get indexValue => index + 1;

  String get label {
    switch (this) {
      case BodyPartsLevel.basic:
        return 'Level 1 - Basic Parts';
      case BodyPartsLevel.limbs:
        return 'Level 2 - Limbs';
      case BodyPartsLevel.advanced:
        return 'Level 3 - Advanced';
    }
  }
}

class BodyPartsProgressState {
  final int levelIndex;
  final int questionIndex;
  final int stars;
  final int attempts;
  final int correctAnswers;
  final int streak;

  const BodyPartsProgressState({
    required this.levelIndex,
    required this.questionIndex,
    required this.stars,
    required this.attempts,
    required this.correctAnswers,
    required this.streak,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'levelIndex': levelIndex,
      'questionIndex': questionIndex,
      'stars': stars,
      'attempts': attempts,
      'correctAnswers': correctAnswers,
      'streak': streak,
    };
  }

  factory BodyPartsProgressState.fromMap(Map<String, dynamic> map) {
    int parseInt(dynamic value, int fallback) {
      if (value is int) return value;
      return int.tryParse(value?.toString() ?? '') ?? fallback;
    }

    return BodyPartsProgressState(
      levelIndex: parseInt(map['levelIndex'], 0),
      questionIndex: parseInt(map['questionIndex'], 0),
      stars: parseInt(map['stars'], 0),
      attempts: parseInt(map['attempts'], 0),
      correctAnswers: parseInt(map['correctAnswers'], 0),
      streak: parseInt(map['streak'], 0),
    );
  }
}
