import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/network/connectivity_service.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';
import 'package:pokedex_app/features/notifications/presentation/notification_providers.dart';
import 'package:pokedex_app/features/offline_pack/domain/offline_pack_state.dart';
import 'package:pokedex_app/features/offline_pack/presentation/providers/offline_pack_provider.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_ref.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_special_category.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/features/pokemon/presentation/pages/pokemon_list_page.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_filters_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_filter_sheets.dart';
import 'package:pokedex_app/features/pokemon_discovery/presentation/providers/pokemon_discovery_provider.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/features/recent_pokemon/presentation/providers/recent_pokemon_provider.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/features/reference_dex/presentation/widgets/reference_dex_quick_chips.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OnlineConnectivity implements ConnectivityService {
  @override
  bool get isOnline => true;

  @override
  Stream<bool> get onlineStatus => Stream.value(true);

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> refresh() async => true;

  @override
  Future<void> dispose() async {}
}

class _FakePokemonRepository implements PokemonRepository {
  @override
  Future<PokemonListSlice> getPokemonListSlice({
    required int offset,
    int limit = 20,
  }) async {
    return const PokemonListSlice(
      ids: [1],
      totalCount: 1,
      hasMore: false,
      nextOffset: 1,
    );
  }

  @override
  Future<List<PokemonRef>> getAllPokemonRefs() async => const [
    PokemonRef(id: 1, name: 'bulbasaur'),
  ];

  @override
  Future<void> warmPokemonNameIndex() async {}

  @override
  Future<PokemonSummary> getSummaryById(int id) async {
    return PokemonSummary(
      id: id,
      slug: 'bulbasaur',
      name: 'Bulbasaur',
      types: const [PokemonType.grass, PokemonType.poison],
      spriteUrl: '',
      isDefault: true,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final _catalogIndex = PokedexCatalogIndex(
  entries: const [
    PokedexCatalogEntry(
      id: 1,
      speciesId: 1,
      slug: 'bulbasaur',
      types: [PokemonType.grass, PokemonType.poison],
      generationId: 1,
      hp: 45,
      attack: 49,
      defense: 49,
      spAtk: 65,
      spDef: 65,
      speed: 45,
      height: 7,
      weight: 69,
      eggGroups: ['monster', 'plant'],
      abilities: ['overgrow'],
      isLegendary: false,
      isMythical: false,
      isUltraBeast: false,
      isDefault: true,
      isMega: false,
    ),
  ],
  eggGroups: const ['monster', 'plant', 'no-eggs', 'indeterminate', 'water1'],
  abilities: const ['overgrow'],
);

Future<void> _settleFrame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<ProviderContainer> _pumpPokemonListPage(
  WidgetTester tester, {
  AppLocale locale = AppLocale.pt,
  List<String>? pushedLocations,
  PokemonListFilters? initialFilters,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const PokemonListPage(),
      ),
      GoRoute(
        path: '/moves',
        builder: (_, state) {
          pushedLocations?.add(state.uri.toString());
          return const Scaffold(body: Text('Moves Page'));
        },
      ),
      GoRoute(
        path: '/items',
        builder: (_, state) {
          pushedLocations?.add(state.uri.toString());
          return const Scaffold(body: Text('Items Page'));
        },
      ),
      GoRoute(
        path: '/abilities',
        builder: (_, state) {
          pushedLocations?.add(state.uri.toString());
          return const Scaffold(body: Text('Abilities Page'));
        },
      ),
    ],
  );

  final container = ProviderContainer(
    overrides: [
      connectivityServiceProvider.overrideWithValue(_OnlineConnectivity()),
      sharedPreferencesProvider.overrideWithValue(prefs),
      pokemonRepositoryProvider.overrideWithValue(_FakePokemonRepository()),
      pokedexCatalogIndexProvider.overrideWith((ref) async => _catalogIndex),
      favoritesProvider.overrideWithBuild((ref, notifier) => const <int>{}),
      profileSettingsProvider.overrideWithBuild(
        (ref, notifier) => ProfileSettings(appLanguage: locale.tag),
      ),
      notificationPreferencesProvider.overrideWithBuild(
        (ref, notifier) => const NotificationPreferences(),
      ),
      offlinePackProvider.overrideWithBuild(
        (ref, notifier) => const OfflinePackState(),
      ),
      recentPokemonProvider.overrideWithBuild(
        (ref, notifier) => const <int>[],
      ),
      pokemonOfTheDaySummaryProvider.overrideWith(
        (ref) async => const PokemonSummary(
          id: 1,
          slug: 'bulbasaur',
          name: 'Bulbasaur',
          types: [PokemonType.grass, PokemonType.poison],
          spriteUrl: '',
          isDefault: true,
        ),
      ),
      referenceDexListProvider(ReferenceDexCategory.moves).overrideWith(
        (ref) async => const [
          ReferenceListItem(slug: 'thunderbolt', displayName: 'Thunderbolt'),
        ],
      ),
      referenceDexListProvider(ReferenceDexCategory.items).overrideWith(
        (ref) async => const [
          ReferenceListItem(slug: 'light-ball', displayName: 'Light Ball'),
        ],
      ),
      cachedTranslationsMapProvider('pt-br').overrideWith(
        (ref) async => const {
          'Thunderbolt': 'Choque do Trovão',
          'Light Ball': 'Bola de Luz',
        },
      ),
    ],
  );
  addTearDown(container.dispose);

  if (initialFilters != null) {
    final notifier = container.read(pokemonFiltersProvider.notifier);
    if (initialFilters.searchQuery.isNotEmpty) {
      notifier.setSearch(initialFilters.searchQuery);
    }
    if (initialFilters.eggGroup != null) {
      notifier.setEggGroup(initialFilters.eggGroup);
    }
    if (initialFilters.abilitySlug != null) {
      notifier.setAbilitySlug(initialFilters.abilitySlug);
    }
    if (initialFilters.moveSlug != null) {
      notifier.setMoveSlug(initialFilters.moveSlug);
    }
    if (initialFilters.itemSlug != null) {
      notifier.setItemSlug(initialFilters.itemSlug);
    }
    initialFilters.specialCategories.forEach(notifier.toggleSpecialCategory);
    initialFilters.formCategories.forEach(notifier.toggleFormCategory);
    if (initialFilters.generationId != null) {
      notifier.setGeneration(initialFilters.generationId);
    }
  }

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: locale.materialLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        routerConfig: router,
      ),
    ),
  );
  await _settleFrame(tester);
  return container;
}

