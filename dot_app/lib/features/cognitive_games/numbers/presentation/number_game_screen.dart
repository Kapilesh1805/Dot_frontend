import 'dart:math';

import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import 'package:dot_app/features/cognitive_games/numbers/models/number_models.dart';
import 'package:dot_app/features/cognitive_games/numbers/services/number_game_service.dart';
import 'package:dot_app/features/cognitive_games/numbers/widgets/number_choice_button.dart';
import 'package:dot_app/features/cognitive_games/numbers/widgets/number_quantity_card.dart';
import 'package:dot_app/features/cognitive_games/shared/widgets/progress_reward_bar.dart';
import 'package:dot_app/features/cognitive_games/shared/widgets/reward_celebration_overlay.dart';
import 'package:dot_app/features/dashboard/presentation/widgets/game_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NumberGameScreen extends StatefulWidget {
  const NumberGameScreen({super.key});

  @override
  State<NumberGameScreen> createState() => _NumberGameScreenState();
}

class _NumberGameScreenState extends State<NumberGameScreen> {
  final NumberGameService _service = NumberGameService();

  bool _loading = true;
  bool _submitting = false;
  NumberLevel _currentLevel = NumberLevel.oneToFive;
  List<NumberQuestion> _questions = const [];

  int _questionIndex = 0;
  int _stars = 0;
  int _attempts = 0;
  int _correctAnswers = 0;
  int _streak = 0;
  int _celebrationTick = 0;
  bool _showCelebration = false;
  int? _selectedValue;
  DateTime _levelStart = DateTime.now();

  String _feedbackMessage = 'Tap an answer to begin';
  Color _feedbackColor = const Color(0xFF334155);

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _service.flushPendingTracking();
    final savedState = await _service.loadProgress();

    if (savedState != null) {
      _currentLevel = NumberLevel.values[
          savedState.levelIndex.clamp(0, NumberLevel.values.length - 1)];
      _questionIndex = max(0, savedState.questionIndex);
      _stars = max(0, savedState.stars);
      _attempts = max(0, savedState.attempts);
      _correctAnswers = max(0, savedState.correctAnswers);
      _streak = max(0, savedState.streak);
    }

    _questions = _service.buildQuestions(_currentLevel);
    _questionIndex = _questionIndex.clamp(0, max(0, _questions.length - 1));
    _feedbackMessage = 'Count carefully and choose your answer';
    _feedbackColor = const Color(0xFF334155);

