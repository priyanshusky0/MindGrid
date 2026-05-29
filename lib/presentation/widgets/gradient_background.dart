import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Warm "aurora" backdrop used by hero screens (splash, onboarding, home,
/// win-state). Layers large soft colour glows, a faint puzzle-grid texture and
/// a gentle vignette over the scaffold for depth — atmosphere, not flat fill.
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child, this.intensity = 1.0});

  final Widget child;

  /// 0 = nearly flat (matches scaffold), 1 = full ambient glow.
  final double intensity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = Theme.of(context).scaffoldBackgroundColor;
    final a = intensity;

    return Stack(
      children: [
        // Diagonal warm wash that tints the whole field.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(base, AppColors.ember, (isDark ? 0.10 : 0.06) * a)!,
                  base,
                  Color.lerp(base, AppColors.jade, (isDark ? 0.07 : 0.05) * a)!,
                ],
              ),
            ),
          ),
        ),
        // Ember bloom, upper-left.
        Positioned(
          top: -150,
          left: -90,
          child: _Glow(
            color: AppColors.ember,
            size: 420,
            opacity: (isDark ? 0.30 : 0.20) * a,
          ),
        ),
        // Rose bloom, upper-right.
        Positioned(
          top: -60,
          right: -120,
          child: _Glow(
            color: AppColors.rose,
            size: 360,
            opacity: (isDark ? 0.22 : 0.16) * a,
          ),
        ),
        // Jade whisper, lower-right — the single cool note for balance.
        Positioned(
          bottom: -180,
          right: -70,
          child: _Glow(
            color: AppColors.jade,
            size: 440,
            opacity: (isDark ? 0.20 : 0.14) * a,
          ),
        ),
        // Faint grid lines — a quiet nod to the puzzle board itself.
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _GridPainter(
                color: (isDark ? Colors.white : AppColors.lightOnSurface)
                    .withValues(alpha: (isDark ? 0.035 : 0.04) * a),
              ),
            ),
          ),
        ),
        // Soft vignette to focus the centre.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 1.1,
                  colors: [
                    Colors.transparent,
                    (isDark ? Colors.black : AppColors.lightOnSurface)
                        .withValues(alpha: (isDark ? 0.28 : 0.05) * a),
                  ],
                  stops: const [0.65, 1.0],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size, required this.opacity});
  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const step = 64.0;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}
