import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/data/providers/auth_provider.dart';
import '../../data/services/activity_service.dart';
import '../widgets/game_scaffold.dart';

class ColoringGameScreen extends StatefulWidget {
  const ColoringGameScreen({super.key});

  @override
  State<ColoringGameScreen> createState() => _ColoringGameScreenState();
}

class _ColoringGameScreenState extends State<ColoringGameScreen> {
  final ActivityService _activityService = ActivityService();

  final List<List<int>> _regionGrid = const [
    [0, 0, 1, 1, 1, 1, 1, 1, 0, 0],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [1, 1, 2, 2, 2, 2, 2, 2, 1, 1],
    [1, 1, 2, 3, 3, 3, 3, 2, 1, 1],
    [1, 1, 2, 3, 4, 4, 3, 2, 1, 1],
    [1, 1, 2, 3, 4, 4, 3, 2, 1, 1],
    [1, 1, 2, 3, 3, 3, 3, 2, 1, 1],
    [1, 1, 2, 2, 2, 2, 2, 2, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 0, 1, 1, 1, 1, 1, 1, 0, 0],
  ];

  final List<Color> _palette = const [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.purple,
    Colors.orange,
    Colors.pink,
  ];

  final List<Map<int, Color>> _history = <Map<int, Color>>[];
  final Map<int, Color> _filledRegions = <int, Color>{};
  late final Set<int> _fillableRegions;

  Color _selectedColor = Colors.red;
  int _attempts = 0;
  bool _completed = false;
  bool _submitted = false;
  DateTime _startTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fillableRegions = _regionGrid
        .expand((row) => row)
        .where((id) => id > 0)
        .toSet();
  }

  void _handleTap(Offset localPosition, Size size) async {
    if (_completed) return;
    final rows = _regionGrid.length;
    final cols = _regionGrid.first.length;
    final cellSize = size.width / cols;

    final col = (localPosition.dx / cellSize).floor();
    final row = (localPosition.dy / cellSize).floor();
    if (row < 0 || row >= rows || col < 0 || col >= cols) return;

    final regionId = _regionGrid[row][col];
    if (regionId <= 0) return;

    _history.add(Map<int, Color>.from(_filledRegions));
    _floodFillRegion(row, col, regionId);
    _attempts++;

    if (_fillableRegions.every((id) => _filledRegions.containsKey(id))) {
      setState(() => _completed = true);
      await _submitScoreIfNeeded();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Beautiful coloring!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      setState(() {});
    }
  }

  void _floodFillRegion(int startRow, int startCol, int regionId) {
    final rows = _regionGrid.length;
    final cols = _regionGrid.first.length;
    final visited = List.generate(rows, (_) => List<bool>.filled(cols, false));
    final queue = Queue<PointCell>()..add(PointCell(startRow, startCol));

    while (queue.isNotEmpty) {
      final cell = queue.removeFirst();
      if (cell.row < 0 || cell.row >= rows || cell.col < 0 || cell.col >= cols) {
        continue;
      }
      if (visited[cell.row][cell.col]) continue;
      visited[cell.row][cell.col] = true;
      if (_regionGrid[cell.row][cell.col] != regionId) continue;

      _filledRegions[regionId] = _selectedColor;

      queue.add(PointCell(cell.row - 1, cell.col));
      queue.add(PointCell(cell.row + 1, cell.col));
      queue.add(PointCell(cell.row, cell.col - 1));
      queue.add(PointCell(cell.row, cell.col + 1));
    }
  }

  Future<void> _submitScoreIfNeeded() async {
    if (_submitted) return;
    _submitted = true;
    final childId = context.read<AuthProvider>().userId;
    final timeSpent = DateTime.now().difference(_startTime).inSeconds.clamp(1, 3600);
    final accuracy = _attempts == 0
        ? 0.0
        : (_fillableRegions.length / _attempts).clamp(0, 1) * 100;
    final score = ((_fillableRegions.length * 15) - (_attempts - _fillableRegions.length)).clamp(0, 100);

    if (childId != null && childId.isNotEmpty) {
      await _activityService.submitGameScore(
        childId: childId,
        gameType: 'coloring',
        score: score,
        accuracy: accuracy,
        timeSpent: timeSpent,
        attempts: _attempts,
        correctAnswers: _filledRegions.length,
      );
    }
  }

  void _undo() {
    if (_history.isEmpty) return;
    final previous = _history.removeLast();
    setState(() {
      _filledRegions
        ..clear()
        ..addAll(previous);
      _completed = false;
      _submitted = false;
    });
  }

  void _clear() {
    setState(() {
      _filledRegions.clear();
      _history.clear();
      _completed = false;
      _attempts = 0;
      _submitted = false;
      _startTime = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Coloring',
      child: Column(
        children: [
          const Text(
            'Choose a color and tap the picture',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _palette.map((color) {
              final selected = _selectedColor == color;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = color),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? Colors.black : Colors.white,
                      width: selected ? 3 : 2,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size.square(constraints.maxWidth);
                  return GestureDetector(
                    onTapDown: (details) => _handleTap(details.localPosition, size),
                    child: CustomPaint(
                      size: size,
                      painter: _ColoringPainter(
                        regionGrid: _regionGrid,
                        filledRegions: _filledRegions,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (_completed)
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.5, end: 1),
              duration: const Duration(milliseconds: 360),
              curve: Curves.elasticOut,
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Completed!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _undo,
                  icon: const Icon(Icons.undo),
                  label: const Text('Undo'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _clear,
                  icon: const Icon(Icons.clear_all),
                  label: const Text('Clear'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0EA5E9),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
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

class _ColoringPainter extends CustomPainter {
  final List<List<int>> regionGrid;
  final Map<int, Color> filledRegions;

  _ColoringPainter({
    required this.regionGrid,
    required this.filledRegions,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rows = regionGrid.length;
    final cols = regionGrid.first.length;
    final cellSize = size.width / cols;

    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFF111827);

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final regionId = regionGrid[r][c];
        if (regionId <= 0) {
          paint.color = const Color(0xFFE5E7EB);
        } else {
          paint.color = filledRegions[regionId] ?? Colors.white;
        }
        final rect = Rect.fromLTWH(
          c * cellSize,
          r * cellSize,
          cellSize,
          cellSize,
        );
        canvas.drawRect(rect, paint);
        canvas.drawRect(rect, borderPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ColoringPainter oldDelegate) {
    return oldDelegate.filledRegions != filledRegions;
  }
}

class PointCell {
  final int row;
  final int col;

  PointCell(this.row, this.col);
}
