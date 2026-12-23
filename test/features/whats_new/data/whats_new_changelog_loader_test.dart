import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/features/whats_new/data/whats_new_changelog_loader.dart';

import '../support/memory_asset_bundle.dart';

void main() {
  test('prefers the interface locale and falls back when empty', () async {
    final json = jsonEncode({
      'releases': [
        {
          'version': '1.6.12',
          'versionCode': 27,
          'date': '2026-10-21',
          'notes': {
            'pt': ['   '],
            'en': [' English notes '],
          },
        },
        {
          'version': '1.7.0',
          'versionCode': 33,
          'date': '2026-12-15',
          'notes': {
            'pt': ['Notas em PT'],
            'en': ['Notes in EN'],
          },
        },
      ],
    });

    final loader = WhatsNewChangelogLoader(
      bundle: MemoryAssetBundle({whatsNewChangelogAssetPath: json}),
    );

    final releases = await loader.loadReleases(locale: AppLocale.pt);

    expect(releases.map((r) => r.versionCode), [33, 27]);
    expect(releases.first.notes, ['Notas em PT']);
    expect(releases.last.notes, ['English notes']);
  });

  test('returns empty list when asset is missing or malformed', () async {
    final missingLoader = WhatsNewChangelogLoader(
      bundle: MemoryAssetBundle({}),
    );
    final malformedLoader = WhatsNewChangelogLoader(
      bundle: MemoryAssetBundle({whatsNewChangelogAssetPath: '{not json'}),
    );

    expect(await missingLoader.loadReleases(locale: AppLocale.pt), isEmpty);
    expect(await malformedLoader.loadReleases(locale: AppLocale.en), isEmpty);
  });

  test('bundled releases.json is valid, ordered, and Play-compliant', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final loader = WhatsNewChangelogLoader();

    final ptReleases = await loader.loadReleases(locale: AppLocale.pt);
    final enReleases = await loader.loadReleases(locale: AppLocale.en);

    expect(ptReleases, isNotEmpty);
    expect(ptReleases.length, enReleases.length);
    expect(ptReleases.first.version, matches(RegExp(r'^\d+\.\d+\.\d+$')));
    expect(ptReleases.first.versionCode, greaterThanOrEqualTo(38));
    expect(ptReleases.last.version, '1.0.0');

    final seenCodes = <int>{};
    for (var i = 0; i < ptReleases.length; i++) {
      final pt = ptReleases[i];
      final en = enReleases[i];
      expect(seenCodes.add(pt.versionCode), isTrue);
      expect(pt.versionCode, en.versionCode);
      expect(pt.notes, isNotEmpty);
      expect(en.notes, isNotEmpty);
      if (i > 0) {
        expect(pt.versionCode, lessThan(ptReleases[i - 1].versionCode));
      }
    }

    expect(ptReleases.first.formattedBody.length, lessThanOrEqualTo(500));
    expect(enReleases.first.formattedBody.length, lessThanOrEqualTo(500));
  });
}
