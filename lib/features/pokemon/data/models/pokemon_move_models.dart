import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/poke_api_localized_text.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';

/// Chronological PokéAPI version-group ordering (oldest → newest).
const List<String> _versionGroupOrder = [
  'red-blue',
  'yellow',
  'gold-silver',
  'crystal',
  'ruby-sapphire',
  'emerald',
  'firered-leafgreen',
  'colosseum',
  'xd',
  'diamond-pearl',
  'platinum',
  'heartgold-soulsilver',
  'black-white',
  'black-2-white-2',
  'x-y',
  'omega-ruby-alpha-sapphire',
  'sun-moon',
  'ultra-sun-ultra-moon',
  'lets-go-pikachu-lets-go-eevee',
  'sword-shield',
  'the-isle-of-armor',
  'the-crown-tundra',
  'brilliant-diamond-and-shining-pearl',
  'legends-arceus',
  'scarlet-violet',
  'the-teal-mask',
  'the-indigo-disk',
];

final Map<String, int> _versionGroupRanks = {
  for (var i = 0; i < _versionGroupOrder.length; i++) _versionGroupOrder[i]: i,
};

int? _versionGroupRank(String versionGroup) {
  if (versionGroup.isEmpty) return null;
  return _versionGroupRanks[versionGroup.toLowerCase()];
}

/// Parses a PokéAPI `/pokemon/:id` `moves` array into deduplicated,
/// deterministically sorted [PokemonMoveEntry] items.
///
/// For each `(moveSlug, learnMethod)` pair, the entry from the latest known
/// version group is kept (falling back to the last encountered entry when
/// either version group is unrecognized).
List<PokemonMoveEntry> parsePokemonMovesJson(List<dynamic>? movesJson) {
  if (movesJson == null || movesJson.isEmpty) {
    return const [];
  }

  final deduped = <(String, MoveLearnMethod), PokemonMoveEntry>{};

  for (final rawMove in movesJson) {
    if (rawMove is! Map<Object?, Object?>) continue;
    final moveMap = rawMove['move'];
    if (moveMap is! Map<Object?, Object?>) continue;
    final slug = (moveMap['name'] as String? ?? '').trim();
    if (slug.isEmpty) continue;

    final rawDetails = rawMove['version_group_details'];
    if (rawDetails is! List<dynamic> || rawDetails.isEmpty) continue;

    for (final rawDetail in rawDetails) {
      if (rawDetail is! Map<Object?, Object?>) continue;
      final methodMap = rawDetail['move_learn_method'];
      final methodName = methodMap is Map<Object?, Object?>
          ? (methodMap['name'] as String? ?? '')
          : '';
      final learnMethod = MoveLearnMethod.fromApiName(methodName);
      final levelLearnedAt = (rawDetail['level_learned_at'] as num?)?.toInt() ?? 0;
      final versionGroupMap = rawDetail['version_group'];
      final versionGroup = versionGroupMap is Map<Object?, Object?>
          ? (versionGroupMap['name'] as String? ?? '')
          : '';

      final candidate = PokemonMoveEntry(
        slug: slug,
        learnMethod: learnMethod,
        levelLearnedAt: levelLearnedAt,
        versionGroup: versionGroup,
      );

      final key = (slug, learnMethod);
      final existing = deduped[key];
      if (existing == null || _shouldReplace(existing, candidate)) {
        deduped[key] = candidate;
      }
    }
  }

  final entries = deduped.values.toList()
    ..sort((a, b) {
      final methodCmp = a.learnMethod.index.compareTo(b.learnMethod.index);
      if (methodCmp != 0) return methodCmp;

      if (a.learnMethod == MoveLearnMethod.levelUp) {
        final levelCmp = a.levelLearnedAt.compareTo(b.levelLearnedAt);
        if (levelCmp != 0) return levelCmp;
      }

      return a.slug.compareTo(b.slug);
    });

  return entries;
}

bool _shouldReplace(PokemonMoveEntry existing, PokemonMoveEntry candidate) {
  final existingRank = _versionGroupRank(existing.versionGroup);
  final candidateRank = _versionGroupRank(candidate.versionGroup);
  return switch ((existingRank, candidateRank)) {
    (final int e, final int c) => c >= e,
    _ => true,
  };
}

/// Parses a PokéAPI `/move/:slug` response into a [MoveDetailSummary].
MoveDetailSummary parseMoveDetailJson(
  Map<String, dynamic> json, {
  String targetLang = 'en',
}) {
  final slug = (json['name'] as String? ?? '').trim();
  final fallbackName = formatMoveSlug(slug);

  final namesList = _extractMapList(json['names']);
  final localizedName =
      PokeApiLocalizedText.pickName(
        namesList,
        targetLang,
        fallback: fallbackName,
      ) ??
      fallbackName;

  final typeMap = json['type'];
  final typeName = typeMap is Map<Object?, Object?>
      ? typeMap['name'] as String?
      : null;
  final type = typeName == null ? null : PokemonType.fromApiName(typeName);

  final damageClassMap = json['damage_class'];
  final damageClassName = damageClassMap is Map<Object?, Object?>
      ? damageClassMap['name'] as String?
      : null;
  final damageClass = damageClassName == null
      ? null
      : MoveDamageClass.fromApiName(damageClassName);

  final power = (json['power'] as num?)?.toInt();
  final accuracy = (json['accuracy'] as num?)?.toInt();
  final pp = (json['pp'] as num?)?.toInt();

  final effectEntries = _extractMapList(json['effect_entries']);
  final rawEffect = _pickShortEffect(effectEntries, targetLang);
  final effectChance = json['effect_chance'];
  final shortEffect = rawEffect == null
      ? null
      : _normalizeEffectText(rawEffect, effectChance);

  return MoveDetailSummary(
    slug: slug,
    name: localizedName,
    type: type,
    damageClass: damageClass,
    power: power,
    accuracy: accuracy,
    pp: pp,
    shortEffect: shortEffect,
  );
}

List<Map<String, dynamic>> _extractMapList(dynamic raw) {
  if (raw is! List<dynamic>) return const [];
  final result = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is Map<String, dynamic>) {
      result.add(item);
    } else if (item is Map<Object?, Object?>) {
      result.add(Map<String, dynamic>.from(item));
    }
  }
  return result;
}

String? _pickShortEffect(
  List<Map<String, dynamic>> entries,
  String targetLang,
) {
  if (entries.isEmpty) return null;

  String? findForLang(String lang) {
    for (final entry in entries) {
      final language = entry['language'];
      final langName = language is Map<Object?, Object?>
          ? language['name'] as String?
          : null;
      if (langName != lang) continue;
      final effect = entry['short_effect'] as String?;
      if (effect != null && effect.trim().isNotEmpty) return effect;
    }
    return null;
  }

  final preferred = findForLang(targetLang);
  if (preferred != null) return preferred;

  final english = findForLang('en');
  if (english != null) return english;

  for (final entry in entries) {
    final effect = entry['short_effect'] as String?;
    if (effect != null && effect.trim().isNotEmpty) return effect;
  }
  return null;
}

String _normalizeEffectText(String raw, dynamic effectChance) {
  var text = raw.replaceAll('\n', ' ').replaceAll('\f', ' ').trim();
  if (effectChance != null) {
    text = text.replaceAll(r'$effect_chance', effectChance.toString());
  }
  return text;
}
