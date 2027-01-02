import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A single axis entry plotted on [PokemonStatsRadarChart].
@immutable
class const PokemonRadarStatEntry({
  required final String apiName,
  required final String label,
  required final int value,
  required final String valueText,
  final int? minValue,
}) {
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PokemonRadarStatEntry &&
        other.apiName == apiName &&
        other.label == label &&
        other.value == value &&
        other.valueText == valueText &&
        other.minValue == minValue;
  }

  @override
  int get hashCode => Object.hash(apiName, label, value, valueText, minValue);
}

/// Six-axis hexagon radar chart for Pokémon stats.
///
/// When entries supply a [PokemonRadarStatEntry.minValue] different from
/// [PokemonRadarStatEntry.value], both the outer (max) and inner (min) polygons
/// are rendered so users can inspect the IV/EV spread.
class const PokemonStatsRadarChart({
  required final List<PokemonRadarStatEntry> entries,
  required final int maxValue,
  super.key,
  final Color? accentColor,
  final double height = 250,
  final String? semanticsLabel,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final resolvedAccent = accentColor ?? theme.colorScheme.primary;
    final labelColor = theme.colorScheme.onSurface;
    final valueColor = theme.colorScheme.onSurface.withValues(alpha: 0.72);
    final gridColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.black.withValues(alpha: 0.10);
    final outerBgColor = isDark
        ? Colors.white.withValues(alpha: 0.03)
        : Colors.black.withValues(alpha: 0.025);

    final summary =
        semanticsLabel ??
        entries.map((entry) => '${entry.label} ${entry.valueText}').join(', ');

    final labelStyle =
        theme.textTheme.labelSmall?.copyWith(
          color: labelColor,
          fontWeight: FontWeight.w700,
          fontSize: 11,
          height: 1.15,
        ) ??
        TextStyle(
          color: labelColor,
          fontWeight: FontWeight.w700,
          fontSize: 11,
          height: 1.15,
        );

    final valueStyle =
        theme.textTheme.labelSmall?.copyWith(
          color: valueColor,
          fontWeight: FontWeight.w600,
          fontSize: 10.5,
          height: 1.15,
          fontFeatures: const [FontFeature.tabularFigures()],
        ) ??
        TextStyle(
          color: valueColor,
          fontWeight: FontWeight.w600,
          fontSize: 10.5,
          height: 1.15,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

    return Semantics(
      image: true,
      label: summary,
      child: ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: CustomPaint(
            painter: _PokemonStatsRadarPainter(
              entries: entries,
              maxValue: maxValue,
              accentColor: resolvedAccent,
              gridColor: gridColor,
              outerBackgroundColor: outerBgColor,
              surfaceColor: theme.colorScheme.surface,
              labelStyle: labelStyle,
              valueStyle: valueStyle,
              isDark: isDark,
              textDirection: Directionality.of(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _PokemonStatsRadarPainter extends CustomPainter {
  const new({
    required this.entries,
    required this.maxValue,
    required this.accentColor,
    required this.gridColor,
    required this.outerBackgroundColor,
    required this.surfaceColor,
    required this.labelStyle,
    required this.valueStyle,
    required this.isDark,
    required this.textDirection,
  });

  static const int _ringCount = 4;
  static const double _cos30 = 0.8660254037844386;

  final List<PokemonRadarStatEntry> entries;
  final int maxValue;
  final Color accentColor;
  final Color gridColor;
  final Color outerBackgroundColor;
  final Color surfaceColor;
  final TextStyle labelStyle;
  final TextStyle valueStyle;
  final bool isDark;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final count = entries.length;
    if (count < 3) return;

    final center = Offset(size.width / 2, size.height / 2);
    const verticalLabelSpace = 44.0;
    const horizontalLabelSpace = 72.0;
    final maxRadiusY = (size.height / 2) - verticalLabelSpace;
    final maxRadiusX = ((size.width / 2) - horizontalLabelSpace) / _cos30;
    final radius = math.min(maxRadiusX, maxRadiusY).clamp(40.0, 120.0);

    Offset pointAt(int index, double scale) {
      final angle = -math.pi / 2 + (2 * math.pi * index / count);
      return Offset(
        center.dx + math.cos(angle) * radius * scale,
        center.dy + math.sin(angle) * radius * scale,
      );
    }

    Path polygonForScales(List<double> scales) {
      final path = Path();
      for (var i = 0; i < count; i++) {
        final p = pointAt(i, scales[i]);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      return path..close();
    }

    // 1. Concentric hexagonal grid rings.
    final outerPath = polygonForScales(List<double>.filled(count, 1));
    canvas.drawPath(
      outerPath,
      Paint()
        ..color = outerBackgroundColor
        ..style = PaintingStyle.fill,
    );

    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (var ring = 1; ring <= _ringCount; ring++) {
      final ringScale = ring / _ringCount;
      canvas.drawPath(
        polygonForScales(List<double>.filled(count, ringScale)),
        gridPaint,
      );
    }

    // 2. Axis spokes.
    for (var i = 0; i < count; i++) {
      canvas.drawLine(center, pointAt(i, 1), gridPaint);
    }

    final safeMax = maxValue <= 0 ? 1 : maxValue;
    final maxScales = [
      for (final entry in entries) (entry.value / safeMax).clamp(0.0, 1.0),
    ];

    // 3. Outer (base or max) polygon.
    final maxPath = polygonForScales(maxScales);
    canvas
      ..drawPath(
        maxPath,
        Paint()
          ..color = accentColor.withValues(alpha: isDark ? 0.28 : 0.20)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        maxPath,
        Paint()
          ..color = accentColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeJoin = StrokeJoin.round,
      );

    // 4. Optional inner (min) polygon when displaying a min–max range.
    final hasRange = entries.any(
      (entry) => entry.minValue != null && entry.minValue != entry.value,
    );
    if (hasRange) {
      final minScales = [
        for (final entry in entries)
          ((entry.minValue ?? entry.value) / safeMax).clamp(0.0, 1.0),
      ];
      final minPath = polygonForScales(minScales);
      canvas
        ..drawPath(
          minPath,
          Paint()
            ..color = accentColor.withValues(alpha: isDark ? 0.18 : 0.14)
            ..style = PaintingStyle.fill,
        )
        ..drawPath(
          minPath,
          Paint()
            ..color = accentColor.withValues(alpha: isDark ? 0.75 : 0.65)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..strokeJoin = StrokeJoin.round,
        );

      final minDotPaint = Paint()
        ..color = accentColor.withValues(alpha: isDark ? 0.85 : 0.75)
        ..style = PaintingStyle.fill;
      for (var i = 0; i < count; i++) {
        canvas.drawCircle(pointAt(i, minScales[i]), 2.5, minDotPaint);
      }
    }

    // 5. Outer vertex dots.
    final dotBorderPaint = Paint()
      ..color = surfaceColor
      ..style = PaintingStyle.fill;
    final dotFillPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    for (var i = 0; i < count; i++) {
      final p = pointAt(i, maxScales[i]);
      canvas
        ..drawCircle(p, 4.8, dotBorderPaint)
        ..drawCircle(p, 3.4, dotFillPaint);
    }

    // 6. Axis labels and values positioned cleanly around the outer hexagon.
    const labelOffset = 12.0;
    for (var i = 0; i < count; i++) {
      final entry = entries[i];
      final angle = -math.pi / 2 + (2 * math.pi * i / count);
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      final vertex = pointAt(i, 1);

      final textAlign = cosA.abs() < 0.2
          ? TextAlign.center
          : (cosA > 0 ? TextAlign.left : TextAlign.right);

      final painter = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(text: '${entry.label}\n', style: labelStyle),
            TextSpan(text: entry.valueText, style: valueStyle),
          ],
        ),
        textAlign: textAlign,
        textDirection: textDirection,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: horizontalLabelSpace + 8);

      final anchorX = vertex.dx + cosA * labelOffset;
      final anchorY = vertex.dy + sinA * labelOffset;

      final double dx;
      if (cosA.abs() < 0.2) {
        dx = anchorX - painter.width / 2;
      } else if (cosA > 0) {
        dx = anchorX;
      } else {
        dx = anchorX - painter.width;
      }

      final double dy;
      if (sinA < -0.75) {
        dy = anchorY - painter.height;
      } else if (sinA > 0.75) {
        dy = anchorY;
      } else {
        dy = anchorY - painter.height / 2;
      }

      final clampedDx = dx
          .clamp(2.0, math.max(2.0, size.width - painter.width - 2.0))
          .toDouble();
      final clampedDy = dy
          .clamp(2.0, math.max(2.0, size.height - painter.height - 2.0))
          .toDouble();
      painter.paint(canvas, Offset(clampedDx, clampedDy));
    }
  }

  @override
  bool shouldRepaint(covariant _PokemonStatsRadarPainter oldDelegate) {
    return oldDelegate.maxValue != maxValue ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.outerBackgroundColor != outerBackgroundColor ||
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.labelStyle != labelStyle ||
        oldDelegate.valueStyle != valueStyle ||
        oldDelegate.isDark != isDark ||
        oldDelegate.textDirection != textDirection ||
        !listEquals(oldDelegate.entries, entries);
  }
}
