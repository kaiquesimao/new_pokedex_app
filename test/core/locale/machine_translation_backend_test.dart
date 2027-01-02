import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/locale/machine_translation_backend.dart';

void main() {
  group('InMemoryMachineTranslationBackend', () {
    test('returns cached result on second call', () async {
      var calls = 0;
      final backend = InMemoryMachineTranslationBackend(
        translateFn: (text, from, to) async {
          calls++;
          return 'traduzido';
        },
      );

      final first = await backend.translate(
        text: 'hello',
        fromLang: 'en',
        toLang: 'pt-br',
      );
      final second = await backend.translate(
        text: 'hello',
        fromLang: 'en',
        toLang: 'pt-br',
      );

      expect(first, 'traduzido');
      expect(second, 'traduzido');
      expect(calls, 1);
    });

    test('returns null when translateFn throws', () async {
      final backend = InMemoryMachineTranslationBackend(
        translateFn: (_, _, _) async => throw Exception('offline'),
      );

      final result = await backend.translate(
        text: 'hello',
        fromLang: 'en',
        toLang: 'pt-br',
      );

      expect(result, isNull);
    });

    test('skips translation when langs match', () async {
      var called = false;
      final backend = InMemoryMachineTranslationBackend(
        translateFn: (_, _, _) async {
          called = true;
          return 'x';
        },
      );

      final result = await backend.translate(
        text: 'hello',
        fromLang: 'en',
        toLang: 'en',
      );

      expect(result, 'hello');
      expect(called, isFalse);
    });

    test('seedRamCache populates getCachedSync without calling translateFn', () {
      final backend = InMemoryMachineTranslationBackend(
        translateFn: (_, _, _) async => throw StateError('must not be called'),
      );

      expect(
        backend.getCachedSync(
          text: 'Thunderbolt',
          fromLang: 'en',
          toLang: 'pt-br',
        ),
        isNull,
      );

      backend.seedRamCache(
        fromLang: 'en',
        toLang: 'pt-br',
        entries: const {'Thunderbolt': 'Relâmpago', '': 'Ignored'},
      );

      expect(
        backend.getCachedSync(
          text: 'Thunderbolt',
          fromLang: 'en',
          toLang: 'pt-br',
        ),
        'Relâmpago',
      );
      expect(
        backend.getCachedSync(
          text: 'Same',
          fromLang: 'en',
          toLang: 'en',
        ),
        'Same',
      );
    });
  });

  group('DriftMachineTranslationBackend', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('persists translations across new backend instances', () async {
      var calls = 0;
      final firstBackend = DriftMachineTranslationBackend(
        db,
        translateFn: (text, from, to) async {
          calls++;
          return 'Chama';
        },
      );

      final first = await firstBackend.translate(
        text: 'Blaze',
        fromLang: 'en',
        toLang: 'pt-br',
      );
      expect(first, 'Chama');
      expect(calls, 1);

      // RAM hit on second call.
      final ramHit = await firstBackend.translate(
        text: 'Blaze',
        fromLang: 'en',
        toLang: 'pt-br',
      );
      expect(ramHit, 'Chama');
      expect(calls, 1);

      // Brand-new instance backed by same Drift database hits L2 without MT.
      final secondBackend = DriftMachineTranslationBackend(
        db,
        translateFn: (_, _, _) async => throw StateError('must not be called'),
      );
      final diskHit = await secondBackend.translate(
        text: 'Blaze',
        fromLang: 'en',
        toLang: 'pt-br',
      );
      expect(diskHit, 'Chama');
    });

    test('clearCache clears RAM only and keeps Drift rows', () async {
      var calls = 0;
      final backend = DriftMachineTranslationBackend(
        db,
        translateFn: (text, from, to) async {
          calls++;
          return 'Poção';
        },
      );

      expect(
        await backend.translate(
          text: 'Potion',
          fromLang: 'en',
          toLang: 'pt-br',
        ),
        'Poção',
      );
      expect(calls, 1);

      backend.clearCache();

      // Still served from Drift without re-invoking translateFn.
      expect(
        await backend.translate(
          text: 'Potion',
          fromLang: 'en',
          toLang: 'pt-br',
        ),
        'Poção',
      );
      expect(calls, 1);
      expect(
        await db.getTranslation(
          fromLang: 'en',
          toLang: 'pt-br',
          sourceText: 'Potion',
        ),
        'Poção',
      );
    });

    test('returns null on failure without persisting', () async {
      final backend = DriftMachineTranslationBackend(
        db,
        translateFn: (_, _, _) async => throw Exception('offline'),
      );

      expect(
        await backend.translate(
          text: 'Offline',
          fromLang: 'en',
          toLang: 'pt-br',
        ),
        isNull,
      );
      expect(
        await db.getTranslation(
          fromLang: 'en',
          toLang: 'pt-br',
          sourceText: 'Offline',
        ),
        isNull,
      );
    });

    test('skips translation when empty or langs match', () async {
      var called = false;
      final backend = DriftMachineTranslationBackend(
        db,
        translateFn: (_, _, _) async {
          called = true;
          return 'x';
        },
      );

      expect(
        await backend.translate(text: '', fromLang: 'en', toLang: 'pt-br'),
        '',
      );
      expect(
        await backend.translate(text: 'Same', fromLang: 'en', toLang: 'en'),
        'Same',
      );
      expect(called, isFalse);
    });

    test('seedRamCache populates getCachedSync and clearCache empties it', () {
      final backend = DriftMachineTranslationBackend(
        db,
        translateFn: (_, _, _) async => throw StateError('must not be called'),
      )..seedRamCache(
        fromLang: 'en',
        toLang: 'pt-br',
        entries: const {'Leftovers': 'Restos'},
      );

      expect(
        backend.getCachedSync(
          text: 'Leftovers',
          fromLang: 'en',
          toLang: 'pt-br',
        ),
        'Restos',
      );

      backend.clearCache();

      expect(
        backend.getCachedSync(
          text: 'Leftovers',
          fromLang: 'en',
          toLang: 'pt-br',
        ),
        isNull,
      );
    });
  });
}
