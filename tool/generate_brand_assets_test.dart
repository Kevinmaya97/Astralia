// Run with: flutter test tool/generate_brand_assets_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const _dark = ui.Color(0xFF090713);
const _gold = ui.Color(0xFFD4AF37);
const _light = ui.Color(0xFFF5D98B);

Future<ui.Image> _render(bool background) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  if (background) {
    canvas.drawRect(
      const ui.Rect.fromLTWH(0, 0, 1024, 1024),
      ui.Paint()
        ..shader = ui.Gradient.radial(const ui.Offset(512, 480), 740, const [
          ui.Color(0xFF24143D),
          _dark,
        ]),
    );
  } else {
    canvas.translate(512, 512);
    canvas.scale(.86);
    canvas.translate(-512, -512);
  }
  final ring = ui.Paint()
    ..color = _gold.withValues(alpha: .60)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 12
    ..isAntiAlias = true;
  canvas.drawCircle(const ui.Offset(512, 512), 345, ring);

  final outer = ui.Path()..addOval(const ui.Rect.fromLTWH(320, 268, 415, 495));
  final inner = ui.Path()..addOval(const ui.Rect.fromLTWH(425, 205, 418, 497));
  final crescent = ui.Path.combine(ui.PathOperation.difference, outer, inner);
  canvas.drawPath(
    crescent,
    ui.Paint()
      ..shader = ui.Gradient.linear(
        const ui.Offset(325, 300),
        const ui.Offset(690, 760),
        const [_light, _gold, ui.Color(0xFF8D641E)],
        const [0, .55, 1],
      )
      ..isAntiAlias = true,
  );

  void star(double x, double y, double radius) {
    final path = ui.Path()
      ..moveTo(x, y - radius)
      ..quadraticBezierTo(x + radius * .18, y - radius * .18, x + radius, y)
      ..quadraticBezierTo(x + radius * .18, y + radius * .18, x, y + radius)
      ..quadraticBezierTo(x - radius * .18, y + radius * .18, x - radius, y)
      ..quadraticBezierTo(x - radius * .18, y - radius * .18, x, y - radius)
      ..close();
    canvas.drawPath(path, ui.Paint()..color = _light);
  }

  star(653, 383, 53);
  star(720, 534, 23);
  star(607, 645, 18);
  final dot = ui.Paint()..color = _light.withValues(alpha: .9);
  canvas.drawCircle(const ui.Offset(304, 358), 7, dot);
  canvas.drawCircle(const ui.Offset(756, 295), 6, dot);
  canvas.drawCircle(const ui.Offset(341, 700), 5, dot);
  canvas.drawCircle(const ui.Offset(794, 665), 7, dot);
  return recorder.endRecording().toImage(1024, 1024);
}

Future<void> _writeScaled(ui.Image source, String path, int size) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawImageRect(
    source,
    const ui.Rect.fromLTWH(0, 0, 1024, 1024),
    ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
    ui.Paint()..filterQuality = ui.FilterQuality.high,
  );
  final image = await recorder.endRecording().toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(path).writeAsBytes(data!.buffer.asUint8List());
  image.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('generate the Astralia icon and native splash assets', () async {
    final icon = await _render(true);
    final foreground = await _render(false);
    const androidSizes = {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };
    for (final entry in androidSizes.entries) {
      await _writeScaled(
        icon,
        'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
        entry.value,
      );
    }
    await _writeScaled(
      foreground,
      'android/app/src/main/res/drawable-nodpi/ic_launcher_foreground.png',
      432,
    );
    await _writeScaled(
      foreground,
      'android/app/src/main/res/drawable-nodpi/launch_mark.png',
      168,
    );

    final contents = jsonDecode(
      await File('ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json')
          .readAsString(),
    ) as Map<String, dynamic>;
    for (final item in contents['images'] as List) {
      final spec = item as Map<String, dynamic>;
      final base = double.parse((spec['size'] as String).split('x').first);
      final scale = double.parse((spec['scale'] as String).replaceAll('x', ''));
      await _writeScaled(
        icon,
        'ios/Runner/Assets.xcassets/AppIcon.appiconset/${spec['filename']}',
        (base * scale).round(),
      );
    }
    for (final scale in [1, 2, 3]) {
      await _writeScaled(
        foreground,
        'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage${scale == 1 ? '' : '@${scale}x'}.png',
        168 * scale,
      );
    }
    icon.dispose();
    foreground.dispose();
  });
}
