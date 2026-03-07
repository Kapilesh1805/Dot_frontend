import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/data/providers/auth_provider.dart';
import '../../data/services/activity_service.dart';
import '../widgets/game_scaffold.dart';

class PuzzlesGameScreen extends StatefulWidget {
  const PuzzlesGameScreen({super.key});

  @override
  State<PuzzlesGameScreen> createState() => _PuzzlesGameScreenState();
}

class _PuzzlesGameScreenState extends State<PuzzlesGameScreen> {
  final ActivityService _activityService = ActivityService();
  final List<int> _correctOrder = List<int>.generate(9, (i) => i);
  late List<int> _trayPieces;
  final List<int?> _placed = List<int?>.filled(9, null);

  int _attempts = 0;
  int _correctPlacements = 0;
  bool _completed = false;
  DateTime _startTime = DateTime.now();
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _trayPieces = List<int>.from(_correctOrder)..shuffle(Random());
  }

  void _reset() {
    _trayPieces = List<int>.from(_correctOrder)..shuffle(Random());
    for (var i = 0; i < _placed.length; i++) {
      _placed[i] = null;
    }
    _attempts = 0;
    _correctPlacements = 0;
    _completed = false;
    _submitted = false;
    _startTime = DateTime.now();
    setState(() {});
  }

  Future<void> _submitScoreIfNeeded() async {
    if (_submitted) return;
    _submitted = true;

    final childId = context.read<AuthProvider>().userId;
    final seconds = DateTime.now().difference(_startTime).inSeconds.clamp(1, 3600);
    final accuracy = _attempts == 0
        ? 100.0
        : (_correctPlacements / _attempts).clamp(0, 1) * 100;
    final score = ((_correctPlacements * 12) - (_attempts - _correctPlacements)).clamp(0, 100);

    if (childId != null && childId.isNotEmpty) {
      await _activityService.submitGameScore(
        childId: childId,
        gameType: 'puzzles',
        score: score,
        accuracy: accuracy,
        timeSpent: seconds,
        attempts: _attempts,
        correctAnswers: _correctPlacements,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Puzzles',
      child: Column(
        children: [
          const Text(
            'Drag each piece into the correct square',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _InfoChip(label: 'Placed', value: '$_correctPlacements/9'),
              const SizedBox(width: 8),
              _InfoChip(label: 'Attempts', value: '$_attempts'),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 9,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  final placedPiece = _placed[index];
                  return DragTarget<int>(
                    onWillAcceptWithDetails: (_) => !_completed && placedPiece == null,
                    onAcceptWithDetails: (details) async {
                      if (_completed || _placed[index] != null) return;
                      final piece = details.data;
                      _attempts++;
                      if (piece == _correctOrder[index]) {
                        setState(() {
                          _placed[index] = piece;
                          _trayPieces.remove(piece);
                          _correctPlacements++;
                          _completed = _correctPlacements == _correctOrder.length;
                        });
                        if (_completed) {
                          await _submitScoreIfNeeded();
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Puzzle complete! Great work!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } else {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Try another position'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      }
                      setState(() {});
                    },
                    builder: (context, _, __) {
                      final bool isCorrectCell = placedPiece != null;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        decoration: BoxDecoration(
                          color: isCorrectCell ? const Color(0xFF34D399) : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCorrectCell ? const Color(0xFF059669) : const Color(0xFFD1D5DB),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: placedPiece == null
                              ? Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: Color(0xFF9CA3AF),
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : Text(
                                  _emojiForPiece(placedPiece),
                                  style: const TextStyle(fontSize: 38),
                                ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _trayPieces.map((piece) {
                return Draggable<int>(
                  data: piece,
                  feedback: _PuzzlePieceChip(
                    emoji: _emojiForPiece(piece),
                    dragging: true,
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.35,
                    child: _PuzzlePieceChip(emoji: _emojiForPiece(piece)),
                  ),
                  child: _PuzzlePieceChip(emoji: _emojiForPiece(piece)),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.replay),
              label: const Text('Restart Puzzle'),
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
    );
  }

  String _emojiForPiece(int piece) {
    const emojis = ['🏠', '🌳', '☀️', '🚗', '🐶', '⚽', '🍎', '⭐', '🎈'];
    return emojis[piece % emojis.length];
  }
}

class _PuzzlePieceChip extends StatelessWidget {
  final String emoji;
  final bool dragging;

  const _PuzzlePieceChip({
    required this.emoji,
    this.dragging = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: dragging ? const Color(0xFF93C5FD) : const Color(0xFF60A5FA),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x332563EB),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 30))),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({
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
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: Color(0xFF1F2937),
        ),
      ),
    );
  }
}
