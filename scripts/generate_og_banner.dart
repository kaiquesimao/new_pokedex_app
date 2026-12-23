import 'dart:io';

// Dev-only asset generator script reusing the transitive `image` package.
// ignore: depend_on_referenced_packages
import 'package:image/image.dart' as img;

/// Generates a 1200x630 Open Graph social sharing banner at `web/icons/og-banner.png`.
///
/// Run from repository root:
///   dart run scripts/generate_og_banner.dart
void main() {
  const width = 1200;
  const height = 630;

  final canvas = img.Image(width: width, height: height);

  // Diagonal gradient from #0D1B2A (top-left) to #162B42 (bottom-right) with subtle blue glow.
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final t = (x / width * 0.6 + y / height * 0.4).clamp(0.0, 1.0);
      var r = 13 + (22 - 13) * t;
      var g = 27 + (43 - 27) * t;
      var b = 42 + (66 - 42) * t;

      // Soft radial glow behind the centered app icon.
      final dx = (x - width / 2) / 360.0;
      final dy = (y - (height / 2 - 42)) / 240.0;
      final distSq = dx * dx + dy * dy;
      if (distSq < 1.0) {
        final glow = (1.0 - distSq) * (1.0 - distSq);
        r += 48 * glow;
        g += 92 * glow;
        b += 165 * glow;
      }

      canvas.setPixelRgba(
        x,
        y,
        r.round().clamp(0, 255),
        g.round().clamp(0, 255),
        b.round().clamp(0, 255),
        255,
      );
    }
  }

  // Subtle decorative bottom accent bar (#3B82F6).
  for (var y = height - 8; y < height; y++) {
    for (var x = 0; x < width; x++) {
      canvas.setPixelRgba(x, y, 59, 130, 246, 255);
    }
  }

  final iconFile = File('web/icons/Icon-512.png');
  if (!iconFile.existsSync()) {
    stderr.writeln('Missing web/icons/Icon-512.png');
    exitCode = 1;
    return;
  }
  final iconSrc = img.decodePng(iconFile.readAsBytesSync());
  if (iconSrc == null) {
    stderr.writeln('Failed to decode web/icons/Icon-512.png');
    exitCode = 1;
    return;
  }

  const iconSize = 260;
  final resizedIcon = img.copyResize(
    iconSrc,
    width: iconSize,
    height: iconSize,
    interpolation: img.Interpolation.average,
  );
  const iconX = (width - iconSize) ~/ 2;
  const iconY = 92;
  img.compositeImage(canvas, resizedIcon, dstX: iconX, dstY: iconY);

  final brandingCandidates = [
    File('web/splash/img/branding-dark-4x.png'),
    File('web/splash/img/branding-4x.png'),
  ];
  for (final candidate in brandingCandidates) {
    if (!candidate.existsSync()) continue;
    final brandSrc = img.decodePng(candidate.readAsBytesSync());
    if (brandSrc == null) continue;
    const targetW = 460;
    final targetH = (brandSrc.height * (targetW / brandSrc.width)).round();
    final resizedBrand = img.copyResize(
      brandSrc,
      width: targetW,
      height: targetH,
      interpolation: img.Interpolation.average,
    );
    const brandX = (width - targetW) ~/ 2;
    const brandY = 390;
    img.compositeImage(canvas, resizedBrand, dstX: brandX, dstY: brandY);
    break;
  }

  final outFile = File('web/icons/og-banner.png');
  outFile.parent.createSync(recursive: true);
  outFile.writeAsBytesSync(img.encodePng(canvas));
  stdout.writeln(
    'Generated ${outFile.path} (${canvas.width}x${canvas.height}, ${outFile.lengthSync()} bytes)',
  );
}