void main() {
  testWidgets(
    'search scope selector opens Buscar por sheet, lists all 4 options, and removes ReferenceDexQuickChips',
    (tester) async {
      final pushed = <String>[];
      await _pumpPokemonListPage(
        tester,
        pushedLocations: pushed,
        initialFilters: const PokemonListFilters(searchQuery: 'pika'),
      );

      expect(find.byType(ReferenceDexQuickChips), findsNothing);
      expect(find.byKey(const Key('pokedex_search_scope_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('pokedex_search_scope_button')));
      await _settleFrame(tester);

      expect(find.text('Buscar por...'), findsOneWidget);
      expect(find.byKey(const Key('pokedex_scope_option_pokemon')), findsOneWidget);
      expect(find.byKey(const Key('pokedex_scope_option_moves')), findsOneWidget);
      expect(find.byKey(const Key('pokedex_scope_option_items')), findsOneWidget);
      expect(find.byKey(const Key('pokedex_scope_option_abilities')), findsOneWidget);
      expect(find.text('Golpes'), findsOneWidget);
      expect(find.text('Itens'), findsOneWidget);
      expect(find.text('Habilidades'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pokedex_scope_option_moves')));
      await _settleFrame(tester);

      expect(pushed, ['/moves?q=pika']);
    },
  );

  testWidgets('search scope selector uses English title under EN locale', (
    tester,
  ) async {
    await _pumpPokemonListPage(tester, locale: AppLocale.en);

    await tester.tap(find.byKey(const Key('pokedex_search_scope_button')));
    await _settleFrame(tester);

    expect(find.text('Search by...'), findsOneWidget);
    expect(find.text('Moves'), findsOneWidget);
    expect(find.text('Items'), findsOneWidget);
    expect(find.text('Abilities'), findsOneWidget);
  });

  testWidgets(
    'category chip is in main filter row, opens category sheet, and is removed from advanced filters sheet',
    (tester) async {
      await _pumpPokemonListPage(tester);

      final categoryChip = find.byKey(const Key('pokedex_category_filter_chip'));
      expect(categoryChip, findsOneWidget);

      await tester.tap(categoryChip);
      await _settleFrame(tester);

      expect(find.text('Lendário'), findsOneWidget);
      expect(find.text('Mítico'), findsOneWidget);
      expect(find.text('Ultra Criatura'), findsOneWidget);

      await tester.tap(find.text('Lendário'));
      await _settleFrame(tester);
      // Dismiss category sheet
      await tester.tapAt(const Offset(10, 10));
      await _settleFrame(tester);

      // Category badge shows 1; Advanced chip has no badge (0).
      final categoryBadge = find.descendant(
        of: categoryChip,
        matching: find.byType(Badge),
      );
      expect(categoryBadge, findsOneWidget);
      expect(
        find.descendant(of: categoryBadge, matching: find.text('1')),
        findsOneWidget,
      );

      final advancedChip = find.byKey(const Key('pokedex_advanced_filter_chip'));
      await tester.ensureVisible(advancedChip);
      await _settleFrame(tester);
      expect(
        find.descendant(of: advancedChip, matching: find.byType(Badge)),
        findsNothing,
      );

      await tester.tap(advancedChip);
      await _settleFrame(tester);

      // Category options are NOT inside the Advanced Filters sheet.
      expect(find.text('Ultra Criatura'), findsNothing);
      expect(find.text('Mítico'), findsNothing);
      // Egg group chips are localized in PT inside Advanced Filters.
      expect(find.text('Monstro'), findsOneWidget);
      expect(find.text('Planta'), findsOneWidget);
      expect(find.text('Sem ovo'), findsOneWidget);
      expect(find.text('Amorfo'), findsOneWidget);
      expect(find.text('Água 1'), findsOneWidget);
    },
  );

  testWidgets('sort control is separate below filter row and opens sort sheet', (
    tester,
  ) async {
    await _pumpPokemonListPage(tester);

    final sortControl = find.byKey(const Key('pokedex_sort_control'));
    final categoryChip = find.byKey(const Key('pokedex_category_filter_chip'));
    expect(sortControl, findsOneWidget);

    final sortTop = tester.getTopLeft(sortControl).dy;
    final filterBottom = tester.getBottomLeft(categoryChip).dy;
    expect(sortTop, greaterThanOrEqualTo(filterBottom));

    expect(find.text('Ordenar: '), findsOneWidget);
    expect(find.text('Menor número'), findsOneWidget);

    await tester.tap(sortControl);
    await _settleFrame(tester);

    expect(find.text('Maior número'), findsOneWidget);
    expect(find.text('A-Z'), findsOneWidget);
  });

  testWidgets('active egg group chip renders localized PT label', (
    tester,
  ) async {
    await _pumpPokemonListPage(
      tester,
      initialFilters: const PokemonListFilters(eggGroup: 'no-eggs'),
    );

    expect(find.text('Sem ovo'), findsOneWidget);
  });

  testWidgets('eggGroupDisplayLabel maps all 15 groups in PT and EN', (
    tester,
  ) async {
    const expectedPt = <String, String>{
      'monster': 'Monstro',
      'plant': 'Planta',
      'dragon': 'Dragão',
      'water1': 'Água 1',
      'water2': 'Água 2',
      'water3': 'Água 3',
      'bug': 'Inseto',
      'flying': 'Voador',
      'ground': 'Campo',
      'fairy': 'Fada',
      'no-eggs': 'Sem ovo',
      'humanshape': 'Humanoide',
      'mineral': 'Mineral',
      'indeterminate': 'Amorfo',
      'ditto': 'Ditto',
    };

    const expectedEn = <String, String>{
      'monster': 'Monster',
      'plant': 'Grass',
      'dragon': 'Dragon',
      'water1': 'Water 1',
      'water2': 'Water 2',
      'water3': 'Water 3',
      'bug': 'Bug',
      'flying': 'Flying',
      'ground': 'Field',
      'fairy': 'Fairy',
      'no-eggs': 'No Eggs Discovered',
      'humanshape': 'Human-Like',
      'mineral': 'Mineral',
      'indeterminate': 'Amorphous',
      'ditto': 'Ditto',
    };

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: Builder(
          builder: (context) {
            for (final entry in expectedPt.entries) {
              expect(
                eggGroupDisplayLabel(context, entry.key),
                entry.value,
                reason: 'PT label for ${entry.key}',
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: Builder(
          builder: (context) {
            for (final entry in expectedEn.entries) {
              expect(
                eggGroupDisplayLabel(context, entry.key),
                entry.value,
                reason: 'EN label for ${entry.key}',
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });

  testWidgets(
    '360px viewport keeps Clear button intact beside sort control with active filters',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await _pumpPokemonListPage(
        tester,
        initialFilters: const PokemonListFilters(
          specialCategories: {PokemonSpecialCategory.legendary},
          formCategories: {PokemonFormCategory.mega},
        ),
      );

      final clearButton = find.byKey(const Key('pokedex_clear_filters_button'));
      final sortControl = find.byKey(const Key('pokedex_sort_control'));

      expect(clearButton, findsOneWidget);
      expect(sortControl, findsOneWidget);
      expect(find.text('Limpar'), findsOneWidget);

      final clearText = tester.widget<Text>(
        find.descendant(of: clearButton, matching: find.text('Limpar')),
      );
      expect(clearText.softWrap, isFalse);

      final clearRect = tester.getRect(clearButton);
      final sortRect = tester.getRect(sortControl);
      expect(clearRect.right, lessThanOrEqualTo(sortRect.left));
      expect(sortRect.right, lessThanOrEqualTo(360));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'typing in PokemonListPage does not open autocomplete suggestion overlay',
    (tester) async {
      await _pumpPokemonListPage(tester);

      final field = find.byType(TextField);
      await tester.tap(field);
      // Matches Bulbasaur in _catalogIndex; overlay would open if enabled.
      await tester.enterText(field, 'bulb');
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(CompositedTransformFollower),
          matching: find.byType(ListView),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(CompositedTransformFollower),
          matching: find.text('Nº001'),
        ),
        findsNothing,
      );

      await tester.enterText(field, 'pika');
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(CompositedTransformFollower),
          matching: find.byType(ListView),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'advanced filters sheet renders move and item tiles, updates badge count, and clears active chips',
    (tester) async {
      final container = await _pumpPokemonListPage(
        tester,
        initialFilters: const PokemonListFilters(
          moveSlug: 'thunderbolt',
          itemSlug: 'light-ball',
        ),
      );

      final advancedChip = find.byKey(const Key('pokedex_advanced_filter_chip'));
      final advancedBadge = find.descendant(
        of: advancedChip,
        matching: find.byType(Badge),
      );
      expect(
        find.descendant(of: advancedBadge, matching: find.text('2')),
        findsOneWidget,
      );

      // Active chips render localized names and clear properly.
      final moveChip = find.ancestor(
        of: find.text('Choque do Trovão'),
        matching: find.byType(InputChip),
      );
      final itemChip = find.ancestor(
        of: find.text('Bola de Luz'),
        matching: find.byType(InputChip),
      );
      expect(moveChip, findsOneWidget);
      expect(itemChip, findsOneWidget);

      await tester.ensureVisible(advancedChip);
      await tester.tap(advancedChip);
      await _settleFrame(tester);

      expect(find.byKey(const Key('filter_move_tile')), findsOneWidget);
      expect(find.byKey(const Key('filter_item_tile')), findsOneWidget);

      // Dismiss sheet and clear both chips.
      await tester.tapAt(const Offset(10, 10));
      await _settleFrame(tester);

      final moveDelete = find.descendant(
        of: moveChip,
        matching: find.byType(Icon),
      );
      await tester.tap(moveDelete);
      await _settleFrame(tester);
      expect(container.read(pokemonFiltersProvider).moveSlug, isNull);

      final itemDelete = find.descendant(
        of: itemChip,
        matching: find.byType(Icon),
      );
      await tester.tap(itemDelete);
      await _settleFrame(tester);
      expect(container.read(pokemonFiltersProvider).itemSlug, isNull);
    },
  );
}
