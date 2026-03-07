import 'dart:math';

import 'package:flutter/material.dart';

class ShapesGameScreen extends StatefulWidget {
  const ShapesGameScreen({super.key});

  @override
  State<ShapesGameScreen> createState() => _ShapesGameScreenState();
}

class _ShapesGameScreenState extends State<ShapesGameScreen> {
  final List<_ShapeChoice> _allChoices = const [
    _ShapeChoice(name: 'CIRCLE', icon: Icons.circle, color: Color(0xFF60A5FA)),
    _ShapeChoice(
      name: 'SQUARE',
      icon: Icons.crop_square,
      color: Color(0xFFF59E0B),
    ),
    _ShapeChoice(
      name: 'TRIANGLE',
      icon: Icons.change_history,
      color: Color(0xFF34D399),
    ),
    _ShapeChoice(name: 'STAR', icon: Icons.star, color: Color(0xFFF97316)),
  ];

  late List<_ShapeChoice> _visibleChoices;
  late _ShapeChoice _targetChoice;

  String _feedbackMessage = 'Pick the matching shape';
  Color _feedbackColor = const Color(0xFF374151);
  bool _isSuccess = false;
  int _successAnimationTick = 0;

  @override
  void initState() {
    super.initState();
    final shuffled = List<_ShapeChoice>.from(_allChoices)..shuffle(Random());
    _visibleChoices = shuffled;
    _targetChoice = shuffled[Random().nextInt(shuffled.length)];
  }

  void _startNewRound() {
    final shuffled = List<_ShapeChoice>.from(_allChoices)..shuffle(Random());
    final target = shuffled[Random().nextInt(shuffled.length)];

    setState(() {
      _visibleChoices = shuffled;
      _targetChoice = target;
      _feedbackMessage = 'Pick the matching shape';
      _feedbackColor = const Color(0xFF374151);
      _isSuccess = false;
    });
  }

  void _handleShapeTap(_ShapeChoice choice) {
    final isCorrect = choice.name == _targetChoice.name;

    setState(() {
      _isSuccess = isCorrect;
      if (isCorrect) {
        _feedbackMessage = 'Great job! You found ${_targetChoice.name}.';
        _feedbackColor = Colors.green.shade700;
        _successAnimationTick++;
      } else {
        _feedbackMessage = 'Nice try. Tap ${_targetChoice.name}.';
        _feedbackColor = Colors.deepOrange.shade400;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 800 ? 4 : 2;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        title: const Text('Shapes Game'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Tap the ${_targetChoice.name} shape',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _feedbackColor,
                  ),
                  child: Text(_feedbackMessage),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: _isSuccess ? 54 : 0,
                  child: _isSuccess
                      ? TweenAnimationBuilder<double>(
                          key: ValueKey<int>(_successAnimationTick),
                          duration: const Duration(milliseconds: 380),
                          tween: Tween<double>(begin: 0.3, end: 1),
                          curve: Curves.elasticOut,
                          builder: (context, value, child) {
                            return Transform.scale(scale: value, child: child);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade600,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Correct!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 18),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _visibleChoices.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.15,
                  ),
                  itemBuilder: (context, index) {
                    final choice = _visibleChoices[index];
                    return _ShapeChoiceButton(
                      choice: choice,
                      onPressed: () => _handleShapeTap(choice),
                    );
                  },
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: _startNewRound,
                  icon: const Icon(Icons.replay),
                  label: const Text('Next Round'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 14,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapeChoiceButton extends StatelessWidget {
  final _ShapeChoice choice;
  final VoidCallback onPressed;

  const _ShapeChoiceButton({
    required this.choice,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: choice.color,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(choice.icon, size: 56, color: Colors.white),
          const SizedBox(height: 8),
          Text(
            choice.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShapeChoice {
  final String name;
  final IconData icon;
  final Color color;

  const _ShapeChoice({
    required this.name,
    required this.icon,
    required this.color,
  });
}
