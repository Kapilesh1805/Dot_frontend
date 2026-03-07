import 'dart:math';

import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import 'package:dot_app/features/cognitive_games/alphabets/models/alphabet_models.dart';
import 'package:dot_app/features/cognitive_games/alphabets/services/alphabet_game_service.dart';
import 'package:dot_app/features/cognitive_games/alphabets/widgets/alphabet_option_card.dart';
import 'package:dot_app/features/cognitive_games/shared/widgets/progress_reward_bar.dart';
import 'package:dot_app/features/cognitive_games/shared/widgets/reward_celebration_overlay.dart';
import 'package:dot_app/features/dashboard/presentation/widgets/game_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AlphabetGameScreen extends StatefulWidget {
  const AlphabetGameScreen({super.key});

  @override
  State<AlphabetGameScreen> createState() => _AlphabetGameScreenState();
}

class _AlphabetGameScreenState extends State<AlphabetGameScreen> {
  final AlphabetGameService _service = AlphabetGameService();

  bool _loading = true;
  bool _submitting = false;
  AlphabetLevel _currentLevel = AlphabetLevel.uppercase;
  List<AlphabetQuestion> _questions = const [];

  int _questionIndex = 0;
  int _stars = 0;
  int _attempts = 0;
  int _correctAnswers = 0;
  int _streak = 0;
  int _celebrationTick = 0;
  bool _showCelebration = false;
  String? _selectedOptionId;
  DateTime _levelStart = DateTime.now();

  String _feedbackMessage = 'Tap the matching picture';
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
      _currentLevel = AlphabetLevel.values[
          savedState.levelIndex.clamp(0, AlphabetLevel.values.length - 1)];
      _questionIndex = max(0, savedState.questionIndex);
      _stars = max(0, savedState.stars);
      _attempts = max(0, savedState.attempts);
      _correctAnswers = max(0, savedState.correctAnswers);
      _streak = max(0, savedState.streak);
    }

    _questions = _service.buildQuestions(_currentLevel);
    _questionIndex = _questionIndex.clamp(0, max(0, _questions.length - 1));
    _feedbackMessage = _currentLevel.instruction;
    _feedbackColor = const Color(0xFF334155);

    if (!mounted) return;
    setState(() => _loading = false);
  }

  AlphabetQuestion get _currentQuestion => _questions[_questionIndex];

  double get _progress {
    if (_questions.isEmpty) return 0;
    return ((_questionIndex + 1) / _questions.length).clamp(0, 1).toDouble();
  }

  Future<void> _onTapOption(AlphabetOption option) async {
    if (_loading || _submitting || _questions.isEmpty) return;
    final question = _currentQuestion;
    final isCorrect = option.id == question.correctOptionId;

    setState(() {
      _attempts += 1;
      _selectedOptionId = option.id;
      if (isCorrect) {
        _correctAnswers += 1;
        _stars += 1;
        _streak += 1;
        _feedbackMessage = 'Great work!';
        _feedbackColor = const Color(0xFF16A34A);
      } else {
        _streak = 0;
        _feedbackMessage = 'Nice try. Tap again.';
        _feedbackColor = const Color(0xFFF97316);
      }
    });

    await _persistProgress();

    if (!isCorrect) {
      await Future.delayed(const Duration(milliseconds: 550));
      if (!mounted) return;
      setState(() => _selectedOptionId = null);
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

    await Future.delayed(const Duration(milliseconds: 550));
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
      _selectedOptionId = null;
      _feedbackMessage = 'Keep going!';
      _feedbackColor = const Color(0xFF334155);
    });
    await _persistProgress();
  }

  Future<void> _persistProgress() async {
    final state = AlphabetProgressState(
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

  Future<void> _switchLevel(AlphabetLevel level) async {
    if (_currentLevel == level) return;
    setState(() {
      _currentLevel = level;
      _questionIndex = 0;
      _stars = 0;
      _attempts = 0;
      _correctAnswers = 0;
      _streak = 0;
      _selectedOptionId = null;
      _levelStart = DateTime.now();
      _questions = _service.buildQuestions(level);
      _feedbackMessage = level.instruction;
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
      _selectedOptionId = null;
      _showCelebration = false;
      _levelStart = DateTime.now();
      _questions = _service.buildQuestions(_currentLevel);
      _feedbackMessage = _currentLevel.instruction;
      _feedbackColor = const Color(0xFF334155);
    });
    await _persistProgress();
  }

  void _showLevelResultDialog({required bool tracked}) {
    final total = _questions.length;
    final nextLevelIndex = _currentLevel.index + 1;
    final hasNextLevel = nextLevelIndex < AlphabetLevel.values.length;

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
                  await _switchLevel(AlphabetLevel.values[nextLevelIndex]);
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
    final prompt = _questions.isEmpty ? 'Tap the matching picture' : _currentQuestion.prompt;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Voice prompt hook ready: $prompt')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const GameScaffold(
        title: 'Alphabets',
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final question = _currentQuestion;

    return GameScaffold(
      title: 'Alphabets',
      child: Stack(
        children: [
          Column(
            children: [
              ProgressRewardBar(
                title: 'Letter Match',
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
                        child: DropdownButton<AlphabetLevel>(
                          value: _currentLevel,
                          isExpanded: true,
                          items: AlphabetLevel.values
                              .map(
                                (level) => DropdownMenuItem(
                                  value: level,
                                  child: Text(
                                    level.label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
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
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Find this letter',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      question.focusLetter,
                      style: const TextStyle(
                        fontSize: 84,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        question.prompt,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final useRow = constraints.maxWidth > 760;
                    final options = question.options;

                    if (useRow) {
                      return Row(
                        children: options
                            .map(
                              (option) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  child: AlphabetOptionCard(
                                    option: option,
                                    isSelected: _selectedOptionId == option.id,
                                    showResult: _selectedOptionId != null,
                                    isCorrectAnswer: option.id == question.correctOptionId,
                                    onTap: () => _onTapOption(option),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    }

                    return ListView.separated(
                      itemCount: options.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final option = options[index];
                        return SizedBox(
                          height: 132,
                          child: AlphabetOptionCard(
                            option: option,
                            isSelected: _selectedOptionId == option.id,
                            showResult: _selectedOptionId != null,
                            isCorrectAnswer: option.id == question.correctOptionId,
                            onTap: () => _onTapOption(option),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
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
