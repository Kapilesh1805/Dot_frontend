import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/data/providers/auth_provider.dart';
import '../../data/services/activity_service.dart';
import '../widgets/game_scaffold.dart';

class AdlGameScreen extends StatefulWidget {
  const AdlGameScreen({super.key});

  @override
  State<AdlGameScreen> createState() => _AdlGameScreenState();
}

class _AdlGameScreenState extends State<AdlGameScreen> {
  final ActivityService _activityService = ActivityService();
  final List<String> _correctSteps = const [
    'Pick up toothbrush',
    'Put toothpaste on brush',
    'Brush teeth',
    'Rinse mouth',
    'Clean toothbrush',
  ];
  late List<String> _currentSteps;

  int _attempts = 0;
  bool _isCorrect = false;
  bool _submitting = false;
  DateTime _startTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _currentSteps = List<String>.from(_correctSteps)..shuffle();
  }

  Future<void> _checkOrder() async {
    setState(() => _attempts++);
    final isCorrect = _currentSteps.join('|') == _correctSteps.join('|');
    setState(() => _isCorrect = isCorrect);

    if (!isCorrect) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Almost there. Reorder and try again!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (!mounted || _submitting) return;
    _submitting = true;
    final childId = context.read<AuthProvider>().userId;
    final timeSpent = DateTime.now().difference(_startTime).inSeconds.clamp(1, 3600);
    final accuracy = 100.0 / _attempts;
    final score = (100 - ((_attempts - 1) * 10)).clamp(40, 100);

    if (childId != null && childId.isNotEmpty) {
      await _activityService.submitGameScore(
        childId: childId,
        gameType: 'adl',
        score: score,
        accuracy: accuracy,
        timeSpent: timeSpent,
        attempts: _attempts,
        correctAnswers: 1,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perfect order! Awesome job!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _reset() {
    setState(() {
      _currentSteps = List<String>.from(_correctSteps)..shuffle();
      _attempts = 0;
      _isCorrect = false;
      _submitting = false;
      _startTime = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'ADL Game',
      child: Column(
        children: [
          const Text(
            'Arrange the brushing steps in order',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              itemCount: _currentSteps.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final item = _currentSteps.removeAt(oldIndex);
                  _currentSteps.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                final step = _currentSteps[index];
                return Container(
                  key: ValueKey<String>(step),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFDBEAFE),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                    title: Text(
                      step,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: ReorderableDragStartListener(
                      index: index,
                      child: const Icon(Icons.drag_handle_rounded, size: 28),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_isCorrect)
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.5, end: 1),
              duration: const Duration(milliseconds: 340),
              curve: Curves.elasticOut,
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Correct Order!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _checkOrder,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Check Order'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0EA5E9),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
