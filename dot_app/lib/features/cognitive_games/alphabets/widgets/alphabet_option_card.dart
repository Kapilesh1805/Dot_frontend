import 'package:dot_app/features/cognitive_games/alphabets/models/alphabet_models.dart';
import 'package:flutter/material.dart';

class AlphabetOptionCard extends StatelessWidget {
  final AlphabetOption option;
  final bool isSelected;
  final bool showResult;
  final bool isCorrectAnswer;
  final VoidCallback onTap;

  const AlphabetOptionCard({
    super.key,
    required this.option,
    required this.isSelected,
    required this.showResult,
    required this.isCorrectAnswer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color background = option.color.withOpacity(0.12);
    Color border = option.color.withOpacity(0.35);

    if (showResult && isCorrectAnswer) {
      background = const Color(0xFFDCFCE7);
      border = const Color(0xFF22C55E);
    } else if (showResult && isSelected && !isCorrectAnswer) {
      background = const Color(0xFFFFEDD5);
      border = const Color(0xFFF97316);
    } else if (isSelected) {
      background = option.color.withOpacity(0.2);
      border = option.color;
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(option.icon, size: 52, color: const Color(0xFF0F172A)),
              const SizedBox(height: 8),
              Text(
                option.label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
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
