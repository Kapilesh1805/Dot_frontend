import 'package:flutter/material.dart';

class NumberQuantityCard extends StatelessWidget {
  final int count;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final bool showResult;
  final bool isCorrectAnswer;
  final VoidCallback onTap;

  const NumberQuantityCard({
    super.key,
    required this.count,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.showResult,
    required this.isCorrectAnswer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color background = const Color(0xFFF8FAFC);
    Color border = const Color(0xFFE2E8F0);

    if (showResult && isCorrectAnswer) {
      background = const Color(0xFFDCFCE7);
      border = const Color(0xFF22C55E);
    } else if (showResult && isSelected && !isCorrectAnswer) {
      background = const Color(0xFFFFEDD5);
      border = const Color(0xFFF97316);
    } else if (isSelected) {
      background = const Color(0xFFEEF2FF);
      border = const Color(0xFF6366F1);
    }

    final iconSize = count <= 10 ? 18.0 : 14.0;
    final visibleCount = count.clamp(1, 20);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: List.generate(
                  visibleCount,
                  (_) => Icon(icon, size: iconSize, color: color),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
