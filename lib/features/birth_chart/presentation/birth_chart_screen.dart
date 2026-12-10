import 'dart:math' as math;

import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/models/zodiac_sign.dart';
import 'package:astralia/shared/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class BirthChartScreen extends ConsumerWidget {
  const BirthChartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final birth = ref.watch(profileProvider).birthDate;
    final sun = birth == null ? null : ZodiacSign.fromBirth(birth);
    return Scaffold(
      appBar: AppBar(title: Text(l.birthChart)),
      body: SectionFrame(
        title: l.birthChart,
        subtitle: l.birthChartIntro,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: SizedBox(
                width: 270,
                height: 270,
                child: CustomPaint(
                  painter: _ZodiacWheelPainter(),
                  child: Center(
                    child: Text(
                      sun?.symbol ?? '✦',
                      style: const TextStyle(
                        fontSize: 58,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      l.sunSign,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      sun == null
                          ? l.addBirthDateInProfile
                          : '${sun.symbol} ${sun.name(l.localeName)}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l.birthChartComingSoon,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZodiacWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * .47;
    final paint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, radius * .62, paint);
    for (var i = 0; i < 12; i++) {
      final angle = -math.pi / 2 + i * math.pi / 6;
      canvas.drawLine(
        center + Offset(math.cos(angle), math.sin(angle)) * radius * .62,
        center + Offset(math.cos(angle), math.sin(angle)) * radius,
        paint,
      );
      final glyph = ZodiacSign.values[i].symbol;
      final painter = TextPainter(
        text: TextSpan(
          text: glyph,
          style: const TextStyle(color: AppColors.goldLight, fontSize: 19),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final point =
          center +
          Offset(
                math.cos(angle + math.pi / 12),
                math.sin(angle + math.pi / 12),
              ) *
              radius *
              .80;
      painter.paint(
        canvas,
        point - Offset(painter.width / 2, painter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
