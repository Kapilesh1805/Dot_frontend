import 'package:flutter/material.dart';

enum AlphabetLevel {
  uppercase,
  lowercase,
  letterToObject,
}

extension AlphabetLevelX on AlphabetLevel {
  int get indexValue => index + 1;

  String get label {
    switch (this) {
      case AlphabetLevel.uppercase:
        return 'Level 1 - Uppercase';
      case AlphabetLevel.lowercase:
        return 'Level 2 - Lowercase';
      case AlphabetLevel.letterToObject:
        return 'Level 3 - Letter to Object';
    }
  }

  String get instruction {
    switch (this) {
      case AlphabetLevel.uppercase:
        return 'Match uppercase letters';
      case AlphabetLevel.lowercase:
        return 'Match lowercase letters';
      case AlphabetLevel.letterToObject:
        return 'Match letter sounds to objects';
    }
  }
}

class AlphabetOption {
  final String id;
  final String label;
  final IconData icon;
  final Color color;

  const AlphabetOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });
}

class AlphabetQuestion {
  final String focusLetter;
  final String prompt;
  final List<AlphabetOption> options;
  final String correctOptionId;

  const AlphabetQuestion({
    required this.focusLetter,
    required this.prompt,
    required this.options,
    required this.correctOptionId,
  });
}

class AlphabetProgressState {
  final int levelIndex;
  final int questionIndex;
  final int stars;
  final int attempts;
  final int correctAnswers;
  final int streak;

  const AlphabetProgressState({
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

  factory AlphabetProgressState.fromMap(Map<String, dynamic> map) {
    int parseInt(dynamic value, int fallback) {
      if (value is int) return value;
      return int.tryParse(value?.toString() ?? '') ?? fallback;
    }

    return AlphabetProgressState(
      levelIndex: parseInt(map['levelIndex'], 0),
      questionIndex: parseInt(map['questionIndex'], 0),
      stars: parseInt(map['stars'], 0),
      attempts: parseInt(map['attempts'], 0),
      correctAnswers: parseInt(map['correctAnswers'], 0),
      streak: parseInt(map['streak'], 0),
    );
  }
}
