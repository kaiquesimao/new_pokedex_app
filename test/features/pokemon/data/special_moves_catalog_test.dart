import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/data/special_moves_catalog.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';

void main() {
  group('allGMaxMoves', () {
    test('contains all 33 G-Max moves covering all 34 form IDs 10195..10228', () {
      expect(allGMaxMoves, hasLength(33));

      final slugs = allGMaxMoves.map((m) => m.slug).toSet();
      expect(slugs, hasLength(33));

      final formIds = allGMaxMoves
          .expand((m) => m.pokemon.map((p) => p.id))
          .toSet();
      final expectedIds = {for (var id = 10195; id <= 10228; id++) id};
      expect(formIds, expectedIds);

      for (final move in allGMaxMoves) {
        expect(move.category, SpecialMoveCategory.gMax);
        expect(move.nameEn, isNotEmpty);
        expect(move.namePt, isNotEmpty);
        expect(move.shortEffectEn, isNotEmpty);
        expect(move.shortEffectPt, isNotEmpty);
        expect(move.effectEn, isNotEmpty);
        expect(move.effectPt, isNotEmpty);
        expect(gMaxMoveBySlug(move.slug), same(move));
        expect(curatedSpecialMoveBySlug(move.slug), same(move));
      }
    });

    test('maps both Toxtricity G-Max forms to g-max-stun-shock', () {
      final move = gMaxMoveBySlug('g-max-stun-shock');
      expect(move, isNotNull);
      expect(move!.pokemon.map((p) => p.id).toSet(), {10219, 10228});
    });

    test('assigns fixed power 160 to Galar starter G-Max moves', () {
      for (final slug in const [
        'g-max-drum-solo',
        'g-max-fireball',
        'g-max-hydrosnipe',
      ]) {
        expect(gMaxMoveBySlug(slug)?.power, 160);
      }
    });
  });

  group('allSignatureZMoves', () {
    test('contains all 17 signature Z-Moves with localized EN/PT-BR text', () {
      expect(allSignatureZMoves, hasLength(17));

      final slugs = allSignatureZMoves.map((m) => m.slug).toSet();
      expect(slugs, hasLength(17));

      for (final move in allSignatureZMoves) {
        expect(move.category, SpecialMoveCategory.zMove);
        expect(move.pokemon, isNotEmpty);
        expect(move.nameEn, isNotEmpty);
        expect(move.namePt, isNotEmpty);
        expect(move.shortEffectEn, isNotEmpty);
        expect(move.shortEffectPt, isNotEmpty);
        expect(move.effectEn, isNotEmpty);
        expect(move.effectPt, isNotEmpty);
        expect(signatureZMoveBySlug(move.slug), same(move));
        expect(curatedSpecialMoveBySlug(move.slug), same(move));
      }
    });

    test('maps key multi-form signature Z-Moves accurately', () {
      expect(
        signatureZMoveBySlug('10-000-000-volt-thunderbolt')
            ?.pokemon
            .map((p) => p.id)
            .toSet(),
        {10094, 10095, 10096, 10097, 10098, 10099, 10148},
      );
      expect(
        signatureZMoveBySlug('splintered-stormshards')
            ?.pokemon
            .map((p) => p.id)
            .toSet(),
        {745, 10126, 10152},
      );
      expect(
        signatureZMoveBySlug('lets-snuggle-forever')
            ?.pokemon
            .map((p) => p.id)
            .toSet(),
        {778, 10143, 10144, 10145},
      );
      expect(
        signatureZMoveBySlug('clangorous-soulblaze')
            ?.pokemon
            .map((p) => p.id)
            .toSet(),
        {784, 10146},
      );
      expect(
        signatureZMoveBySlug('guardian-of-alola')
            ?.pokemon
            .map((p) => p.id)
            .toSet(),
        {785, 786, 787, 788},
      );
      expect(
        signatureZMoveBySlug('searing-sunraze-smash')
            ?.pokemon
            .map((p) => p.id)
            .toSet(),
        {791, 10155},
      );
      expect(
        signatureZMoveBySlug('menacing-moonraze-maelstrom')
            ?.pokemon
            .map((p) => p.id)
            .toSet(),
        {792, 10156},
      );
    });
  });

  group('categoryForMoveSlug', () {
    test('classifies G-Max, signature/generic Z-Moves, Max Moves, and standard', () {
      expect(categoryForMoveSlug('g-max-wildfire'), SpecialMoveCategory.gMax);
      expect(categoryForMoveSlug('G-MAX-CANNONADE'), SpecialMoveCategory.gMax);

      expect(categoryForMoveSlug('catastropika'), SpecialMoveCategory.zMove);
      expect(
        categoryForMoveSlug('10-000-000-volt-thunderbolt'),
        SpecialMoveCategory.zMove,
      );
      expect(
        categoryForMoveSlug('breakneck-blitz--physical'),
        SpecialMoveCategory.zMove,
      );
      expect(
        categoryForMoveSlug('twinkle-tackle--special'),
        SpecialMoveCategory.zMove,
      );
      expect(
        categoryForMoveSlug('inferno-overdrive'),
        SpecialMoveCategory.zMove,
      );

      expect(categoryForMoveSlug('max-flare'), SpecialMoveCategory.maxMove);
      expect(categoryForMoveSlug('max-guard'), SpecialMoveCategory.maxMove);

      expect(categoryForMoveSlug('thunderbolt'), SpecialMoveCategory.standard);
      expect(categoryForMoveSlug('flamethrower'), SpecialMoveCategory.standard);
      expect(categoryForMoveSlug(''), SpecialMoveCategory.standard);
    });
  });

  group('specialMovesForPokemonId & converters', () {
    test('returns expected special moves per Pokémon ID', () {
      expect(
        specialMovesForPokemonId(25).map((m) => m.slug).toList(),
        ['catastropika'],
      );
      expect(
        specialMovesForPokemonId(10196).map((m) => m.slug).toList(),
        ['g-max-wildfire'],
      );
      expect(
        specialMovesForPokemonId(10228).map((m) => m.slug).toList(),
        ['g-max-stun-shock'],
      );
      expect(specialMovesForPokemonId(1), isEmpty);
    });

    test('converts definitions into localized ReferenceMoveDetail and MoveDetailSummary', () {
      final wildfire = gMaxMoveBySlug('g-max-wildfire')!;
      final refEn = toReferenceMoveDetail(wildfire, targetLang: 'en');
      final refPt = toReferenceMoveDetail(wildfire, targetLang: 'pt-br');
      final summaryPt = toMoveDetailSummary(wildfire, targetLang: 'pt-br');

      expect(refEn.name, 'G-Max Wildfire');
      expect(refEn.type, PokemonType.fire);
      expect(refEn.pp, isNull);
      expect(refEn.learnedByPokemon.single.id, 10196);

      expect(refPt.name, 'Incêndio G-Max');
      expect(refPt.shortEffect, wildfire.shortEffectPt);
      expect(refPt.effect, wildfire.effectPt);

      expect(summaryPt.name, 'Incêndio G-Max');
      expect(summaryPt.damageClass, MoveDamageClass.special);
      expect(summaryPt.pp, isNull);

      final catastropika = signatureZMoveBySlug('catastropika')!;
      final zRef = toReferenceMoveDetail(catastropika, targetLang: 'en');
      final zSummary = toMoveDetailSummary(catastropika, targetLang: 'en');
      expect(zRef.pp, 1);
      expect(zRef.power, 210);
      expect(zSummary.pp, 1);
      expect(zSummary.power, 210);
    });
  });
}
