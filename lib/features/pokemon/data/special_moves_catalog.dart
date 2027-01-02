import 'package:flutter/foundation.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';

/// Broad classification of a Pokémon move for UI filtering, badges, and
/// offline curated fallbacks.
enum SpecialMoveCategory { standard, zMove, gMax, maxMove }

/// Curated metadata for a special move that is either absent from PokéAPI
/// (all 33 G-Max Moves) or lacks `learned_by_pokemon` / localized PT-BR copy
/// (all 17 signature Z-Moves).
@immutable
class const SpecialMoveDefinition({
  required final String slug,
  required final String nameEn,
  required final String namePt,
  required final SpecialMoveCategory category,
  required final PokemonType type,
  required final MoveDamageClass damageClass,
  required final String shortEffectEn,
  required final String shortEffectPt,
  required final String effectEn,
  required final String effectPt,
  required final List<ReferencePokemonRef> pokemon,
  final int? power,
}) {
  bool _isPt(String targetLang) =>
      targetLang.trim().toLowerCase().startsWith('pt');

  /// Localized display name for [targetLang] (`pt`/`pt-br` vs English).
  String localizedName(String targetLang) => _isPt(targetLang) ? namePt : nameEn;

  /// Concise localized effect summary for [targetLang].
  String localizedShortEffect(String targetLang) =>
      _isPt(targetLang) ? shortEffectPt : shortEffectEn;

  /// Full localized effect description for [targetLang].
  String localizedEffect(String targetLang) =>
      _isPt(targetLang) ? effectPt : effectEn;
}

/// Base PokéAPI slugs for the 18 generic type Z-Moves (each appears in PokéAPI
/// with `--physical` and `--special` suffixes).
const Set<String> _genericZMoveSlugs = {
  'breakneck-blitz',
  'all-out-pummeling',
  'supersonic-skystrike',
  'acid-downpour',
  'tectonic-rage',
  'continental-crush',
  'savage-spin-out',
  'never-ending-nightmare',
  'corkscrew-crash',
  'inferno-overdrive',
  'hydro-vortex',
  'bloom-doom',
  'gigavolt-havoc',
  'shattered-psyche',
  'subzero-slammer',
  'devastating-drake',
  'black-hole-eclipse',
  'twinkle-tackle',
};

/// Exact PokéAPI slugs for the 19 Dynamax Max Moves (18 attacking types +
/// Max Guard).
const Set<String> _maxMoveSlugs = {
  'max-guard',
  'max-flare',
  'max-flutterby',
  'max-lightning',
  'max-strike',
  'max-knuckle',
  'max-phantasm',
  'max-hailstorm',
  'max-ooze',
  'max-geyser',
  'max-airstream',
  'max-starfall',
  'max-wyrmwind',
  'max-mindstorm',
  'max-rockfall',
  'max-quake',
  'max-darkness',
  'max-overgrowth',
  'max-steelspike',
};

