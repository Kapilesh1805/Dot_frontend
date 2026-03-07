import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/data/providers/auth_provider.dart';
import '../../data/services/activity_service.dart';
import '../widgets/game_scaffold.dart';

class IdentifyingGameScreen extends StatefulWidget {
  const IdentifyingGameScreen({super.key});

  @override
  State<IdentifyingGameScreen> createState() => _IdentifyingGameScreenState();
}

class _IdentifyingGameScreenState extends State<IdentifyingGameScreen> {
  final ActivityService _activityService = ActivityService();
  final List<_Question> _questions = const [
    _Question(
      prompt: 'Find the Apple',
      emoji: '🍎',
      options: ['Apple', 'Ball', 'Fish', 'Car'],
      answer: 'Apple',
    ),
    _Question(
      prompt: 'Find the Dog',
      emoji: '🐶',
      options: ['Tree', 'Dog', 'Star', 'Book'],
      answer: 'Dog',
    ),
    _Question(
      prompt: 'Find the Star',
      emoji: '⭐',
      options: ['Sun', 'Flower', 'Star', 'Boat'],
      answer: 'Star',
    ),
    _Question(
      prompt: 'Find the Car',
      emoji: '🚗',
      options: ['Fish', 'Car', 'Apple', 'Train'],
      answer: 'Car',
    ),
  ];

  int _currentIndex = 0;
  int _attempts = 0;
  int _correct = 0;
  String? _selected;
  bool _showResult = false;
  bool _submitted = false;
  final DateTime _startTime = DateTime.now();

  _Question get _currentQuestion => _questions[_currentIndex];

  Future<void> _chooseOption(String option) async {
    if (_showResult) return;
    final isCorrect = option == _currentQuestion.answer;
    setState(() {
      _attempts++;
      _selected = option;
      _showResult = true;
      if (isCorrect) _correct++;
    });

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    if (_currentIndex == _questions.length - 1) {
      await _submitScore();
      return;
    }

    setState(() {
      _currentIndex++;
      _selected = null;
      _showResult = false;
    });
  }

  Future<void> _submitScore() async {
    if (_submitted) return;
    _submitted = true;

    final childId = context.read<AuthProvider>().userId;
    final accuracy = _attempts == 0 ? 0.0 : (_correct / _attempts) * 100;
    final seconds = DateTime.now().difference(_startTime).inSeconds.clamp(1, 3600);
    final score = ((_correct * 25) - ((_attempts - _correct) * 4)).clamp(0, 100);

    if (childId != null && childId.isNotEmpty) {
      await _activityService.submitGameScore(
        childId: childId,
        gameType: 'identifying',
        score: score,
        accuracy: accuracy,
        timeSpent: seconds,
        attempts: _attempts,
        correctAnswers: _correct,
      );
    }

    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Great effort!'),
        content: Text('You got $_correct out of ${_questions.length} correct.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _currentIndex = 0;
                _attempts = 0;
                _correct = 0;
                _selected = null;
                _showResult = false;
                _submitted = false;
              });
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = _currentQuestion;
    return GameScaffold(
      title: 'Identifying',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Question ${_currentIndex + 1}/${_questions.length}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Audio prompt hook ready')),
                  );
                },
                icon: const Icon(Icons.volume_up_rounded),
                tooltip: 'Audio Prompt',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            question.prompt,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1F2937),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Container(
            height: 180,
            width: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: Text(question.emoji, style: const TextStyle(fontSize: 100)),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: GridView.builder(
              itemCount: question.options.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.4,
              ),
              itemBuilder: (context, index) {
                final option = question.options[index];
                final selected = _selected == option;
                final correct = option == question.answer;
                Color background = const Color(0xFF60A5FA);

                if (_showResult && selected && correct) {
                  background = Colors.green;
                } else if (_showResult && selected && !correct) {
                  background = Colors.orange;
                }

                return ElevatedButton(
                  onPressed: () => _chooseOption(option),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: background,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    option,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          if (_showResult)
            Text(
              _selected == question.answer ? 'Correct!' : 'Try the next one!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _selected == question.answer ? Colors.green : Colors.orange,
              ),
            ),
        ],
      ),
    );
  }
}

class _Question {
  final String prompt;
  final String emoji;
  final List<String> options;
  final String answer;

  const _Question({
    required this.prompt,
    required this.emoji,
    required this.options,
    required this.answer,
  });
}
