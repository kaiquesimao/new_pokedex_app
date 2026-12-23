import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/core/providers/package_info_provider.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/providers/home_tutorial_provider.dart';
import 'package:pokedex_app/features/whats_new/data/whats_new_changelog_loader.dart';
import 'package:pokedex_app/features/whats_new/domain/whats_new_decision.dart';
import 'package:pokedex_app/features/whats_new/presentation/providers/whats_new_provider.dart';
import 'package:pokedex_app/features/whats_new/presentation/widgets/whats_new_host.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/l10n_test_helper.dart';
import '../../support/memory_asset_bundle.dart';

class _RecordingAnalytics extends NoOpAppAnalytics {
  final donationSources = <String>[];

  @override
  void supportDonationClicked({required String source}) {
    donationSources.add(source);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const changelog = 'Notas da versão de teste.';

  String fixtureFor({required String version, required int versionCode}) {
    return jsonEncode({
      'releases': [
        {
          'version': version,
          'versionCode': versionCode,
          'date': '2026-12-17',
          'notes': {
            'pt': [changelog],
            'en': [changelog],
          },
        },
      ],
    });
  }

  Future<SharedPreferences> prefsWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  testWidgets('shows the sheet for a returning user on a new build', (
    tester,
  ) async {
    final prefs = await prefsWith({homeTutorialCompletedKey: true});

    await pumpLocalizedApp(
      tester,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        packageInfoProvider.overrideWith(
          (ref) async => PackageInfo(
            appName: 'PokeData',
            packageName: 'com.kaiquesimao.pokedex',
            version: '1.6.12',
            buildNumber: '27',
          ),
        ),
        whatsNewChangelogLoaderProvider.overrideWithValue(
          WhatsNewChangelogLoader(
            bundle: MemoryAssetBundle({
              whatsNewChangelogAssetPath: fixtureFor(
                version: '1.6.12',
                versionCode: 27,
              ),
            }),
          ),
        ),
      ],
      child: const WhatsNewHost(child: SizedBox.shrink()),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    expect(find.text(changelog), findsOneWidget);
    expect(find.text('O que há de novo'), findsOneWidget);
    expect(readWhatsNewLastSeenVersionCode(prefs), 27);
  });

  testWidgets('does not show the sheet during the first home session', (
    tester,
  ) async {
    final prefs = await prefsWith({});

    await pumpLocalizedApp(
      tester,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        packageInfoProvider.overrideWith(
          (ref) async => PackageInfo(
            appName: 'PokeData',
            packageName: 'com.kaiquesimao.pokedex',
            version: '1.6.12',
            buildNumber: '27',
          ),
        ),
        whatsNewChangelogLoaderProvider.overrideWithValue(
          WhatsNewChangelogLoader(
            bundle: MemoryAssetBundle({
              whatsNewChangelogAssetPath: fixtureFor(
                version: '1.6.12',
                versionCode: 27,
              ),
            }),
          ),
        ),
      ],
      child: const WhatsNewHost(child: SizedBox.shrink()),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    expect(find.text(changelog), findsNothing);
    expect(readWhatsNewLastSeenVersionCode(prefs), 27);
  });

  testWidgets('tracks donation click when Doar is tapped in the sheet', (
    tester,
  ) async {
    final prefs = await prefsWith({homeTutorialCompletedKey: true});
    final analytics = _RecordingAnalytics();

    await pumpLocalizedApp(
      tester,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appAnalyticsProvider.overrideWithValue(analytics),
        packageInfoProvider.overrideWith(
          (ref) async => PackageInfo(
            appName: 'PokeData',
            packageName: 'com.kaiquesimao.pokedex',
            version: '1.6.14',
            buildNumber: '29',
          ),
        ),
        whatsNewChangelogLoaderProvider.overrideWithValue(
          WhatsNewChangelogLoader(
            bundle: MemoryAssetBundle({
              whatsNewChangelogAssetPath: fixtureFor(
                version: '1.6.14',
                versionCode: 29,
              ),
            }),
          ),
        ),
      ],
      child: const WhatsNewHost(child: SizedBox.shrink()),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Doar'));
    await tester.pumpAndSettle();

    expect(analytics.donationSources, ['whats_new']);
  });
}
