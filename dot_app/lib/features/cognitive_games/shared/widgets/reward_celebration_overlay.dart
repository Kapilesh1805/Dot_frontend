import 'package:flutter/material.dart';

class RewardCelebrationOverlay extends StatelessWidget {
  final int burstSeed;

  const RewardCelebrationOverlay({
    super.key,
    required this.burstSeed,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          const colors = <Color>[
            Color(0xFFF59E0B),
            Color(0xFF10B981),
            Color(0xFF3B82F6),
            Color(0xFFEF4444),
            Color(0xFF8B5CF6),
          ];

          return TweenAnimationBuilder<double>(
            key: ValueKey<int>(burstSeed),
            duration: const Duration(milliseconds: 900),
            tween: Tween<double>(begin: 0, end: 1),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              final opacity = (1 - (value * 1.15)).clamp(0.0, 1.0);
              return Opacity(
                opacity: opacity,
                child: Stack(
                  children: List.generate(16, (index) {
                    final unitX = _unit(index + 2, burstSeed);
                    final unitY = _unit(index + 13, burstSeed);
                    final drift = (_unit(index + 21, burstSeed) - 0.5) * 150;
                    final size = 14 + (_unit(index + 35, burstSeed) * 14);
                    final left = (unitX * width) + (drift * value);
                    final top = -30 + ((height * (0.2 + (unitY * 0.55))) * value);
                    final icon = index.isEven ? Icons.star_rounded : Icons.circle;

                    return Positioned(
                      left: left.clamp(0, width - size),
                      top: top,
                      child: Transform.rotate(
                        angle: (_unit(index + 44, burstSeed) - 0.5) * value * 1.5,
                        child: Icon(
                          icon,
                          size: size,
                          color: colors[index % colors.length],
                        ),
                      ),
                    );
                  }),
                ),
              );
            },
          );
        },
      ),
    );
  }

  double _unit(int i, int seed) {
    final value = ((i * 37) + (seed * 17)) % 100;
    return value / 100;
  }
}
