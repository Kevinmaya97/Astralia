import 'dart:math' as math;

import 'package:astralia/app/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class CosmicBackground extends StatelessWidget {
  const CosmicBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(-0.65, -0.9),
        radius: 1.5,
        colors: [AppColors.violetDeep, AppColors.background],
      ),
    ),
    child: CustomPaint(painter: _StarsPainter(), child: child),
  );
}

class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint = Paint();
    for (var i = 0; i < 84; i++) {
      paint.color = (i % 7 == 0 ? AppColors.goldLight : AppColors.text)
          .withValues(alpha: i % 5 == 0 ? 0.5 : 0.18);
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        i % 9 == 0 ? 1.6 : 0.7,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
