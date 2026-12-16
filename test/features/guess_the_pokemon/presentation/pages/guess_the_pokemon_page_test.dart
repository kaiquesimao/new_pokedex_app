import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/support/support_prompt_controller.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/models/game_api_models.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/game_catalog_entry.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/game_round.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/pages/guess_the_pokemon_page.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/providers/guess_the_pokemon_providers.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/widgets/game_option_button.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/pokemon_sprite_image.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'idle page explains guest play and starts through the controller',
    (
      tester,
    ) async {
      final controller = _FakeController(const GuessThePokemonState());
      await _pump(tester, controller);

      expect(find.text('Quem é esse Pokémon?'), findsOneWidget);
      expect(find.text('Jogar como convidado'), findsOneWidget);

      await tester.tap(find.text('Começar partida'));
      expect(controller.startCalls, 1);
    },
  );

  testWidgets('idle page opens the leaderboard route', (tester) async {
    final controller = _FakeController(const GuessThePokemonState());
    await _pump(tester, controller);

    await tester.tap(find.text('Ver ranking'));
    await tester.pumpAndSettle();

    expect(find.text('Ranking'), findsOneWidget);
  });

  testWidgets(
    'playing page renders four semantic answer buttons and a sprite',
    (
      tester,
    ) async {
      final round = GameRound(
        sequenceNumber: 1,
        correctAnswer: const GameCatalogEntry(
          speciesId: 25,
          name: 'Pikachu',
          difficulty: DifficultyBand.easy,
          spriteUrl: 'https://example.com/pikachu.png',
        ),
        options: const [
          GameCatalogEntry(
            speciesId: 25,
            name: 'Pikachu',
            difficulty: DifficultyBand.easy,
            spriteUrl: 'https://example.com/pikachu.png',
          ),
          GameCatalogEntry(
            speciesId: 1,
            name: 'Bulbasaur',
            difficulty: DifficultyBand.easy,
          ),
          GameCatalogEntry(
            speciesId: 4,
            name: 'Charmander',
            difficulty: DifficultyBand.easy,
          ),
          GameCatalogEntry(
            speciesId: 7,
            name: 'Squirtle',
            difficulty: DifficultyBand.easy,
          ),
        ],
      );
      final controller = _FakeController(
        GuessThePokemonState(
          localRound: round,
          status: GuessThePokemonStatus.playing,
          spriteReady: true,
        ),
      );
      await _pump(tester, controller);

      expect(find.bySemanticsLabel('Resposta Pikachu'), findsOneWidget);
      expect(find.bySemanticsLabel('Resposta Bulbasaur'), findsOneWidget);
      expect(find.bySemanticsLabel('Resposta Charmander'), findsOneWidget);
      expect(find.bySemanticsLabel('Resposta Squirtle'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNWidgets(4));
      expect(find.byType(PokemonSpriteImage), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Resposta Pikachu'));
      expect(controller.selectedAnswer, 25);
    },
  );

  testWidgets('finished page exposes score and play again', (tester) async {
    final controller = _FakeController(
      const GuessThePokemonState(
        status: GuessThePokemonStatus.finished,
        score: 3,
        bestScore: 5,
      ),
    );
    await _pump(tester, controller);

    expect(find.text('Resultado da partida'), findsOneWidget);
    expect(find.text('3 pontos'), findsOneWidget);
    expect(find.text('Jogar novamente'), findsOneWidget);

    await tester.tap(find.text('Jogar novamente'));
    expect(controller.playAgainCalls, 1);
  });

  testWidgets('finished page fits phone viewport without scrolling', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = _FakeController(
      GuessThePokemonState(
        status: GuessThePokemonStatus.finished,
        score: 3,
        bestScore: 5,
        lastAnswerCorrect: true,
        revealedPokemonName: 'Pikachu',
        localRound: _roundWithLongNames(),
      ),
    );
    await _pump(tester, controller);

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Jogar novamente'), findsOneWidget);
    expect(find.text('Ver ranking'), findsOneWidget);

    final viewport = tester.getRect(find.byType(GuessThePokemonPage));
    for (final label in ['Jogar novamente', 'Ver ranking']) {
      final rect = tester.getRect(find.text(label));
      expect(rect.bottom, lessThanOrEqualTo(viewport.bottom + 0.5));
      expect(rect.top, greaterThanOrEqualTo(viewport.top - 0.5));
    }
  });

  testWidgets('finished page opens the leaderboard route', (tester) async {
    final controller = _FakeController(
      const GuessThePokemonState(
        status: GuessThePokemonStatus.finished,
        score: 3,
        bestScore: 5,
      ),
    );
    await _pump(tester, controller);

    await tester.tap(find.text('Ver ranking'));
    await tester.pumpAndSettle();

    expect(find.text('Ranking'), findsOneWidget);
  });

  testWidgets('abandon action requires confirmation', (tester) async {
    final round = GameRound(
      sequenceNumber: 1,
      correctAnswer: const GameCatalogEntry(
        speciesId: 25,
        name: 'Pikachu',
        difficulty: DifficultyBand.easy,
      ),
      options: const [
        GameCatalogEntry(
          speciesId: 25,
          name: 'Pikachu',
          difficulty: DifficultyBand.easy,
        ),
        GameCatalogEntry(
          speciesId: 1,
          name: 'Bulbasaur',
          difficulty: DifficultyBand.easy,
        ),
        GameCatalogEntry(
          speciesId: 4,
          name: 'Charmander',
          difficulty: DifficultyBand.easy,
        ),
        GameCatalogEntry(
          speciesId: 7,
          name: 'Squirtle',
          difficulty: DifficultyBand.easy,
        ),
      ],
    );
    final controller = _FakeController(
      GuessThePokemonState(
        localRound: round,
        status: GuessThePokemonStatus.playing,
      ),
    );
    await _pump(tester, controller);

    await tester.tap(find.byTooltip('Abandonar partida'));
    await tester.pump();
    expect(find.text('Sair da partida?'), findsOneWidget);
    expect(controller.abandonCalls, 0);

    await tester.tap(find.text('Sair da partida'));
    expect(controller.abandonCalls, 1);
  });

  testWidgets('pending publication shows progress without retry action', (
    tester,
  ) async {
    final controller = _FakeController(
      const GuessThePokemonState(
        status: GuessThePokemonStatus.finished,
        score: 4,
        isRemote: true,
        sessionId: 'session',
        publicationState: PublicationState.pending,
      ),
    );
    await _pump(tester, controller);

    expect(find.text('Publicando pontuação...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Tentar publicar novamente'), findsNothing);
  });

  testWidgets('failed publication shows error and retries through controller', (
    tester,
  ) async {
    final controller = _FakeController(
      const GuessThePokemonState(
        status: GuessThePokemonStatus.finished,
        score: 4,
        isRemote: true,
        sessionId: 'session',
        publicationState: PublicationState.failed,
      ),
    );
    await _pump(tester, controller);

    expect(find.text('Não foi possível publicar a pontuação.'), findsOneWidget);
    expect(find.text('Tentar publicar novamente'), findsOneWidget);

    await tester.tap(find.text('Tentar publicar novamente'));
    expect(controller.retryPublicationCalls, 1);
  });

  testWidgets('large text keeps answer controls within a narrow viewport', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 900));
    tester.platformDispatcher.textScaleFactorTestValue = 2.5;
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final controller = _FakeController(
      GuessThePokemonState(
        status: GuessThePokemonStatus.playing,
        spriteReady: true,
        localRound: _roundWithLongNames(),
      ),
    );
    await _pump(tester, controller);

    expect(find.byType(GameOptionButton), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('round view fits phone viewport without scrolling', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = _FakeController(
      GuessThePokemonState(
        status: GuessThePokemonStatus.playing,
        spriteReady: true,
        secondsRemaining: 4,
        localRound: _roundWithLongNames(),
      ),
    );
    await _pump(tester, controller);

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.byType(GameOptionButton), findsNWidgets(4));

    final viewport = tester.getRect(find.byType(GuessThePokemonPage));
    for (var i = 0; i < 4; i++) {
      final optionRect = tester.getRect(find.byType(GameOptionButton).at(i));
      expect(
        optionRect.bottom,
        lessThanOrEqualTo(viewport.bottom + 0.5),
        reason: 'option $i should stay inside the page viewport',
      );
      expect(
        optionRect.top,
        greaterThanOrEqualTo(viewport.top - 0.5),
        reason: 'option $i should stay inside the page viewport',
      );
    }
  });

  testWidgets('wide viewport lays out answer controls in two columns', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = _FakeController(
      GuessThePokemonState(
        status: GuessThePokemonStatus.playing,
        spriteReady: true,
        localRound: _roundWithLongNames(),
      ),
    );
    await _pump(tester, controller);

    final first = tester.getTopLeft(find.byType(GameOptionButton).first);
    final third = tester.getTopLeft(find.byType(GameOptionButton).at(2));
    expect(first.dy, lessThan(third.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('answer buttons remain keyboard focusable in traversal order', (
    tester,
  ) async {
    final controller = _FakeController(
      GuessThePokemonState(
        status: GuessThePokemonStatus.playing,
        spriteReady: true,
        localRound: _roundWithLongNames(),
      ),
    );
    await _pump(tester, controller);

    await tester.tap(
      find.bySemanticsLabel(
        'Resposta Bulbasaur with a very long translated display name',
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    final firstFocused = FocusManager.instance.primaryFocus?.context;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    final secondFocused = FocusManager.instance.primaryFocus?.context;

    expect(firstFocused, isNotNull);
    expect(secondFocused, isNotNull);
    expect(firstFocused, isNot(same(secondFocused)));
  });

  testWidgets(
    'authenticated start error offers retry and explicit offline play within viewport',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = _FakeController(
        const GuessThePokemonState(status: GuessThePokemonStatus.error),
      );
      await _pump(tester, controller, authenticated: true);

      expect(
        find.text(
          'Não foi possível conectar ao ranking. Tente novamente ou jogue offline (sem ranking).',
        ),
        findsOneWidget,
      );
      expect(find.text('Tentar novamente'), findsOneWidget);
      expect(find.text('Jogar offline (sem ranking)'), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsNothing);

      final viewport = tester.getRect(find.byType(GuessThePokemonPage));
      final offlineRect = tester.getRect(
        find.text('Jogar offline (sem ranking)'),
      );
      expect(offlineRect.bottom, lessThanOrEqualTo(viewport.bottom + 0.5));

      await tester.tap(find.text('Jogar offline (sem ranking)'));
      expect(controller.startOfflineCalls, 1);
    },
  );

  testWidgets(
    'finished offline match for authenticated user explains score is unranked',
    (tester) async {
      final controller = _FakeController(
        const GuessThePokemonState(
          status: GuessThePokemonStatus.finished,
          score: 35,
          bestScore: 35,
        ),
      );
      await _pump(tester, controller, authenticated: true);

      expect(
        find.text('Partida offline: esta pontuação não entra no ranking.'),
        findsOneWidget,
      );
      expect(
        find.text('Entre na sua conta para publicar sua pontuação no ranking.'),
        findsNothing,
      );
    },
  );

  group('support prompt timing', () {
    Future<SupportPromptController> createSupportController() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime(2026, 10, 22, 15);
      return SupportPromptController(
        prefs: prefs,
        clock: () => now,
        startedAt: now.subtract(const Duration(minutes: 5)),
      );
    }

    testWidgets(
      'does not open support modal mid-game when reaching a 3-correct streak',
      (tester) async {
        final supportController = await createSupportController();
        final round = _roundWithLongNames();
        final controller = _FakeController(
          GuessThePokemonState(
            status: GuessThePokemonStatus.playing,
            score: 2,
            spriteReady: true,
            localRound: round,
          ),
        );
        await _pump(
          tester,
          controller,
          supportPromptController: supportController,
        );

        controller.testState = GuessThePokemonState(
          status: GuessThePokemonStatus.answering,
          score: 2,
          lastAnswerCorrect: true,
          localRound: round,
        );
        await tester.pump();

        controller.testState = GuessThePokemonState(
          status: GuessThePokemonStatus.playing,
          score: 3,
          spriteReady: true,
          localRound: round,
        );
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);
      },
    );

    testWidgets(
      'opens support modal after finishing with score >= 3',
      (tester) async {
        final supportController = await createSupportController();
        final round = _roundWithLongNames();
        final controller = _FakeController(
          GuessThePokemonState(
            status: GuessThePokemonStatus.answering,
            score: 3,
            lastAnswerCorrect: false,
            localRound: round,
          ),
        );
        await _pump(
          tester,
          controller,
          supportPromptController: supportController,
        );

        controller.testState = GuessThePokemonState(
          status: GuessThePokemonStatus.finished,
          score: 3,
          bestScore: 3,
          lastAnswerCorrect: false,
          localRound: round,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Obrigado por apoiar o PokeData'), findsOneWidget);
      },
    );

    testWidgets(
      'does not open support modal after finishing with score < 3',
      (tester) async {
        final supportController = await createSupportController();
        final round = _roundWithLongNames();
        final controller = _FakeController(
          GuessThePokemonState(
            status: GuessThePokemonStatus.answering,
            score: 2,
            lastAnswerCorrect: false,
            localRound: round,
          ),
        );
        await _pump(
          tester,
          controller,
          supportPromptController: supportController,
        );

        controller.testState = GuessThePokemonState(
          status: GuessThePokemonStatus.finished,
          score: 2,
          bestScore: 2,
          lastAnswerCorrect: false,
          localRound: round,
        );
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);
      },
    );

    testWidgets(
      'does not open support modal on cached finished session recovery',
      (tester) async {
        final supportController = await createSupportController();
        final controller = _FakeController(const GuessThePokemonState());
        await _pump(
          tester,
          controller,
          supportPromptController: supportController,
        );

        controller.testState = const GuessThePokemonState(
          status: GuessThePokemonStatus.finished,
          isRemote: true,
          sessionId: 'recovered',
          score: 5,
          publicationState: PublicationState.failed,
        );
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);
      },
    );

    testWidgets(
      'cancels pending support modal if player starts a new game before settle delay',
      (tester) async {
        final supportController = await createSupportController();
        final round = _roundWithLongNames();
        final controller = _FakeController(
          GuessThePokemonState(
            status: GuessThePokemonStatus.answering,
            score: 4,
            lastAnswerCorrect: false,
            localRound: round,
          ),
        );
        await _pump(
          tester,
          controller,
          supportPromptController: supportController,
        );

        controller.testState = GuessThePokemonState(
          status: GuessThePokemonStatus.finished,
          score: 4,
          bestScore: 4,
          lastAnswerCorrect: false,
          localRound: round,
        );
        await tester.pump(const Duration(milliseconds: 300));

        controller.testState = GuessThePokemonState(
          status: GuessThePokemonStatus.playing,
          localRound: round,
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);
      },
    );

    testWidgets(
      'does not trigger a second prompt on finished publication updates',
      (tester) async {
        final supportController = await createSupportController();
        final round = _roundWithLongNames();
        final controller = _FakeController(
          GuessThePokemonState(
            status: GuessThePokemonStatus.answering,
            score: 3,
            lastAnswerCorrect: false,
            localRound: round,
          ),
        );
        await _pump(
          tester,
          controller,
          supportPromptController: supportController,
        );

        controller.testState = GuessThePokemonState(
          status: GuessThePokemonStatus.finished,
          score: 3,
          bestScore: 3,
          isRemote: true,
          sessionId: 'session',
          publicationState: PublicationState.pending,
          lastAnswerCorrect: false,
          localRound: round,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Obrigado por apoiar o PokeData'), findsOneWidget);
        await tester.tap(find.text('Agora não'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        controller.testState = GuessThePokemonState(
          status: GuessThePokemonStatus.finished,
          score: 3,
          bestScore: 3,
          isRemote: true,
          sessionId: 'session',
          publicationState: PublicationState.published,
          lastAnswerCorrect: false,
          localRound: round,
        );
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);
      },
    );
  });
}

GameRound _roundWithLongNames() {
  return GameRound(
    sequenceNumber: 1,
    correctAnswer: const GameCatalogEntry(
      speciesId: 25,
      name: 'Pikachu',
      difficulty: DifficultyBand.easy,
      spriteUrl: 'https://example.com/pikachu.png',
    ),
    options: const [
      GameCatalogEntry(
        speciesId: 25,
        name: 'Pikachu',
        difficulty: DifficultyBand.easy,
        spriteUrl: 'https://example.com/pikachu.png',
      ),
      GameCatalogEntry(
        speciesId: 1,
        name: 'Bulbasaur with a very long translated display name',
        difficulty: DifficultyBand.easy,
      ),
      GameCatalogEntry(
        speciesId: 4,
        name: 'Charmander with a very long translated display name',
        difficulty: DifficultyBand.easy,
      ),
      GameCatalogEntry(
        speciesId: 7,
        name: 'Squirtle with a very long translated display name',
        difficulty: DifficultyBand.easy,
      ),
    ],
  );
}

Future<void> _pump(
  WidgetTester tester,
  _FakeController controller, {
  bool authenticated = false,
  SupportPromptController? supportPromptController,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        guessThePokemonControllerProvider.overrideWith(() => controller),
        authProvider.overrideWithBuild(
          (ref, notifier) => AuthState(
            isInitialized: true,
            isAuthenticated: authenticated,
          ),
        ),
        if (supportPromptController != null)
          supportPromptControllerProvider.overrideWithValue(
            supportPromptController,
          ),
      ],
      child: MaterialApp.router(
        locale: const Locale('pt'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        routerConfig: GoRouter(
          initialLocation: '/game',
          routes: [
            GoRoute(
              path: '/game',
              builder: (_, _) => const GuessThePokemonPage(),
            ),
            GoRoute(
              path: '/leaderboard',
              builder: (_, _) => const Scaffold(body: Text('Ranking')),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 320));
}

class _FakeController extends GuessThePokemonController {
  new(this.initialState);

  final GuessThePokemonState initialState;
  int startCalls = 0;
  int startOfflineCalls = 0;
  int playAgainCalls = 0;
  int abandonCalls = 0;
  int retryPublicationCalls = 0;
  int? selectedAnswer;

  @override
  GuessThePokemonState build() => initialState;

  GuessThePokemonState get testState => state;

  set testState(GuessThePokemonState next) => state = next;

  @override
  Future<void> start() async => startCalls++;

  @override
  Future<void> startOffline() async => startOfflineCalls++;

  @override
  Future<void> playAgain() async => playAgainCalls++;

  @override
  Future<void> selectAnswer(int optionId, {bool timedOut = false}) async =>
      selectedAnswer = optionId;

  @override
  Future<void> retryPublication() async => retryPublicationCalls++;

  @override
  void abandon() => abandonCalls++;
}
