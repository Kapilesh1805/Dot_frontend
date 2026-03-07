import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/data/providers/auth_provider.dart';
import '../../data/services/activity_service.dart';
import '../widgets/game_scaffold.dart';

class MatchingGameScreen extends StatefulWidget {
  const MatchingGameScreen({super.key});

  @override
  State<MatchingGameScreen> createState() => _MatchingGameScreenState();
}

class _MatchingGameScreenState extends State<MatchingGameScreen> {
  final ActivityService _activityService = ActivityService();
  final List<String> _symbols = const ['🍎', '🚗', '🐶', '⭐', '⚽', '🐟', '🌳', '🧩'];
  late List<_MemoryCard> _cards;
  Timer? _timer;

  int _seconds = 0;
  int _attempts = 0;
  int _matches = 0;
  bool _busy = false;
  int? _firstIndex;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _setupCards();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setupCards() {
    final all = <_MemoryCard>[
      for (final symbol in _symbols) _MemoryCard(symbol: symbol),
      for (final symbol in _symbols) _MemoryCard(symbol: symbol),
    ]..shuffle(Random());
    _cards = all;
  }

  Future<void> _onCardTap(int index) async {
    if (_busy || _cards[index].isFaceUp || _cards[index].isMatched) return;

    setState(() => _cards[index].isFaceUp = true);

    if (_firstIndex == null) {
      _firstIndex = index;
      return;
    }

    _attempts++;
    final first = _firstIndex!;
    _firstIndex = null;
    _busy = true;

    if (_cards[first].symbol == _cards[index].symbol) {
      setState(() {
        _cards[first].isMatched = true;
        _cards[index].isMatched = true;
        _matches++;
      });
      _busy = false;
      if (_matches == _symbols.length) {
        await _submitScore();
      }
      return;
    }

    await Future.delayed(const Duration(milliseconds: 620));
    if (!mounted) return;
    setState(() {
      _cards[first].isFaceUp = false;
      _cards[index].isFaceUp = false;
    });
    _busy = false;
  }

  Future<void> _submitScore() async {
    if (_submitting) return;
    _submitting = true;

    final childId = context.read<AuthProvider>().userId;
    final correctAnswers = _matches;
    final accuracy = _attempts == 0
        ? 100.0
        : (correctAnswers / _attempts).clamp(0, 1) * 100;
    final score = max(0, (correctAnswers * 12) - (_seconds ~/ 2));

    if (childId != null && childId.isNotEmpty) {
      await _activityService.submitGameScore(
        childId: childId,
        gameType: 'matching',
        score: score,
        accuracy: accuracy,
        timeSpent: _seconds,
        attempts: _attempts,
        correctAnswers: correctAnswers,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Awesome! Completed in $_seconds sec'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _restart() {
    setState(() {
      _setupCards();
      _attempts = 0;
      _matches = 0;
      _seconds = 0;
      _firstIndex = null;
      _busy = false;
      _submitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Matching Game',
      child: Column(
        children: [
          Row(
            children: [
              _StatChip(label: 'Time', value: '${_seconds}s'),
              const SizedBox(width: 8),
              _StatChip(label: 'Attempts', value: '$_attempts'),
              const SizedBox(width: 8),
              _StatChip(label: 'Pairs', value: '$_matches/8'),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.refresh),
                label: const Text('Restart'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(120, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              itemCount: _cards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final card = _cards[index];
                final open = card.isFaceUp || card.isMatched;
                return GestureDetector(
                  onTap: () => _onCardTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    decoration: BoxDecoration(
                      color: open ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x332563EB),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        open ? card.symbol : '?',
                        style: TextStyle(
                          fontSize: open ? 36 : 42,
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoryCard {
  final String symbol;
  bool isFaceUp;
  bool isMatched;

  _MemoryCard({
    required this.symbol,
    this.isFaceUp = false,
    this.isMatched = false,
  });
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: Color(0xFF4B5563),
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF111827),
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
