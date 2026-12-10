import 'dart:math' as math;

import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/features/tarot/data/tarot_repository.dart';
import 'package:material_ui/material_ui.dart';

class TarotCardVisual extends StatelessWidget {
  const TarotCardVisual({
    required this.card,
    this.faceUp = true,
    this.reversed = false,
    super.key,
  });

  final TarotCardData card;
  final bool faceUp;
  final bool reversed;

  @override
  Widget build(BuildContext context) {
    final glyph = card.isMajor
        ? const [
            '✦',
            '☿',
            '☽',
            '♀',
            '♜',
            '✧',
            '♡',
            '☼',
            '♌',
            '✶',
            '◎',
            '⚖',
            '◇',
            '☥',
            '♾',
            '⛓',
            '⚡',
            '☆',
            '☾',
            '☀',
            '♢',
            '◉',
          ][card.id]
        : const ['♧', '⚔', '✢', '◈'][(card.id - 22) ~/ 14];
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.goldLight, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.violetDeep, AppColors.background],
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: _TarotPatternPainter(card.id, faceUp),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  faceUp ? '${card.id + 1}' : '✦',
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 12,
                  ),
                ),
                if (faceUp)
                  Transform.rotate(
                    angle: reversed ? math.pi : 0,
                    child: Text(
                      glyph,
                      style: const TextStyle(
                        color: AppColors.goldLight,
                        fontSize: 56,
                      ),
                    ),
                  )
                else
                  const Icon(
                    Icons.nights_stay_rounded,
                    color: AppColors.goldLight,
                    size: 50,
                  ),
                Text(
                  faceUp ? card.name : 'ASTRALIA',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TarotPatternPainter extends CustomPainter {
  _TarotPatternPainter(this.id, this.faceUp);
  final int id;
  final bool faceUp;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final line = Paint()
      ..color = AppColors.gold.withValues(alpha: .34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final radius = size.width * .39;
    canvas.drawCircle(center, radius, line);
    canvas.drawCircle(center, radius * .72, line);
    final points = faceUp ? 5 + id % 5 : 8;
    for (var i = 0; i < points; i++) {
      final angle = 2 * math.pi * i / points - math.pi / 2;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawLine(center, point, line);
      canvas.drawCircle(point, 2.2, Paint()..color = AppColors.goldLight);
    }
    canvas.drawRect(
      Rect.fromLTWH(7, 7, size.width - 14, size.height - 14),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant _TarotPatternPainter oldDelegate) =>
      id != oldDelegate.id || faceUp != oldDelegate.faceUp;
}
