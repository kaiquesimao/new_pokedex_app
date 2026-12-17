import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/network/connectivity_service.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_filters_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/pokemon_of_the_day.dart';
import 'package:pokedex_app/features/pokemon_discovery/presentation/providers/pokemon_discovery_provider.dart';
import 'package:pokedex_app/features/pokemon_discovery/presentation/widgets/pokemon_discovery_section.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:riverpod/misc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAnalytics extends NoOpAppAnalytics {
  final dailyOpens = <({int pokemonId, String dateKey})>[];
  final randomOpens = <({int pokemonId, bool filtered})>[];

  @override
  void pokemonOfTheDayOpened({required int pokemonId, required String dateKey}) {
    dailyOpens.add((pokemonId: pokemonId, dateKey: dateKey));
  }

  @override
  void randomPokemonOpened({required int pokemonId, required bool filtered}) {
    randomOpens.add((pokemonId: pokemonId, filtered: filtered));
  }
}

class _StubFiltersNotifier extends PokemonFiltersNotifier {
  new(this._initial);
  final PokemonListFilters _initial;

  @override
  PokemonListFilters build() => _initial;
}

class _StubListNotifier extends PokemonListNotifier {
  new(this._initial);
  final PokemonListState _initial;

  @override
  PokemonListState build() => _initial;
}

class _FakeConnectivity implements ConnectivityService {
  new(this.isOnline);

  @override
  final bool isOnline;

  @override
  Stream<bool> get onlineStatus => Stream.value(isOnline);

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> refresh() async => isOnline;

  @override
  Future<void> dispose() async {}
}

class _FakePokemonRepository implements PokemonRepository {
  new({this.summary});
  final PokemonSummary? summary;

  @override
  Future<PokemonSummary> getSummaryById(int id) async {
    if (summary == null) throw Exception('missing');
    return summary!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final fixedDay = DateTime(2026, 12, 17);
  final dailyId = pokemonOfTheDayIdForDate(fixedDay);
  final dailyDateKey = localDateKey(fixedDay);

  Future<({List<({String id, Object? extra})> pushed, _RecordingAnalytics analytics})>
  pumpSection(
    WidgetTester tester, {
    PokemonListFilters filters = const PokemonListFilters(),
    PokemonListState listState = const PokemonListState(),
    PokemonSummary? dailySummary,
    bool isOnline = true,
    List<Override> extraOverrides = const [],
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final analytics = _RecordingAnalytics();
    final pushed = <({String id, Object? extra})>[];

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: SingleChildScrollView(child: PokemonDiscoverySection()),
          ),
        ),
        GoRoute(
          path: '/pokemon/:id',
          builder: (_, state) {
            final id = state.pathParameters['id']!;
            pushed.add((id: id, extra: state.extra));
            return Scaffold(body: Text('Detail:$id'));
          },
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appAnalyticsProvider.overrideWithValue(analytics),
          connectivityServiceProvider.overrideWithValue(
            _FakeConnectivity(isOnline),
          ),
          profileSettingsProvider.overrideWithBuild(
            (ref, notifier) =>
                const ProfileSettings(appLanguage: 'pt'),
          ),
          discoveryClockProvider.overrideWithValue(() => fixedDay),
          discoveryRandomProvider.overrideWithValue(Random(123)),
          pokemonRepositoryProvider.overrideWithValue(
            _FakePokemonRepository(summary: dailySummary),
          ),
          pokemonFiltersProvider.overrideWith(
            () => _StubFiltersNotifier(filters),
          ),
          pokemonListProvider.overrideWith(
            () => _StubListNotifier(listState),
          ),
          ...extraOverrides,
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: AppLocale.pt.materialLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
        ),
      ),
    );
    await tester.pumpAndSettle();

    return (pushed: pushed, analytics: analytics);
  }

  testWidgets('renders Pokémon of the Day card without Hero and navigates on tap', (
    tester,
  ) async {
    final summary = PokemonSummary(
      id: dailyId,
      slug: 'pikachu',
      name: 'Pikachu',
      types: const [PokemonType.electric],
    );
    final result = await pumpSection(tester, dailySummary: summary);

    expect(find.text('Pokémon do dia'), findsOneWidget);
    expect(find.text('Surpreenda-me'), findsOneWidget);
    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.byType(Hero), findsNothing);

    await tester.tap(find.text('Pikachu'));
    await tester.pumpAndSettle();

    expect(result.pushed.length, 1);
    expect(result.pushed.single.id, '$dailyId');
    expect(result.pushed.single.extra, isA<PokemonDetailPreview>());
    expect(result.analytics.dailyOpens, [
      (pokemonId: dailyId, dateKey: dailyDateKey),
    ]);
  });

  testWidgets('tapping Surpreenda-me opens a random Pokémon and logs analytics', (
    tester,
  ) async {
    final summary = PokemonSummary(
      id: dailyId,
      slug: 'pikachu',
      name: 'Pikachu',
      types: const [PokemonType.electric],
    );
    final result = await pumpSection(tester, dailySummary: summary);

    await tester.tap(find.text('Surpreenda-me'));
    await tester.pumpAndSettle();

    expect(result.pushed.length, 1);
    final pickedId = int.parse(result.pushed.single.id);
    expect(pickedId, inInclusiveRange(1, kNationalDexMaxId));
    expect(pickedId, isNot(dailyId));
    expect(result.analytics.randomOpens, [
      (pokemonId: pickedId, filtered: false),
    ]);
  });

  testWidgets('hides discovery section completely when search is active', (
    tester,
  ) async {
    final summary = PokemonSummary(
      id: dailyId,
      slug: 'pikachu',
      name: 'Pikachu',
      types: const [PokemonType.electric],
    );
    await pumpSection(
      tester,
      dailySummary: summary,
      filters: const PokemonListFilters(searchQuery: 'pika'),
    );

    expect(find.text('Pokémon do dia'), findsNothing);
    expect(find.text('Surpreenda-me'), findsNothing);
    expect(find.text('Aleatório neste filtro'), findsNothing);
  });

  testWidgets(
    'shows compact filtered random button when structural filter has multiple results',
    (tester) async {
      final result = await pumpSection(
        tester,
        filters: const PokemonListFilters(typeFilter: PokemonType.fire),
        listState: const PokemonListState(catalogIds: [4, 5, 6]),
      );

      expect(find.text('Pokémon do dia'), findsNothing);
      expect(find.text('Aleatório neste filtro'), findsOneWidget);

      await tester.tap(find.text('Aleatório neste filtro'));
      await tester.pumpAndSettle();

      expect(result.pushed.length, 1);
      final pickedId = int.parse(result.pushed.single.id);
      expect(pickedId, isIn([4, 5, 6]));
      expect(result.analytics.randomOpens, [
        (pokemonId: pickedId, filtered: true),
      ]);
    },
  );

  testWidgets('falls back to Surpreenda-me button when daily summary is null', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(find.text('Pokémon do dia'), findsNothing);
    expect(find.text('Surpreenda-me'), findsOneWidget);
  });
}