    if (!mounted) return;
    setState(() => _loading = false);
  }

  NumberQuestion get _currentQuestion => _questions[_questionIndex];

  double get _progress {
    if (_questions.isEmpty) return 0;
    return ((_questionIndex + 1) / _questions.length).clamp(0, 1).toDouble();
  }

  Future<void> _onTapOption(int value) async {
    if (_loading || _submitting || _questions.isEmpty) return;
    final question = _currentQuestion;
    final isCorrect = value == question.targetNumber;

    setState(() {
      _attempts += 1;
      _selectedValue = value;
      if (isCorrect) {
        _correctAnswers += 1;
        _stars += 1;
        _streak += 1;
        _feedbackMessage = 'Excellent counting!';
        _feedbackColor = const Color(0xFF16A34A);
      } else {
        _streak = 0;
        _feedbackMessage = 'Try again, you can do it';
        _feedbackColor = const Color(0xFFF97316);
      }
    });

    await _persistProgress();

    if (!isCorrect) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() => _selectedValue = null);
      return;
    }

    if (_streak > 0 && _streak % 3 == 0) {
      setState(() {
        _celebrationTick += 1;
        _showCelebration = true;
      });
      Future.delayed(const Duration(milliseconds: 850), () {
        if (!mounted) return;
        setState(() => _showCelebration = false);
      });
    }

    await Future.delayed(const Duration(milliseconds: 520));
    if (!mounted) return;
    await _goToNextQuestion();
  }

  Future<void> _goToNextQuestion() async {
    if (_questionIndex >= _questions.length - 1) {
      await _finishLevel();
      return;
    }

    setState(() {
      _questionIndex += 1;
      _selectedValue = null;
      _feedbackMessage = 'Nice job, next question';
      _feedbackColor = const Color(0xFF334155);
    });
    await _persistProgress();
  }

  Future<void> _persistProgress() async {
    final state = NumberProgressState(
      levelIndex: _currentLevel.index,
      questionIndex: _questionIndex,
      stars: _stars,
      attempts: _attempts,
      correctAnswers: _correctAnswers,
      streak: _streak,
    );
    await _service.saveProgress(state);
  }

  Future<void> _finishLevel() async {
    setState(() => _submitting = true);

    final childId = context.read<AuthProvider>().userId;
    final timeTaken = max(1, DateTime.now().difference(_levelStart).inSeconds);
    var tracked = false;

    if (childId != null && childId.isNotEmpty) {
      tracked = await _service.submitSession(
        childId: childId,
        level: _currentLevel,
        attempts: _attempts,
        correctAnswers: _correctAnswers,
        timeTakenSeconds: timeTaken,
      );
    }

    await _service.clearProgress();

    if (!mounted) return;
    setState(() => _submitting = false);
    _showLevelResultDialog(tracked: tracked);
  }

  Future<void> _switchLevel(NumberLevel level) async {
    if (_currentLevel == level) return;
    setState(() {
      _currentLevel = level;
      _questionIndex = 0;
      _stars = 0;
      _attempts = 0;
      _correctAnswers = 0;
      _streak = 0;
      _selectedValue = null;
      _levelStart = DateTime.now();
      _questions = _service.buildQuestions(level);
      _feedbackMessage = 'Count carefully and choose your answer';
      _feedbackColor = const Color(0xFF334155);
    });
    await _persistProgress();
  }

  Future<void> _restartLevel() async {
    setState(() {
      _questionIndex = 0;
      _stars = 0;
      _attempts = 0;
      _correctAnswers = 0;
      _streak = 0;
      _selectedValue = null;
      _showCelebration = false;
      _levelStart = DateTime.now();
      _questions = _service.buildQuestions(_currentLevel);
      _feedbackMessage = 'Count carefully and choose your answer';
      _feedbackColor = const Color(0xFF334155);
    });
    await _persistProgress();
  }

  void _showLevelResultDialog({required bool tracked}) {
    final total = _questions.length;
    final nextLevelIndex = _currentLevel.index + 1;
    final hasNextLevel = nextLevelIndex < NumberLevel.values.length;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Level complete'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Correct answers: $_correctAnswers of $total'),
              const SizedBox(height: 8),
              Text('Attempts: $_attempts'),
              const SizedBox(height: 8),
              Text('Stars earned: $_stars'),
              const SizedBox(height: 8),
              Text(tracked ? 'Progress synced' : 'Saved offline, will sync later'),
            ],
          ),
          actions: [
            if (hasNextLevel)
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await _switchLevel(NumberLevel.values[nextLevelIndex]);
                },
                child: const Text('Next level'),
              ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _restartLevel();
              },
              child: const Text('Play again'),
            ),
          ],
        );
      },
    );
  }

  void _playVoicePrompt() {
    if (_questions.isEmpty) return;
    final question = _currentQuestion;
    final text = question.mode == NumberGameMode.countObjects
        ? 'How many ${question.objectName.toLowerCase()} do you see?'
        : 'Tap the group with ${question.targetNumber}';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Voice prompt hook ready: $text')),
    );
  }

  Widget _buildPromptCard(NumberQuestion question) {
    if (question.mode == NumberGameMode.countObjects) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(
              'How many ${question.objectName.toLowerCase()}?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                question.targetNumber,
                (_) => Icon(
                  question.objectIcon,
                  size: question.targetNumber > 10 ? 24 : 30,
                  color: question.objectColor,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Text(
            'Tap the matching quantity',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            question.targetNumber.toString(),
            style: const TextStyle(
              fontSize: 84,
              fontWeight: FontWeight.w900,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptions(NumberQuestion question) {
    if (question.mode == NumberGameMode.countObjects) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final useRow = constraints.maxWidth > 620;
          if (useRow) {
            return Row(
              children: question.options
                  .map(
                    (option) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: SizedBox(
                          height: 140,
                          child: NumberChoiceButton(
                            value: option,
                            isSelected: _selectedValue == option,
                            showResult: _selectedValue != null,
                            isCorrectAnswer: option == question.targetNumber,
                            onTap: () => _onTapOption(option),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          }

          return ListView.separated(
            itemCount: question.options.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final option = question.options[index];
              return SizedBox(
                height: 120,
                child: NumberChoiceButton(
                  value: option,
                  isSelected: _selectedValue == option,
                  showResult: _selectedValue != null,
                  isCorrectAnswer: option == question.targetNumber,
                  onTap: () => _onTapOption(option),
                ),
              );
            },
          );
        },
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      itemCount: question.options.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: 3.2,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final option = question.options[index];
        return NumberQuantityCard(
          count: option,
          icon: question.objectIcon,
          color: question.objectColor,
          isSelected: _selectedValue == option,
          showResult: _selectedValue != null,
          isCorrectAnswer: option == question.targetNumber,
          onTap: () => _onTapOption(option),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const GameScaffold(
        title: 'Numbers',
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final question = _currentQuestion;
    final modeName = question.mode.title;

    return GameScaffold(
      title: 'Numbers',
      child: Stack(
        children: [
          Column(
            children: [
              ProgressRewardBar(
                title: modeName,
                levelLabel: _currentLevel.label,
                progress: _progress,
                stars: _stars,
                streak: _streak,
                onVoiceTap: _playVoicePrompt,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<NumberLevel>(
                          value: _currentLevel,
                          isExpanded: true,
                          items: NumberLevel.values
                              .map(
                                (level) => DropdownMenuItem(
                                  value: level,
                                  child: Text(
                                    level.label,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (level) {
                            if (level != null) {
                              _switchLevel(level);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Q ${_questionIndex + 1}/${_questions.length}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1D4ED8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildPromptCard(question),
              const SizedBox(height: 12),
              Expanded(child: _buildOptions(question)),
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: _feedbackColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_rounded, color: _feedbackColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _feedbackMessage,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _feedbackColor,
                        ),
                      ),
                    ),
                    if (_submitting)
                      const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (_showCelebration) RewardCelebrationOverlay(burstSeed: _celebrationTick),
        ],
      ),
    );
  }
}
