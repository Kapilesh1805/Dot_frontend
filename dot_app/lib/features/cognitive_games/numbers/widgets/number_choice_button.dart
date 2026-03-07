import 'package:flutter/material.dart';

class NumberChoiceButton extends StatelessWidget {
  final int value;
  final bool isSelected;
  final bool showResult;
  final bool isCorrectAnswer;
  final VoidCallback onTap;

  const NumberChoiceButton({
    super.key,
    required this.value,
    required this.isSelected,
    required this.showResult,
    required this.isCorrectAnswer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color background = const Color(0xFFEFF6FF);
    Color border = const Color(0xFF93C5FD);
    Color textColor = const Color(0xFF1D4ED8);

    if (showResult && isCorrectAnswer) {
      background = const Color(0xFFDCFCE7);
      border = const Color(0xFF22C55E);
      textColor = const Color(0xFF166534);
    } else if (showResult && isSelected && !isCorrectAnswer) {
      background = const Color(0xFFFFEDD5);
      border = const Color(0xFFF97316);
      textColor = const Color(0xFF9A3412);
    } else if (isSelected) {
      background = const Color(0xFFDBEAFE);
      border = const Color(0xFF2563EB);
      textColor = const Color(0xFF1D4ED8);
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 2),
          ),
          child: Center(
            child: Text(
              value.toString(),
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
