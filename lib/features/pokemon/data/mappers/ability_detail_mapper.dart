import 'package:pokedex_app/core/locale/poke_api_localized_text.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/ability_detail.dart';

final RegExp _trailingResourceIdPattern = RegExp(r'/(\d+)/?$');
final RegExp _whitespacePattern = RegExp(r'\s+');

/// Maps a raw PokéAPI `/ability/{slug}` JSON payload to [AbilityDetail].
AbilityDetail mapAbilityDetailJson(
  Map<String, dynamic> json, {
  required String fallbackSlug,
  String targetLang = 'en',
}) {
  final rawName = json['name'];
  final slug = rawName is String && rawName.trim().isNotEmpty
      ? rawName.trim().toLowerCase()
      : fallbackSlug.trim().toLowerCase();

  final formattedFallback = AbilityDetail.formatSlug(slug);
  final names = _mapList(json['names']);
  final displayName =
      PokeApiLocalizedText.pickName(
        names,
        targetLang,
        fallback: formattedFallback,
      ) ??
      formattedFallback;

  final effectEntries = _mapList(json['effect_entries']);
  var shortEffect = _pickEffectText(
    effectEntries,
    targetLang,
    textKey: 'short_effect',
  );
  var effect = _pickEffectText(
    effectEntries,
    targetLang,
    textKey: 'effect',
  );

  if (shortEffect == null && effect == null) {
    final flavorEntries = _mapList(json['flavor_text_entries']);
    final flavorText = _normalizeText(
      PokeApiLocalizedText.pickFlavorText(flavorEntries, targetLang),
    );
    shortEffect = flavorText;
    effect = flavorText;
  }

  final pokemon = _parsePokemonEntries(json['pokemon']);

  return AbilityDetail(
    slug: slug,
    displayName: displayName,
    shortEffect: shortEffect,
    effect: effect,
    pokemon: pokemon,
  );
}

List<Map<String, dynamic>> _mapList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<Map<String, dynamic>>().toList();
}

String? _pickEffectText(
  List<Map<String, dynamic>> entries,
  String targetLang, {
  required String textKey,
}) {
  final preferred = _findEffectEntry(entries, targetLang, textKey);
  if (preferred != null) return preferred;
  if (targetLang != 'en') {
    return _findEffectEntry(entries, 'en', textKey);
  }
  return null;
}

String? _findEffectEntry(
  List<Map<String, dynamic>> entries,
  String lang,
  String textKey,
) {
  for (final entry in entries) {
    final language = entry['language'];
    if (language is! Map<String, dynamic>) continue;
    if (language['name'] != lang) continue;
    final text = _normalizeText(entry[textKey] as String?);
    if (text != null) return text;
  }
  return null;
}

String? _normalizeText(String? raw) {
  if (raw == null) return null;
  final normalized = raw
      .replaceAll('\n', ' ')
      .replaceAll('\f', ' ')
      .replaceAll('\r', ' ')
      .replaceAll(_whitespacePattern, ' ')
      .trim();
  return normalized.isEmpty ? null : normalized;
}

List<AbilityPokemonEntry> _parsePokemonEntries(Object? rawPokemon) {
  if (rawPokemon is! List) return const [];

  final seenIds = <int>{};
  final entries = <AbilityPokemonEntry>[];

  for (final item in rawPokemon) {
    if (item is! Map<String, dynamic>) continue;
    final pokemonMap = item['pokemon'];
    if (pokemonMap is! Map<String, dynamic>) continue;

    final url = pokemonMap['url'];
    if (url is! String) continue;

    final idMatch = _trailingResourceIdPattern.firstMatch(url.trim());
    if (idMatch == null) continue;

    final pokemonId = int.tryParse(idMatch.group(1)!);
    if (pokemonId == null || pokemonId <= 0) continue;
    if (!seenIds.add(pokemonId)) continue;

    final rawSlug = pokemonMap['name'];
    final slug = rawSlug is String ? rawSlug.trim().toLowerCase() : '';
    final isHidden = item['is_hidden'] == true;

    entries.add(
      AbilityPokemonEntry(
        pokemonId: pokemonId,
        slug: slug,
        isHidden: isHidden,
      ),
    );
  }

  entries.sort((a, b) => a.pokemonId.compareTo(b.pokemonId));
  return entries;
}
