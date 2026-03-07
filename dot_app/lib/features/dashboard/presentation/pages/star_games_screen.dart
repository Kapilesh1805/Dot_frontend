import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../auth/data/providers/auth_provider.dart';
import '../../data/services/activity_service.dart';
import '../widgets/game_scaffold.dart';

class StarGamesScreen extends StatefulWidget {
  const StarGamesScreen({super.key});

  @override
  State<StarGamesScreen> createState() => _StarGamesScreenState();
}

class _StarGamesScreenState extends State<StarGamesScreen> {
  static const int _defaultDurationSeconds = 45;
  static const int _minDurationSeconds = 10;
  static const int _maxDurationSeconds = 600;
  static const List<int> _presetDurations = <int>[30, 60, 120];

  final ActivityService _activityService = ActivityService();
  final Random _random = Random();
  final List<_StarItem> _stars = <_StarItem>[];
  final TextEditingController _customDurationController =
      TextEditingController();

  Timer? _spawnTimer;
  Timer? _countDownTimer;
  int _remainingSeconds = _defaultDurationSeconds;
  int _activeDurationSeconds = _defaultDurationSeconds;
  int? _selectedDurationSeconds;
  int _collected = 0;
  int _attempts = 0;
  bool _gameOver = false;
  bool _gameStarted = false;
  bool _submitted = false;
  String? _durationErrorText;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    _countDownTimer?.cancel();
    _customDurationController.dispose();
    super.dispose();
  }

  int? _parseAndValidateCustomDuration() {
    final raw = _customDurationController.text.trim();
    if (raw.isEmpty) {
      return null;
    }

    final parsed = int.tryParse(raw);
    if (parsed == null ||
        parsed < _minDurationSeconds ||
        parsed > _maxDurationSeconds) {
      return -1;
    }
    return parsed;
  }

  void _startFromSelection() {
    final customDuration = _parseAndValidateCustomDuration();
    if (customDuration == -1) {
      setState(() {
        _durationErrorText =
            'Enter a valid duration between $_minDurationSeconds and $_maxDurationSeconds seconds.';
      });
      return;
    }

    // Inject user-selected duration (or fallback default) into timer start.
    final selectedDuration =
        customDuration ?? _selectedDurationSeconds ?? _defaultDurationSeconds;
    _startGame(durationSeconds: selectedDuration);
  }

  void _startGame({int? durationSeconds}) {
    // Keep timer source of truth local to this session.
    final resolvedDuration =
        (durationSeconds ?? _selectedDurationSeconds ?? _defaultDurationSeconds)
            .clamp(_minDurationSeconds, _maxDurationSeconds);

    _spawnTimer?.cancel();
    _countDownTimer?.cancel();
    setState(() {
      _stars.clear();
      _activeDurationSeconds = resolvedDuration;
      _remainingSeconds = resolvedDuration;
      _collected = 0;
      _attempts = 0;
      _gameOver = false;
      _gameStarted = true;
      _submitted = false;
      _durationErrorText = null;
      if (durationSeconds != null) {
        _selectedDurationSeconds = durationSeconds;
      }
    });

    _spawnTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (!mounted || _gameOver) return;
      if (_stars.length > 4) _stars.removeAt(0);
      setState(() {
        _stars.add(
          _StarItem(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            topFactor: _random.nextDouble() * 0.75,
            leftFactor: _random.nextDouble() * 0.75,
            size: 48 + _random.nextInt(22).toDouble(),
          ),
        );
      });
    });

    _countDownTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        _spawnTimer?.cancel();
        _countDownTimer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _gameOver = true;
        });
        await _submitScore();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  Future<void> _submitScore() async {
    if (_submitted) return;
    _submitted = true;

    final childId = context.read<AuthProvider>().userId;
    final accuracy = _attempts == 0 ? 0.0 : (_collected / _attempts) * 100;
    final score = (_collected * 4).clamp(0, 100);

    if (childId != null && childId.isNotEmpty) {
      await _activityService.submitGameScore(
        childId: childId,
        gameType: 'star-games',
        score: score,
        accuracy: accuracy,
        // Report the active session duration; request shape is unchanged.
        timeSpent: _activeDurationSeconds,
        attempts: _attempts,
        correctAnswers: _collected,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Time up! You collected $_collected stars'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedDuration = _selectedDurationSeconds;
    final effectiveDuration = selectedDuration ?? _defaultDurationSeconds;

    return GameScaffold(
      title: 'Star Games',
      child: _gameStarted
          ? Column(
              children: [
                Row(
                  children: [
                    _TopStat(label: 'Time', value: '${_remainingSeconds}s'),
                    const SizedBox(width: 8),
                    _TopStat(label: 'Stars', value: '$_collected'),
                    const SizedBox(width: 8),
                    _TopStat(label: 'Taps', value: '$_attempts'),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: _startGame,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Restart'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(110, 42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return GestureDetector(
                        onTapDown: (_) => setState(() => _attempts++),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFDBEAFE), Color(0xFFBFDBFE)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Stack(
                            children: [
                              ..._stars.map((star) {
                                return Positioned(
                                  top: star.topFactor * constraints.maxHeight,
                                  left: star.leftFactor * constraints.maxWidth,
                                  child: GestureDetector(
                                    onTap: () {
                                      if (_gameOver) return;
                                      setState(() {
                                        _collected++;
                                        _stars.removeWhere(
                                          (s) => s.id == star.id,
                                        );
                                      });
                                    },
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween<double>(begin: 0.8, end: 1),
                                      duration:
                                          const Duration(milliseconds: 220),
                                      builder: (context, value, child) =>
                                          Transform.scale(
                                        scale: value,
                                        child: child,
                                      ),
                                      child: Icon(
                                        Icons.star_rounded,
                                        size: star.size,
                                        color: Colors.amber.shade500,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              if (_gameOver)
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Great! Stars: $_collected',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Choose Duration',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Set a timer before you start collecting stars.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _presetDurations.map((duration) {
                        final isSelected =
                            _customDurationController.text.trim().isEmpty &&
                                selectedDuration == duration;
                        return ChoiceChip(
                          label: Text('${duration}s'),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _selectedDurationSeconds = duration;
                              _customDurationController.clear();
                              _durationErrorText = null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _customDurationController,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        labelText: 'Custom duration (seconds)',
                        hintText:
                            '$_minDurationSeconds to $_maxDurationSeconds',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        errorText: _durationErrorText,
                      ),
                      onChanged: (_) {
                        if (_durationErrorText != null) {
                          setState(() => _durationErrorText = null);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Selected: ${effectiveDuration}s (default: ${_defaultDurationSeconds}s)',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _startFromSelection,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start Activity'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _StarItem {
  final String id;
  final double topFactor;
  final double leftFactor;
  final double size;

  _StarItem({
    required this.id,
    required this.topFactor,
    required this.leftFactor,
    required this.size,
  });
}

class _TopStat extends StatelessWidget {
  final String label;
  final String value;

  const _TopStat({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: Color(0xFF111827),
        ),
      ),
    );
  }
}
