import 'package:flutter/material.dart';

enum NumberLevel {
  oneToFive,
  oneToTen,
  oneToTwenty,
}

extension NumberLevelX on NumberLevel {
  int get indexValue => index + 1;

  int get maxNumber {
    switch (this) {
      case NumberLevel.oneToFive:
        return 5;
      case NumberLevel.oneToTen:
        return 10;
      case NumberLevel.oneToTwenty:
        return 20;
    }
  }

  String get label {
    switch (this) {
      case NumberLevel.oneToFive:
        return 'Level 1 - Numbers 1 to 5';
      case NumberLevel.oneToTen:
        return 'Level 2 - Numbers 1 to 10';
      case NumberLevel.oneToTwenty:
        return 'Level 3 - Numbers 1 to 20';
    }
  }
}

enum NumberGameMode {
  countObjects,
  tapNumber,
}

extension NumberGameModeX on NumberGameMode {
  String get title {
    switch (this) {
      case NumberGameMode.countObjects:
        return 'Count Objects';
      case NumberGameMode.tapNumber:
        return 'Tap the Number';
    }
  }
}

class NumberQuestion {
  final NumberGameMode mode;
  final int targetNumber;
  final String objectName;
  final IconData objectIcon;
  final Color objectColor;
  final List<int> options;

  const NumberQuestion({
    required this.mode,
    required this.targetNumber,
    required this.objectName,
    required this.objectIcon,
    required this.objectColor,
    required this.options,
  });
}

class NumberProgressState {
  final int levelIndex;
  final int questionIndex;
  final int stars;
  final int attempts;
  final int correctAnswers;
  final int streak;

  const NumberProgressState({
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

  factory NumberProgressState.fromMap(Map<String, dynamic> map) {
    int parseInt(dynamic value, int fallback) {
      if (value is int) return value;
      return int.tryParse(value?.toString() ?? '') ?? fallback;
    }

    return NumberProgressState(
      levelIndex: parseInt(map['levelIndex'], 0),
      questionIndex: parseInt(map['questionIndex'], 0),
      stars: parseInt(map['stars'], 0),
      attempts: parseInt(map['attempts'], 0),
      correctAnswers: parseInt(map['correctAnswers'], 0),
      streak: parseInt(map['streak'], 0),
    );
  }
}