/// All 33 Gen VIII Gigantamax moves mapped to all 34 G-Max form IDs
/// (`10195`–`10228`).
const List<SpecialMoveDefinition> allGMaxMoves = [
  SpecialMoveDefinition(
    slug: 'g-max-vine-lash',
    nameEn: 'G-Max Vine Lash',
    namePt: 'Chicotada G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.grass,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Deals damage to non-Grass foes for 4 turns.',
    shortEffectPt:
        'Causa dano por 4 turnos a oponentes que não sejam do tipo Grama.',
    effectEn:
        'A Grass-type G-Max Move exclusive to Gigantamax Venusaur. Power and category depend on the base move. Deals 1/6 max HP damage each turn for 4 turns to non-Grass-type foes.',
    effectPt:
        'Movimento G-Max do tipo Grama exclusivo de Venusaur Gigantamax. O poder e a categoria dependem do golpe base. Causa 1/6 do HP máximo de dano por 4 turnos a oponentes que não sejam do tipo Grama.',
    pokemon: [ReferencePokemonRef(id: 10195, slug: 'venusaur-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-wildfire',
    nameEn: 'G-Max Wildfire',
    namePt: 'Incêndio G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.fire,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Deals damage to non-Fire foes for 4 turns.',
    shortEffectPt:
        'Causa dano por 4 turnos a oponentes que não sejam do tipo Fogo.',
    effectEn:
        'A Fire-type G-Max Move exclusive to Gigantamax Charizard. Power and category depend on the base move. Deals 1/6 max HP damage each turn for 4 turns to non-Fire-type foes.',
    effectPt:
        'Movimento G-Max do tipo Fogo exclusivo de Charizard Gigantamax. O poder e a categoria dependem do golpe base. Causa 1/6 do HP máximo de dano por 4 turnos a oponentes que não sejam do tipo Fogo.',
    pokemon: [ReferencePokemonRef(id: 10196, slug: 'charizard-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-cannonade',
    nameEn: 'G-Max Cannonade',
    namePt: 'Canhonada G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.water,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Deals damage to non-Water foes for 4 turns.',
    shortEffectPt:
        'Causa dano por 4 turnos a oponentes que não sejam do tipo Água.',
    effectEn:
        'A Water-type G-Max Move exclusive to Gigantamax Blastoise. Power and category depend on the base move. Deals 1/6 max HP damage each turn for 4 turns to non-Water-type foes.',
    effectPt:
        'Movimento G-Max do tipo Água exclusivo de Blastoise Gigantamax. O poder e a categoria dependem do golpe base. Causa 1/6 do HP máximo de dano por 4 turnos a oponentes que não sejam do tipo Água.',
    pokemon: [ReferencePokemonRef(id: 10197, slug: 'blastoise-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-befuddle',
    nameEn: 'G-Max Befuddle',
    namePt: 'Estordoamento G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.bug,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Poisons, paralyzes, or puts all foes to sleep.',
    shortEffectPt: 'Envenena, paralisa ou adormece os oponentes.',
    effectEn:
        'A Bug-type G-Max Move exclusive to Gigantamax Butterfree. Power and category depend on the base move. Randomly poisons, paralyzes, or puts opposing Pokémon to sleep.',
    effectPt:
        'Movimento G-Max do tipo Inseto exclusivo de Butterfree Gigantamax. O poder e a categoria dependem do golpe base. Aleatoriamente envenena, paralisa ou faz os oponentes dormirem.',
    pokemon: [ReferencePokemonRef(id: 10198, slug: 'butterfree-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-volt-crash',
    nameEn: 'G-Max Volt Crash',
    namePt: 'Descarga G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.electric,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Paralyzes all opposing Pokémon.',
    shortEffectPt: 'Paralisa todos os Pokémon oponentes.',
    effectEn:
        'An Electric-type G-Max Move exclusive to Gigantamax Pikachu. Power and category depend on the base move. Paralyzes all opposing Pokémon.',
    effectPt:
        'Movimento G-Max do tipo Elétrico exclusivo de Pikachu Gigantamax. O poder e a categoria dependem do golpe base. Paralisa todos os Pokémon oponentes.',
    pokemon: [ReferencePokemonRef(id: 10199, slug: 'pikachu-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-gold-rush',
    nameEn: 'G-Max Gold Rush',
    namePt: 'Corrida do Ouro G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.normal,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Confuses all foes and scatters coins for money.',
    shortEffectPt: 'Confunde todos os oponentes e espalha moedas.',
    effectEn:
        'A Normal-type G-Max Move exclusive to Gigantamax Meowth. Power and category depend on the base move. Confuses all opposing Pokémon and earns extra prize money after battle.',
    effectPt:
        'Movimento G-Max do tipo Normal exclusivo de Meowth Gigantamax. O poder e a categoria dependem do golpe base. Confunde todos os oponentes e gera dinheiro extra após a batalha.',
    pokemon: [ReferencePokemonRef(id: 10200, slug: 'meowth-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-chi-strike',
    nameEn: 'G-Max Chi Strike',
    namePt: 'Golpe Chi G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.fighting,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Raises allies’ critical-hit ratio.',
    shortEffectPt: 'Aumenta a chance de acerto crítico dos aliados.',
    effectEn:
        'A Fighting-type G-Max Move exclusive to Gigantamax Machamp. Power and category depend on the base move. Increases the critical-hit ratio of the user and its allies.',
    effectPt:
        'Movimento G-Max do tipo Lutador exclusivo de Machamp Gigantamax. O poder e a categoria dependem do golpe base. Aumenta a taxa de acerto crítico do usuário e de seus aliados.',
    pokemon: [ReferencePokemonRef(id: 10201, slug: 'machamp-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-terror',
    nameEn: 'G-Max Terror',
    namePt: 'Terror G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.ghost,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Prevents opposing Pokémon from escaping.',
    shortEffectPt: 'Impede os oponentes de fugir ou trocar.',
    effectEn:
        'A Ghost-type G-Max Move exclusive to Gigantamax Gengar. Power and category depend on the base move. Traps opposing Pokémon so they cannot flee or switch out.',
    effectPt:
        'Movimento G-Max do tipo Fantasma exclusivo de Gengar Gigantamax. O poder e a categoria dependem do golpe base. Prende os Pokémon oponentes, impedindo fuga ou troca.',
    pokemon: [ReferencePokemonRef(id: 10202, slug: 'gengar-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-foam-burst',
    nameEn: 'G-Max Foam Burst',
    namePt: 'Explosão de Espuma G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.water,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Harshly lowers Speed of all foes.',
    shortEffectPt: 'Reduz drasticamente a Velocidade dos oponentes.',
    effectEn:
        'A Water-type G-Max Move exclusive to Gigantamax Kingler. Power and category depend on the base move. Lowers the Speed of all opposing Pokémon by two stages.',
    effectPt:
        'Movimento G-Max do tipo Água exclusivo de Kingler Gigantamax. O poder e a categoria dependem do golpe base. Reduz a Velocidade de todos os Pokémon oponentes em dois estágios.',
    pokemon: [ReferencePokemonRef(id: 10203, slug: 'kingler-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-resonance',
    nameEn: 'G-Max Resonance',
    namePt: 'Ressonância G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.ice,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Reduces damage taken by allies for 5 turns.',
    shortEffectPt: 'Reduz o dano recebido pelos aliados por 5 turnos.',
    effectEn:
        'An Ice-type G-Max Move exclusive to Gigantamax Lapras. Power and category depend on the base move. Activates Aurora Veil on the user’s side for 5 turns to halve damage taken.',
    effectPt:
        'Movimento G-Max do tipo Gelo exclusivo de Lapras Gigantamax. O poder e a categoria dependem do golpe base. Ativa Aurora Veil no lado do usuário por 5 turnos, reduzindo o dano recebido.',
    pokemon: [ReferencePokemonRef(id: 10204, slug: 'lapras-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-cuddle',
    nameEn: 'G-Max Cuddle',
    namePt: 'Abraço G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.normal,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Infatuates foes of the opposite gender.',
    shortEffectPt: 'Apaixona oponentes do sexo oposto.',
    effectEn:
        'A Normal-type G-Max Move exclusive to Gigantamax Eevee. Power and category depend on the base move. Causes opposing Pokémon of the opposite gender to become infatuated.',
    effectPt:
        'Movimento G-Max do tipo Normal exclusivo de Eevee Gigantamax. O poder e a categoria dependem do golpe base. Faz com que oponentes do sexo oposto fiquem apaixonados.',
    pokemon: [ReferencePokemonRef(id: 10205, slug: 'eevee-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-replenish',
    nameEn: 'G-Max Replenish',
    namePt: 'Reposição G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.normal,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'May restore eaten Berries for allies.',
    shortEffectPt: 'Pode restaurar Berries consumidas pelos aliados.',
    effectEn:
        'A Normal-type G-Max Move exclusive to Gigantamax Snorlax. Power and category depend on the base move. Has a 50% chance to restore Berries eaten by the user or its allies.',
    effectPt:
        'Movimento G-Max do tipo Normal exclusivo de Snorlax Gigantamax. O poder e a categoria dependem do golpe base. Tem 50% de chance de restaurar Berries consumidas pelo usuário ou aliados.',
    pokemon: [ReferencePokemonRef(id: 10206, slug: 'snorlax-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-malodor',
    nameEn: 'G-Max Malodor',
    namePt: 'Fedor G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.poison,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Poisons all opposing Pokémon.',
    shortEffectPt: 'Envenena todos os Pokémon oponentes.',
    effectEn:
        'A Poison-type G-Max Move exclusive to Gigantamax Garbodor. Power and category depend on the base move. Poisons all opposing Pokémon.',
    effectPt:
        'Movimento G-Max do tipo Venenoso exclusivo de Garbodor Gigantamax. O poder e a categoria dependem do golpe base. Envenena todos os Pokémon oponentes.',
    pokemon: [ReferencePokemonRef(id: 10207, slug: 'garbodor-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-meltdown',
    nameEn: 'G-Max Meltdown',
    namePt: 'Derretimento G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.steel,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Stops foes from repeating the same move.',
    shortEffectPt: 'Impede os oponentes de repetir o mesmo golpe.',
    effectEn:
        'A Steel-type G-Max Move exclusive to Gigantamax Melmetal. Power and category depend on the base move. Inflicts Torment on opposing Pokémon so they cannot use the same move twice in a row.',
    effectPt:
        'Movimento G-Max do tipo Aço exclusivo de Melmetal Gigantamax. O poder e a categoria dependem do golpe base. Impede que os oponentes usem o mesmo golpe duas vezes seguidas.',
    pokemon: [ReferencePokemonRef(id: 10208, slug: 'melmetal-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-drum-solo',
    nameEn: 'G-Max Drum Solo',
    namePt: 'Solo de Bateria G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.grass,
    damageClass: MoveDamageClass.physical,
    power: 160,
    shortEffectEn: 'Fixed 160 power; ignores target’s Ability.',
    shortEffectPt: 'Poder fixo de 160; ignora a Habilidade do alvo.',
    effectEn:
        'A Grass-type G-Max Move exclusive to Gigantamax Rillaboom with fixed 160 power (category depends on the base move). Strikes the target while ignoring the effects of its Ability.',
    effectPt:
        'Movimento G-Max do tipo Grama exclusivo de Rillaboom Gigantamax com poder fixo de 160 (a categoria depende do golpe base). Atinge o alvo ignorando os efeitos da sua Habilidade.',
    pokemon: [ReferencePokemonRef(id: 10209, slug: 'rillaboom-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-fireball',
    nameEn: 'G-Max Fireball',
    namePt: 'Bola de Fogo G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.fire,
    damageClass: MoveDamageClass.physical,
    power: 160,
    shortEffectEn: 'Fixed 160 power; ignores target’s Ability.',
    shortEffectPt: 'Poder fixo de 160; ignora a Habilidade do alvo.',
    effectEn:
        'A Fire-type G-Max Move exclusive to Gigantamax Cinderace with fixed 160 power (category depends on the base move). Strikes the target while ignoring the effects of its Ability.',
    effectPt:
        'Movimento G-Max do tipo Fogo exclusivo de Cinderace Gigantamax com poder fixo de 160 (a categoria depende do golpe base). Atinge o alvo ignorando os efeitos da sua Habilidade.',
    pokemon: [ReferencePokemonRef(id: 10210, slug: 'cinderace-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-hydrosnipe',
    nameEn: 'G-Max Hydrosnipe',
    namePt: 'Hidrotirador G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.water,
    damageClass: MoveDamageClass.special,
    power: 160,
    shortEffectEn: 'Fixed 160 power; ignores target’s Ability.',
    shortEffectPt: 'Poder fixo de 160; ignora a Habilidade do alvo.',
    effectEn:
        'A Water-type G-Max Move exclusive to Gigantamax Inteleon with fixed 160 power (category depends on the base move). Strikes the target while ignoring the effects of its Ability.',
    effectPt:
        'Movimento G-Max do tipo Água exclusivo de Inteleon Gigantamax com poder fixo de 160 (a categoria depende do golpe base). Atinge o alvo ignorando os efeitos da sua Habilidade.',
    pokemon: [ReferencePokemonRef(id: 10211, slug: 'inteleon-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-wind-rage',
    nameEn: 'G-Max Wind Rage',
    namePt: 'Fúria do Vento G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.flying,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Clears terrains, screens, and entry hazards on both sides.',
    shortEffectPt: 'Remove terrenos, barreiras e armadilhas de ambos os lados.',
    effectEn:
        'A Flying-type G-Max Move exclusive to Gigantamax Corviknight. Power and category depend on the base move. Ends terrains, clears screens (Reflect, Light Screen, Aurora Veil, Safeguard, Mist) on the foe’s side, and removes entry hazards on both sides.',
    effectPt:
        'Movimento G-Max do tipo Voador exclusivo de Corviknight Gigantamax. O poder e a categoria dependem do golpe base. Encerra terrenos, remove barreiras (Reflect, Light Screen, Aurora Veil, Safeguard, Mist) do lado oponente e limpa armadilhas de entrada de ambos os lados.',
    pokemon: [ReferencePokemonRef(id: 10212, slug: 'corviknight-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-gravitas',
    nameEn: 'G-Max Gravitas',
    namePt: 'Gravitas G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.psychic,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Intensifies gravity for 5 turns.',
    shortEffectPt: 'Intensifica a gravidade por 5 turnos.',
    effectEn:
        'A Psychic-type G-Max Move exclusive to Gigantamax Orbeetle. Power and category depend on the base move. Activates Gravity for 5 turns, grounding all Pokémon and boosting accuracy.',
    effectPt:
        'Movimento G-Max do tipo Psíquico exclusivo de Orbeetle Gigantamax. O poder e a categoria dependem do golpe base. Ativa Gravity por 5 turnos, trazendo todos ao solo e aumentando a precisão.',
    pokemon: [ReferencePokemonRef(id: 10213, slug: 'orbeetle-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-stonesurge',
    nameEn: 'G-Max Stonesurge',
    namePt: 'Enxurrada de Pedras G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.water,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Scatters sharp rocks around the opposing team.',
    shortEffectPt: 'Espalha pedras afiadas ao redor do time oponente.',
    effectEn:
        'A Water-type G-Max Move exclusive to Gigantamax Drednaw. Power and category depend on the base move. Sets Stealth Rock on the opposing side of the field.',
    effectPt:
        'Movimento G-Max do tipo Água exclusivo de Drednaw Gigantamax. O poder e a categoria dependem do golpe base. Espalha Stealth Rock no lado oposto do campo.',
    pokemon: [ReferencePokemonRef(id: 10214, slug: 'drednaw-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-volcalith',
    nameEn: 'G-Max Volcalith',
    namePt: 'Vulcalito G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.rock,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Deals damage to non-Rock foes for 4 turns.',
    shortEffectPt:
        'Causa dano por 4 turnos a oponentes que não sejam do tipo Pedra.',
    effectEn:
        'A Rock-type G-Max Move exclusive to Gigantamax Coalossal. Power and category depend on the base move. Deals 1/6 max HP damage each turn for 4 turns to non-Rock-type foes.',
    effectPt:
        'Movimento G-Max do tipo Pedra exclusivo de Coalossal Gigantamax. O poder e a categoria dependem do golpe base. Causa 1/6 do HP máximo de dano por 4 turnos a oponentes que não sejam do tipo Pedra.',
    pokemon: [ReferencePokemonRef(id: 10215, slug: 'coalossal-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-tartness',
    nameEn: 'G-Max Tartness',
    namePt: 'Acidez G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.grass,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Lowers the evasiveness of all foes.',
    shortEffectPt: 'Reduz a evasão de todos os oponentes.',
    effectEn:
        'A Grass-type G-Max Move exclusive to Gigantamax Flapple. Power and category depend on the base move. Lowers the evasiveness of all opposing Pokémon by one stage.',
    effectPt:
        'Movimento G-Max do tipo Grama exclusivo de Flapple Gigantamax. O poder e a categoria dependem do golpe base. Reduz a evasão de todos os Pokémon oponentes em um estágio.',
    pokemon: [ReferencePokemonRef(id: 10216, slug: 'flapple-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-sweetness',
    nameEn: 'G-Max Sweetness',
    namePt: 'Doçura G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.grass,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Cures status conditions of the user and allies.',
    shortEffectPt: 'Cura condições de status do usuário e dos aliados.',
    effectEn:
        'A Grass-type G-Max Move exclusive to Gigantamax Appletun. Power and category depend on the base move. Heals all status conditions affecting the user and its allies.',
    effectPt:
        'Movimento G-Max do tipo Grama exclusivo de Appletun Gigantamax. O poder e a categoria dependem do golpe base. Cura todas as condições de status do usuário e de seus aliados.',
    pokemon: [ReferencePokemonRef(id: 10217, slug: 'appletun-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-sandblast',
    nameEn: 'G-Max Sandblast',
    namePt: 'Tempestade de Areia G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.ground,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Traps foes in a raging sandstorm for 4–5 turns.',
    shortEffectPt: 'Prende os oponentes em areia por 4 a 5 turnos.',
    effectEn:
        'A Ground-type G-Max Move exclusive to Gigantamax Sandaconda. Power and category depend on the base move. Traps opposing Pokémon in a Sand Tomb vortex for 4 to 5 turns.',
    effectPt:
        'Movimento G-Max do tipo Terra exclusivo de Sandaconda Gigantamax. O poder e a categoria dependem do golpe base. Prende os oponentes em um redemoinho de areia por 4 a 5 turnos.',
    pokemon: [ReferencePokemonRef(id: 10218, slug: 'sandaconda-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-stun-shock',
    nameEn: 'G-Max Stun Shock',
    namePt: 'Choque Paralisante G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.electric,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Poisons or paralyzes all opposing Pokémon.',
    shortEffectPt: 'Envenena ou paralisa todos os Pokémon oponentes.',
    effectEn:
        'An Electric-type G-Max Move exclusive to Gigantamax Toxtricity (Amped and Low Key). Power and category depend on the base move. Randomly poisons or paralyzes all opposing Pokémon.',
    effectPt:
        'Movimento G-Max do tipo Elétrico exclusivo de Toxtricity Gigantamax (Amped e Low Key). O poder e a categoria dependem do golpe base. Aleatoriamente envenena ou paralisa todos os oponentes.',
    pokemon: [
      ReferencePokemonRef(id: 10219, slug: 'toxtricity-amped-gmax'),
      ReferencePokemonRef(id: 10228, slug: 'toxtricity-low-key-gmax'),
    ],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-centiferno',
    nameEn: 'G-Max Centiferno',
    namePt: 'Centinferno G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.fire,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Traps foes in flames for 4–5 turns.',
    shortEffectPt: 'Prende os oponentes em chamas por 4 a 5 turnos.',
    effectEn:
        'A Fire-type G-Max Move exclusive to Gigantamax Centiskorch. Power and category depend on the base move. Traps opposing Pokémon in a Fire Spin vortex for 4 to 5 turns.',
    effectPt:
        'Movimento G-Max do tipo Fogo exclusivo de Centiskorch Gigantamax. O poder e a categoria dependem do golpe base. Prende os oponentes em um vórtice de chamas por 4 a 5 turnos.',
    pokemon: [ReferencePokemonRef(id: 10220, slug: 'centiskorch-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-smite',
    nameEn: 'G-Max Smite',
    namePt: 'Punição G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.fairy,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Confuses all opposing Pokémon.',
    shortEffectPt: 'Confunde todos os Pokémon oponentes.',
    effectEn:
        'A Fairy-type G-Max Move exclusive to Gigantamax Hatterene. Power and category depend on the base move. Confuses all opposing Pokémon.',
    effectPt:
        'Movimento G-Max do tipo Fada exclusivo de Hatterene Gigantamax. O poder e a categoria dependem do golpe base. Confunde todos os Pokémon oponentes.',
    pokemon: [ReferencePokemonRef(id: 10221, slug: 'hatterene-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-snooze',
    nameEn: 'G-Max Snooze',
    namePt: 'Soneca G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.dark,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'May make the target drowsy and fall asleep next turn.',
    shortEffectPt: 'Pode deixar o alvo sonolento e dormir no próximo turno.',
    effectEn:
        'A Dark-type G-Max Move exclusive to Gigantamax Grimmsnarl. Power and category depend on the base move. Has a 50% chance to inflict Yawn so the target falls asleep on the next turn.',
    effectPt:
        'Movimento G-Max do tipo Sombrio exclusivo de Grimmsnarl Gigantamax. O poder e a categoria dependem do golpe base. Tem 50% de chance de deixar o alvo sonolento, adormecendo no próximo turno.',
    pokemon: [ReferencePokemonRef(id: 10222, slug: 'grimmsnarl-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-finale',
    nameEn: 'G-Max Finale',
    namePt: 'Gran Finale G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.fairy,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Restores 1/6 max HP to the user and allies.',
    shortEffectPt: 'Restaura 1/6 do HP máximo do usuário e aliados.',
    effectEn:
        'A Fairy-type G-Max Move exclusive to Gigantamax Alcremie. Power and category depend on the base move. Heals the user and its allies for 1/6 of their maximum HP.',
    effectPt:
        'Movimento G-Max do tipo Fada exclusivo de Alcremie Gigantamax. O poder e a categoria dependem do golpe base. Cura o usuário e seus aliados em 1/6 de seu HP máximo.',
    pokemon: [ReferencePokemonRef(id: 10223, slug: 'alcremie-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-steelsurge',
    nameEn: 'G-Max Steelsurge',
    namePt: 'Aço Espinhoso G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.steel,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Scatters sharp steel spikes around the foe’s team.',
    shortEffectPt: 'Espalha espinhos de aço ao redor do time oponente.',
    effectEn:
        'A Steel-type G-Max Move exclusive to Gigantamax Copperajah. Power and category depend on the base move. Scatters Steel-type hazards that damage foes switching into battle.',
    effectPt:
        'Movimento G-Max do tipo Aço exclusivo de Copperajah Gigantamax. O poder e a categoria dependem do golpe base. Espalha espinhos do tipo Aço que causam dano aos oponentes ao entrar em campo.',
    pokemon: [ReferencePokemonRef(id: 10224, slug: 'copperajah-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-depletion',
    nameEn: 'G-Max Depletion',
    namePt: 'Esgotamento G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.dragon,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Reduces PP of the foe’s last used move by 2.',
    shortEffectPt: 'Reduz em 2 o PP do último golpe usado pelo alvo.',
    effectEn:
        'A Dragon-type G-Max Move exclusive to Gigantamax Duraludon. Power and category depend on the base move. Depletes 2 PP from the last move used by each opposing target.',
    effectPt:
        'Movimento G-Max do tipo Dragão exclusivo de Duraludon Gigantamax. O poder e a categoria dependem do golpe base. Reduz em 2 o PP do último movimento usado por cada alvo oponente.',
    pokemon: [ReferencePokemonRef(id: 10225, slug: 'duraludon-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-one-blow',
    nameEn: 'G-Max One Blow',
    namePt: 'Golpe Único G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.dark,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Breaks through Protect and Max Guard.',
    shortEffectPt: 'Atravessa Protect e Max Guard.',
    effectEn:
        'A Dark-type G-Max Move exclusive to Gigantamax Urshifu (Single Strike Style). Power and category depend on the base move. Deals full damage even if the target protects itself.',
    effectPt:
        'Movimento G-Max do tipo Sombrio exclusivo de Urshifu Gigantamax (Single Strike). O poder e a categoria dependem do golpe base. Causa dano total mesmo que o alvo esteja protegido.',
    pokemon: [ReferencePokemonRef(id: 10226, slug: 'urshifu-single-strike-gmax')],
  ),
  SpecialMoveDefinition(
    slug: 'g-max-rapid-flow',
    nameEn: 'G-Max Rapid Flow',
    namePt: 'Fluxo Rápido G-Max',
    category: SpecialMoveCategory.gMax,
    type: PokemonType.water,
    damageClass: MoveDamageClass.physical,
    shortEffectEn: 'Breaks through Protect and Max Guard.',
    shortEffectPt: 'Atravessa Protect e Max Guard.',
    effectEn:
        'A Water-type G-Max Move exclusive to Gigantamax Urshifu (Rapid Strike Style). Power and category depend on the base move. Deals full damage even if the target protects itself.',
    effectPt:
        'Movimento G-Max do tipo Água exclusivo de Urshifu Gigantamax (Rapid Strike). O poder e a categoria dependem do golpe base. Causa dano total mesmo que o alvo esteja protegido.',
    pokemon: [ReferencePokemonRef(id: 10227, slug: 'urshifu-rapid-strike-gmax')],
  ),
];

/// All 17 Gen VII signature Z-Moves mapped to their verified Pokémon IDs.
const List<SpecialMoveDefinition> allSignatureZMoves = [
  SpecialMoveDefinition(
    slug: 'catastropika',
    nameEn: 'Catastropika',
    namePt: 'Catastropika',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.electric,
    damageClass: MoveDamageClass.physical,
    power: 210,
    shortEffectEn: 'Pikachu Z-Move powered up from Volt Tackle.',
    shortEffectPt: 'Z-Move exclusivo de Pikachu a partir de Volt Tackle.',
    effectEn:
        'Pikachu wraps itself in extraordinary electricity using Pikanium Z and charges into the target with full force. Always hits.',
    effectPt:
        'Pikachu se envolve em eletricidade extraordinária usando Pikanium Z e avança com força total contra o alvo. Nunca erra.',
    pokemon: [ReferencePokemonRef(id: 25, slug: 'pikachu')],
  ),
  SpecialMoveDefinition(
    slug: '10-000-000-volt-thunderbolt',
    nameEn: '10,000,000 Volt Thunderbolt',
    namePt: 'Raio de 10.000.000 de Volts',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.electric,
    damageClass: MoveDamageClass.special,
    power: 195,
    shortEffectEn: 'Cap Pikachu Z-Move with a high critical-hit ratio.',
    shortEffectPt: 'Z-Move dos Pikachus de boné com alta chance de crítico.',
    effectEn:
        'Cap Pikachu unleashes seven thunderbolts using Pikashunium Z from Thunderbolt. Lands critical hits much more easily.',
    effectPt:
        'Pikachu de boné dispara sete raios usando Pikashunium Z a partir de Thunderbolt. Tem chance muito maior de acerto crítico.',
    pokemon: [
      ReferencePokemonRef(id: 10094, slug: 'pikachu-original-cap'),
      ReferencePokemonRef(id: 10095, slug: 'pikachu-hoenn-cap'),
      ReferencePokemonRef(id: 10096, slug: 'pikachu-sinnoh-cap'),
      ReferencePokemonRef(id: 10097, slug: 'pikachu-unova-cap'),
      ReferencePokemonRef(id: 10098, slug: 'pikachu-kalos-cap'),
      ReferencePokemonRef(id: 10099, slug: 'pikachu-alola-cap'),
      ReferencePokemonRef(id: 10148, slug: 'pikachu-partner-cap'),
    ],
  ),
  SpecialMoveDefinition(
    slug: 'stoked-sparksurfer',
    nameEn: 'Stoked Sparksurfer',
    namePt: 'Surfista de Faíscas',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.electric,
    damageClass: MoveDamageClass.special,
    power: 175,
    shortEffectEn: 'Alolan Raichu Z-Move; always paralyzes the target.',
    shortEffectPt: 'Z-Move de Alolan Raichu; sempre paralisa o alvo.',
    effectEn:
        'Alolan Raichu attacks at full power using Aloraichium Z from Thunderbolt. Always leaves the target paralyzed.',
    effectPt:
        'Alolan Raichu ataca com força total usando Aloraichium Z a partir de Thunderbolt. Sempre deixa o alvo paralisado.',
    pokemon: [ReferencePokemonRef(id: 10100, slug: 'raichu-alola')],
  ),
  SpecialMoveDefinition(
    slug: 'pulverizing-pancake',
    nameEn: 'Pulverizing Pancake',
    namePt: 'Panqueca Pulverizadora',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.normal,
    damageClass: MoveDamageClass.physical,
    power: 210,
    shortEffectEn: 'Snorlax Z-Move powered up from Giga Impact.',
    shortEffectPt: 'Z-Move exclusivo de Snorlax a partir de Giga Impact.',
    effectEn:
        'Snorlax slams into the target with its entire body using Snorlium Z from Giga Impact. Always hits.',
    effectPt:
        'Snorlax se joga com todo o corpo contra o alvo usando Snorlium Z a partir de Giga Impact. Nunca erra.',
    pokemon: [ReferencePokemonRef(id: 143, slug: 'snorlax')],
  ),
  SpecialMoveDefinition(
    slug: 'extreme-evoboost',
    nameEn: 'Extreme Evoboost',
    namePt: 'Evoboost Extremo',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.normal,
    damageClass: MoveDamageClass.status,
    shortEffectEn: 'Sharply raises Attack, Defense, Sp. Atk, Sp. Def, and Speed.',
    shortEffectPt:
        'Aumenta em 2 estágios Ataque, Defesa, Atq. Esp., Def. Esp. e Velocidade.',
    effectEn:
        'Eevee draws power from all its evolutions using Eevium Z from Last Resort, raising all five core stats by two stages.',
    effectPt:
        'Eevee reúne o poder de todas as suas evoluções usando Eevium Z a partir de Last Resort, elevando seus cinco atributos em dois estágios.',
    pokemon: [ReferencePokemonRef(id: 133, slug: 'eevee')],
  ),
  SpecialMoveDefinition(
    slug: 'genesis-supernova',
    nameEn: 'Genesis Supernova',
    namePt: 'Supernova Gênese',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.psychic,
    damageClass: MoveDamageClass.special,
    power: 185,
    shortEffectEn: 'Mew Z-Move; sets Psychic Terrain after attacking.',
    shortEffectPt: 'Z-Move de Mew; cria Psychic Terrain após o ataque.',
    effectEn:
        'Mew attacks with full power using Mewnium Z from Psychic. Turns the battlefield into Psychic Terrain for 5 turns.',
    effectPt:
        'Mew ataca com força total usando Mewnium Z a partir de Psychic. Transforma o campo em Psychic Terrain por 5 turnos.',
    pokemon: [ReferencePokemonRef(id: 151, slug: 'mew')],
  ),
  SpecialMoveDefinition(
    slug: 'sinister-arrow-raid',
    nameEn: 'Sinister Arrow Raid',
    namePt: 'Chuva de Flechas Sinistras',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.ghost,
    damageClass: MoveDamageClass.physical,
    power: 180,
    shortEffectEn: 'Decidueye Z-Move powered up from Spirit Shackle.',
    shortEffectPt: 'Z-Move exclusivo de Decidueye a partir de Spirit Shackle.',
    effectEn:
        'Decidueye fires countless arrow quills at the target using Decidium Z from Spirit Shackle. Always hits.',
    effectPt:
        'Decidueye dispara inúmeras flechas contra o alvo usando Decidium Z a partir de Spirit Shackle. Nunca erra.',
    pokemon: [ReferencePokemonRef(id: 724, slug: 'decidueye')],
  ),
  SpecialMoveDefinition(
    slug: 'malicious-moonsault',
    nameEn: 'Malicious Moonsault',
    namePt: 'Salto Lunar Malicioso',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.dark,
    damageClass: MoveDamageClass.physical,
    power: 180,
    shortEffectEn: 'Incineroar Z-Move; doubles damage if the target used Minimize.',
    shortEffectPt: 'Z-Move de Incineroar; dobra o dano se o alvo usou Minimize.',
    effectEn:
        'Incineroar dives onto the target in a ring of flames using Incinium Z from Darkest Lariat. Deals double damage if the target has used Minimize. Always hits.',
    effectPt:
        'Incineroar mergulha sobre o alvo em um ringue em chamas usando Incinium Z a partir de Darkest Lariat. Causa o dobro de dano se o alvo tiver usado Minimize. Nunca erra.',
    pokemon: [ReferencePokemonRef(id: 727, slug: 'incineroar')],
  ),
  SpecialMoveDefinition(
    slug: 'oceanic-operetta',
    nameEn: 'Oceanic Operetta',
    namePt: 'Opereta Oceânica',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.water,
    damageClass: MoveDamageClass.special,
    power: 195,
    shortEffectEn: 'Primarina Z-Move powered up from Sparkling Aria.',
    shortEffectPt: 'Z-Move exclusivo de Primarina a partir de Sparkling Aria.',
    effectEn:
        'Primarina summons a colossal balloon of water with its voice using Primarium Z from Sparkling Aria. Always hits.',
    effectPt:
        'Primarina invoca uma esfera colossal de água com sua voz usando Primarium Z a partir de Sparkling Aria. Nunca erra.',
    pokemon: [ReferencePokemonRef(id: 730, slug: 'primarina')],
  ),
  SpecialMoveDefinition(
    slug: 'splintered-stormshards',
    nameEn: 'Splintered Stormshards',
    namePt: 'Estilhaços da Tempestade',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.rock,
    damageClass: MoveDamageClass.physical,
    power: 190,
    shortEffectEn: 'Lycanroc Z-Move; clears any active terrain.',
    shortEffectPt: 'Z-Move de Lycanroc; remove qualquer terreno ativo.',
    effectEn:
        'Lycanroc attacks with full power using Lycanium Z from Stone Edge. Destroys any active terrain on the battlefield.',
    effectPt:
        'Lycanroc ataca com força total usando Lycanium Z a partir de Stone Edge. Destrói qualquer terreno ativo no campo de batalha.',
    pokemon: [
      ReferencePokemonRef(id: 745, slug: 'lycanroc-midday'),
      ReferencePokemonRef(id: 10126, slug: 'lycanroc-midnight'),
      ReferencePokemonRef(id: 10152, slug: 'lycanroc-dusk'),
    ],
  ),
  SpecialMoveDefinition(
    slug: 'lets-snuggle-forever',
    nameEn: "Let's Snuggle Forever",
    namePt: 'Abraço Eterno',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.fairy,
    damageClass: MoveDamageClass.physical,
    power: 190,
    shortEffectEn: 'Mimikyu Z-Move powered up from Play Rough.',
    shortEffectPt: 'Z-Move exclusivo de Mimikyu a partir de Play Rough.',
    effectEn:
        'Mimikyu unleashes its pent-up fury inside its disguise using Mimikium Z from Play Rough. Always hits.',
    effectPt:
        'Mimikyu libera toda a sua fúria sob o disfarce usando Mimikium Z a partir de Play Rough. Nunca erra.',
    pokemon: [
      ReferencePokemonRef(id: 778, slug: 'mimikyu-disguised'),
      ReferencePokemonRef(id: 10143, slug: 'mimikyu-busted'),
      ReferencePokemonRef(id: 10144, slug: 'mimikyu-totem-disguised'),
      ReferencePokemonRef(id: 10145, slug: 'mimikyu-totem-busted'),
    ],
  ),
  SpecialMoveDefinition(
    slug: 'clangorous-soulblaze',
    nameEn: 'Clangorous Soulblaze',
    namePt: 'Alma Estrondosa em Chamas',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.dragon,
    damageClass: MoveDamageClass.special,
    power: 185,
    shortEffectEn: 'Hits all foes and raises all five stats by 1 stage.',
    shortEffectPt:
        'Atinge todos os oponentes e aumenta todos os atributos em 1 estágio.',
    effectEn:
        'Kommo-o attacks all opposing Pokémon using Kommonium Z from Clanging Scales, then raises Attack, Defense, Sp. Atk, Sp. Def, and Speed by one stage.',
    effectPt:
        'Kommo-o atinge todos os oponentes usando Kommonium Z a partir de Clanging Scales e aumenta Ataque, Defesa, Atq. Esp., Def. Esp. e Velocidade em um estágio.',
    pokemon: [
      ReferencePokemonRef(id: 784, slug: 'kommo-o'),
      ReferencePokemonRef(id: 10146, slug: 'kommo-o-totem'),
    ],
  ),
  SpecialMoveDefinition(
    slug: 'guardian-of-alola',
    nameEn: 'Guardian of Alola',
    namePt: 'Guardião de Alola',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.fairy,
    damageClass: MoveDamageClass.special,
    shortEffectEn: 'Cuts the target’s current HP by 75%.',
    shortEffectPt: 'Reduz em 75% o HP atual do alvo.',
    effectEn:
        "The Tapu guardians summon Alola's land spirit using Tapunium Z from Nature's Madness, dealing damage equal to 75% of the target's remaining HP.",
    effectPt:
        "Os guardiões Tapu invocam o espírito da terra de Alola usando Tapunium Z a partir de Nature's Madness, causando dano igual a 75% do HP atual do alvo.",
    pokemon: [
      ReferencePokemonRef(id: 785, slug: 'tapu-koko'),
      ReferencePokemonRef(id: 786, slug: 'tapu-lele'),
      ReferencePokemonRef(id: 787, slug: 'tapu-bulu'),
      ReferencePokemonRef(id: 788, slug: 'tapu-fini'),
    ],
  ),
  SpecialMoveDefinition(
    slug: 'searing-sunraze-smash',
    nameEn: 'Searing Sunraze Smash',
    namePt: 'Impacto Solar Abrasador',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.steel,
    damageClass: MoveDamageClass.physical,
    power: 200,
    shortEffectEn: 'Ignores the target’s Ability.',
    shortEffectPt: 'Ignora a Habilidade do alvo.',
    effectEn:
        'Solgaleo or Dusk Mane Necrozma attacks with full power using Solganium Z from Sunsteel Strike. Ignores the target’s Ability.',
    effectPt:
        'Solgaleo ou Necrozma Dusk Mane ataca com força total usando Solganium Z a partir de Sunsteel Strike. Ignora a Habilidade do alvo.',
    pokemon: [
      ReferencePokemonRef(id: 791, slug: 'solgaleo'),
      ReferencePokemonRef(id: 10155, slug: 'necrozma-dusk'),
    ],
  ),
  SpecialMoveDefinition(
    slug: 'menacing-moonraze-maelstrom',
    nameEn: 'Menacing Moonraze Maelstrom',
    namePt: 'Turbilhão Lunar Ameaçador',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.ghost,
    damageClass: MoveDamageClass.special,
    power: 200,
    shortEffectEn: 'Ignores the target’s Ability.',
    shortEffectPt: 'Ignora a Habilidade do alvo.',
    effectEn:
        'Lunala or Dawn Wings Necrozma attacks with full power using Lunalium Z from Moongeist Beam. Ignores the target’s Ability.',
    effectPt:
        'Lunala ou Necrozma Dawn Wings ataca com força total usando Lunalium Z a partir de Moongeist Beam. Ignora a Habilidade do alvo.',
    pokemon: [
      ReferencePokemonRef(id: 792, slug: 'lunala'),
      ReferencePokemonRef(id: 10156, slug: 'necrozma-dawn'),
    ],
  ),
  SpecialMoveDefinition(
    slug: 'light-that-burns-the-sky',
    nameEn: 'Light That Burns the Sky',
    namePt: 'Luz que Queima o Céu',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.psychic,
    damageClass: MoveDamageClass.special,
    power: 200,
    shortEffectEn: 'Uses higher Atk/Sp. Atk stat; ignores Ability.',
    shortEffectPt: 'Usa o maior entre Atq./Atq. Esp.; ignora Habilidade.',
    effectEn:
        'Ultra Necrozma unleashes blinding light using Ultranecrozium Z from Photon Geyser. Deals damage using the higher offensive stat and ignores the target’s Ability.',
    effectPt:
        'Ultra Necrozma libera uma luz ofuscante usando Ultranecrozium Z a partir de Photon Geyser. Usa o maior atributo ofensivo e ignora a Habilidade do alvo.',
    pokemon: [ReferencePokemonRef(id: 10157, slug: 'necrozma-ultra')],
  ),
  SpecialMoveDefinition(
    slug: 'soul-stealing-7-star-strike',
    nameEn: 'Soul-Stealing 7-Star Strike',
    namePt: 'Golpe de 7 Estrelas Rouba-Alma',
    category: SpecialMoveCategory.zMove,
    type: PokemonType.ghost,
    damageClass: MoveDamageClass.physical,
    power: 195,
    shortEffectEn: 'Marshadow Z-Move powered up from Spectral Thief.',
    shortEffectPt: 'Z-Move exclusivo de Marshadow a partir de Spectral Thief.',
    effectEn:
        'Marshadow launches a barrage of spectral punches and kicks using Marshadium Z from Spectral Thief. Always hits.',
    effectPt:
        'Marshadow desfere uma sequência de socos e chutes espectrais usando Marshadium Z a partir de Spectral Thief. Nunca erra.',
    pokemon: [ReferencePokemonRef(id: 802, slug: 'marshadow')],
  ),
];

final Map<String, SpecialMoveDefinition> _gMaxBySlug = {
  for (final move in allGMaxMoves) move.slug: move,
};

final Map<String, SpecialMoveDefinition> _signatureZBySlug = {
  for (final move in allSignatureZMoves) move.slug: move,
};

final Map<int, List<SpecialMoveDefinition>> _specialMovesByPokemonId = () {
  final map = <int, List<SpecialMoveDefinition>>{};
  for (final move in [...allSignatureZMoves, ...allGMaxMoves]) {
    for (final ref in move.pokemon) {
      map.putIfAbsent(ref.id, () => []).add(move);
    }
  }
  return {
    for (final entry in map.entries)
      entry.key: List<SpecialMoveDefinition>.unmodifiable(entry.value),
  };
}();

String _normalizeSlug(String slug) => slug.trim().toLowerCase();

String _stripDamageClassSuffix(String slug) {
  if (slug.endsWith('--physical')) {
    return slug.substring(0, slug.length - '--physical'.length);
  }
  if (slug.endsWith('--special')) {
    return slug.substring(0, slug.length - '--special'.length);
  }
  return slug;
}

/// Classifies a move [slug] into Z-Move, G-Max Move, Max Move, or standard.
SpecialMoveCategory categoryForMoveSlug(String slug) {
  final normalized = _normalizeSlug(slug);
  if (normalized.isEmpty) return SpecialMoveCategory.standard;
  if (_gMaxBySlug.containsKey(normalized) || normalized.startsWith('g-max-')) {
    return SpecialMoveCategory.gMax;
  }
  if (_signatureZBySlug.containsKey(normalized) ||
      _genericZMoveSlugs.contains(_stripDamageClassSuffix(normalized))) {
    return SpecialMoveCategory.zMove;
  }
  if (_maxMoveSlugs.contains(normalized)) {
    return SpecialMoveCategory.maxMove;
  }
  return SpecialMoveCategory.standard;
}

/// Returns the curated G-Max move definition for [slug], or `null`.
SpecialMoveDefinition? gMaxMoveBySlug(String slug) =>
    _gMaxBySlug[_normalizeSlug(slug)];

/// Returns the curated signature Z-Move definition for [slug], or `null`.
SpecialMoveDefinition? signatureZMoveBySlug(String slug) =>
    _signatureZBySlug[_normalizeSlug(slug)];

/// Returns a curated G-Max or signature Z-Move definition for [slug], or `null`.
SpecialMoveDefinition? curatedSpecialMoveBySlug(String slug) {
  final normalized = _normalizeSlug(slug);
  return _gMaxBySlug[normalized] ?? _signatureZBySlug[normalized];
}

/// Returns all curated signature Z-Moves and G-Max moves usable by [pokemonId].
List<SpecialMoveDefinition> specialMovesForPokemonId(int pokemonId) =>
    _specialMovesByPokemonId[pokemonId] ?? const [];

/// Converts a [SpecialMoveDefinition] into a [ReferenceMoveDetail] localized
/// for [targetLang].
ReferenceMoveDetail toReferenceMoveDetail(
  SpecialMoveDefinition def, {
  required String targetLang,
}) {
  return ReferenceMoveDetail(
    slug: def.slug,
    name: def.localizedName(targetLang),
    type: def.type,
    damageClass: def.damageClass,
    power: def.power,
    pp: def.category == SpecialMoveCategory.zMove ? 1 : null,
    effect: def.localizedEffect(targetLang),
    shortEffect: def.localizedShortEffect(targetLang),
    learnedByPokemon: def.pokemon,
  );
}

/// Converts a [SpecialMoveDefinition] into a [MoveDetailSummary] localized for
/// [targetLang].
MoveDetailSummary toMoveDetailSummary(
  SpecialMoveDefinition def, {
  required String targetLang,
}) {
  return MoveDetailSummary(
    slug: def.slug,
    name: def.localizedName(targetLang),
    type: def.type,
    damageClass: def.damageClass,
    power: def.power,
    pp: def.category == SpecialMoveCategory.zMove ? 1 : null,
    shortEffect: def.localizedShortEffect(targetLang),
  );
}
