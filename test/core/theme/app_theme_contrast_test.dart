import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/theme/app_theme.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  test('AppTheme.dark primary pairs meet WCAG AA contrast (>= 4.5:1)', () {
    final scheme = AppTheme.dark.colorScheme;

    expect(_contrastRatio(scheme.primary, scheme.surface), greaterThanOrEqualTo(4.5));
    expect(
      _contrastRatio(scheme.primary, scheme.surfaceContainerHighest),
      greaterThanOrEqualTo(4.5),
    );
    expect(_contrastRatio(scheme.onPrimary, scheme.primary), greaterThanOrEqualTo(4.5));
    expect(
      _contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('AppTheme.light primary pairs meet WCAG AA contrast (>= 4.5:1)', () {
    final scheme = AppTheme.light.colorScheme;

    expect(_contrastRatio(scheme.primary, scheme.surface), greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(scheme.onPrimary, scheme.primary), greaterThanOrEqualTo(4.5));
    expect(
      _contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer),
      greaterThanOrEqualTo(4.5),
    );
  });
}
