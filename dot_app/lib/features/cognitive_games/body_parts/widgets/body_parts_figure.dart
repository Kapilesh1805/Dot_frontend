import 'package:dot_app/features/cognitive_games/body_parts/models/body_parts_models.dart';
import 'package:flutter/material.dart';

class BodyPartsFigure extends StatelessWidget {
  final List<BodyPartHotspot> hotspots;
  final String targetPartKey;
  final String? selectedPartKey;
  final bool showResult;
  final ValueChanged<String> onPartTap;

  const BodyPartsFigure({
    super.key,
    required this.hotspots,
    required this.targetPartKey,
    required this.selectedPartKey,
    required this.showResult,
    required this.onPartTap,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.72,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEFF6FF), Color(0xFFF5F3FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        padding: const EdgeInsets.all(14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            return Stack(
              children: [
                _buildCharacterBase(width, height),
                ...hotspots.map((hotspot) {
                  final size = width * hotspot.sizeFactor;
                  return Positioned(
                    left: hotspot.leftFactor * width,
                    top: hotspot.topFactor * height,
                    child: Semantics(
                      button: true,
                      label: 'Touch ${hotspot.semanticLabel}',
                      child: GestureDetector(
                        onTap: () => onPartTap(hotspot.partKey),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            color: _fillColorFor(hotspot.partKey),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _borderColorFor(hotspot.partKey),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }

  Color _fillColorFor(String partKey) {
    if (!showResult && targetPartKey == partKey) {
      return const Color(0xFFDBEAFE);
    }
    if (showResult && selectedPartKey == partKey && selectedPartKey == targetPartKey) {
      return const Color(0xFFBBF7D0);
    }
    if (showResult && selectedPartKey == partKey && selectedPartKey != targetPartKey) {
      return const Color(0xFFFED7AA);
    }
    if (showResult && targetPartKey == partKey) {
      return const Color(0xFFDCFCE7);
    }
    return Colors.white.withOpacity(0.01);
  }

  Color _borderColorFor(String partKey) {
    if (!showResult && targetPartKey == partKey) {
      return const Color(0xFF3B82F6);
    }
    if (showResult && selectedPartKey == partKey && selectedPartKey == targetPartKey) {
      return const Color(0xFF16A34A);
    }
    if (showResult && selectedPartKey == partKey && selectedPartKey != targetPartKey) {
      return const Color(0xFFEA580C);
    }
    if (showResult && targetPartKey == partKey) {
      return const Color(0xFF22C55E);
    }
    return const Color(0xFFCBD5E1);
  }

  Widget _buildCharacterBase(double width, double height) {
    final skin = const Color(0xFFFFE0BD);
    final shirt = const Color(0xFF60A5FA);
    final pants = const Color(0xFF1E3A8A);

    return Stack(
      children: [
        Positioned(
          left: width * 0.34,
          top: height * 0.04,
          child: Container(
            width: width * 0.32,
            height: width * 0.32,
            decoration: BoxDecoration(
              color: skin,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Positioned(
          left: width * 0.36,
          top: height * 0.28,
          child: Container(
            width: width * 0.28,
            height: height * 0.36,
            decoration: BoxDecoration(
              color: shirt,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        Positioned(
          left: width * 0.2,
          top: height * 0.34,
          child: Container(
            width: width * 0.15,
            height: height * 0.3,
            decoration: BoxDecoration(
              color: skin,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
        Positioned(
          left: width * 0.65,
          top: height * 0.34,
          child: Container(
            width: width * 0.15,
            height: height * 0.3,
            decoration: BoxDecoration(
              color: skin,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
        Positioned(
          left: width * 0.38,
          top: height * 0.62,
          child: Container(
            width: width * 0.11,
            height: height * 0.29,
            decoration: BoxDecoration(
              color: pants,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        Positioned(
          left: width * 0.51,
          top: height * 0.62,
          child: Container(
            width: width * 0.11,
            height: height * 0.29,
            decoration: BoxDecoration(
              color: pants,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }
}
