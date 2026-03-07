import 'dart:math';

import 'package:flutter/material.dart';

class ColorsGameScreen extends StatefulWidget {
  const ColorsGameScreen({super.key});

  @override
  State<ColorsGameScreen> createState() => _ColorsGameScreenState();
}

class _ColorsGameScreenState extends State<ColorsGameScreen> {
  static const String _targetColorName = 'RED';

  final List<_ColorChoice> _allChoices = const [
    _ColorChoice(name: 'RED', color: Colors.red),
    _ColorChoice(name: 'BLUE', color: Colors.blue),
    _ColorChoice(name: 'GREEN', color: Colors.green),
    _ColorChoice(name: 'YELLOW', color: Colors.yellow),
  ];

  late List<_ColorChoice> _visibleChoices;
  String _feedbackMessage = 'Pick a color to begin!';
  Color _feedbackColor = const Color(0xFF374151);
  bool _isSuccess = false;
  int _successAnimationTick = 0;

  @override
  void initState() {
    super.initState();
    _visibleChoices = List<_ColorChoice>.from(_allChoices)..shuffle(Random());
  }

  void _handleChoiceTap(_ColorChoice choice) {
    final bool isCorrect = choice.name == _targetColorName;

    setState(() {
      _isSuccess = isCorrect;
      if (isCorrect) {
        _feedbackMessage = 'Great job! You tapped RED.';
        _feedbackColor = Colors.green.shade700;
        _successAnimationTick++;
      } else {
        _feedbackMessage = 'Nice try. Tap RED.';
        _feedbackColor = Colors.deepOrange.shade400;
      }
    });
  }

  void _nextRound() {
    setState(() {
      _visibleChoices = List<_ColorChoice>.from(_allChoices)..shuffle(Random());
      _feedbackMessage = 'Tap the RED color';
      _feedbackColor = const Color(0xFF374151);
      _isSuccess = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final int crossAxisCount = width > 800 ? 4 : 2;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        title: const Text('Colors Game'),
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
                const Text(
                  'Tap the RED color',
                  textAlign: TextAlign.center,
                  style: TextStyle(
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
                    return _ColorChoiceButton(
                      choice: choice,
                      onPressed: () => _handleChoiceTap(choice),
                    );
                  },
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: _nextRound,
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

class _ColorChoiceButton extends StatelessWidget {
  final _ColorChoice choice;
  final VoidCallback onPressed;

  const _ColorChoiceButton({
    required this.choice,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool useDarkText = choice.color.computeLuminance() > 0.5;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: choice.color,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
      child: Text(
        choice.name,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
          color: useDarkText ? Colors.black : Colors.white,
        ),
      ),
    );
  }
}

class _ColorChoice {
  final String name;
  final Color color;

  const _ColorChoice({
    required this.name,
    required this.color,
  });
}
