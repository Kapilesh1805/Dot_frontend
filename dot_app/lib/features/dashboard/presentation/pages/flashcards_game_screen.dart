import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/data/providers/auth_provider.dart';
import '../../data/services/activity_service.dart';
import '../widgets/game_scaffold.dart';

class FlashcardsGameScreen extends StatefulWidget {
  const FlashcardsGameScreen({super.key});

  @override
  State<FlashcardsGameScreen> createState() => _FlashcardsGameScreenState();
}

class _FlashcardsGameScreenState extends State<FlashcardsGameScreen> {
  final ActivityService _activityService = ActivityService();
  final PageController _pageController = PageController();
  final Set<int> _viewedIndexes = <int>{0};
  final List<_FlashCard> _cards = const [
    _FlashCard(name: 'Apple', emoji: '🍎'),
    _FlashCard(name: 'Dog', emoji: '🐶'),
    _FlashCard(name: 'Car', emoji: '🚗'),
    _FlashCard(name: 'Ball', emoji: '⚽'),
    _FlashCard(name: 'Fish', emoji: '🐟'),
    _FlashCard(name: 'Tree', emoji: '🌳'),
  ];

  Timer? _autoPlayTimer;
  bool _showBack = false;
  bool _autoPlay = false;
  int _currentIndex = 0;
  int _flipCount = 0;
  DateTime _startTime = DateTime.now();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _toggleAutoPlay(bool value) {
    _autoPlayTimer?.cancel();
    setState(() => _autoPlay = value);

    if (!value) return;
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      final int next = (_currentIndex + 1) % _cards.length;
      _goToIndex(next);
    });
  }

  void _goToIndex(int index) {
    if (index < 0 || index >= _cards.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _finishSession() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final auth = context.read<AuthProvider>();
    final childId = auth.userId;
    final seconds = DateTime.now().difference(_startTime).inSeconds.clamp(1, 3600);
    final viewed = _viewedIndexes.length;
    final accuracy = (viewed / _cards.length) * 100;
    final score = (viewed * 20).clamp(0, 100);

    if (childId != null && childId.isNotEmpty) {
      await _activityService.submitGameScore(
        childId: childId,
        gameType: 'flash-cards',
        score: score.toInt(),
        accuracy: accuracy,
        timeSpent: seconds,
        attempts: _flipCount,
        correctAnswers: viewed,
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Great! You viewed $viewed cards'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = _cards[_currentIndex];

    return GameScaffold(
      title: 'Flash Cards',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Viewed: ${_viewedIndexes.length}/${_cards.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
              Row(
                children: [
                  const Text(
                    'Auto',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Switch(
                    value: _autoPlay,
                    onChanged: _toggleAutoPlay,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _cards.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                  _showBack = false;
                  _viewedIndexes.add(index);
                });
              },
              itemBuilder: (context, index) {
                final flashCard = _cards[index];
                final showingBack = index == _currentIndex && _showBack;
                return Center(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (index != _currentIndex) return;
                        _showBack = !_showBack;
                        _flipCount++;
                      });
                    },
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: animation,
                        child: child,
                      ),
                      child: Container(
                        key: ValueKey<bool>(showingBack),
                        width: 320,
                        height: 420,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF60A5FA), Color(0xFF3B82F6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x332563EB),
                              blurRadius: 18,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!showingBack) ...[
                              Text(
                                flashCard.emoji,
                                style: const TextStyle(fontSize: 120),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Tap to reveal name',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 20,
                                ),
                              ),
                            ] else ...[
                              const Icon(
                                Icons.lightbulb_rounded,
                                size: 72,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                flashCard.name,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 44,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _currentIndex > 0
                      ? () => _goToIndex(_currentIndex - 1)
                      : null,
                  icon: const Icon(Icons.arrow_back_ios_new),
                  label: const Text('Prev'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _currentIndex < _cards.length - 1
                      ? () => _goToIndex(_currentIndex + 1)
                      : null,
                  icon: const Icon(Icons.arrow_forward_ios),
                  label: const Text('Next'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _finishSession,
              icon: _isSubmitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: const Text('Finish Session'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Card ${_currentIndex + 1} of ${_cards.length} • ${card.name}',
            style: const TextStyle(
              color: Color(0xFF4B5563),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlashCard {
  final String name;
  final String emoji;

  const _FlashCard({
    required this.name,
    required this.emoji,
  });
}
