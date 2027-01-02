import 'package:flutter/foundation.dart';

/// Lightweight candidate representation used by [PokemonSearchMatcher]
/// and autocomplete suggestions.
@immutable
class const PokemonSearchCandidate({
  required final int pokemonId,
  required final String slug,
  final String localizedName = '',
  final int? regionalNumber,
  final String? spriteUrl,
}) {
  /// Prefers a non-empty [localizedName], falling back to a formatted [slug].
  String get displayName {
    final trimmed = localizedName.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return formatSlug(slug);
  }

  /// Prefers [regionalNumber] when available, otherwise the national [pokemonId].
  int get displayNumber => regionalNumber ?? pokemonId;

  /// Converts a PokéAPI slug like `mr-mime` to `Mr Mime`.
  static String formatSlug(String slug) {
    if (slug.isEmpty) return '';
    return slug
        .split('-')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PokemonSearchCandidate &&
        other.pokemonId == pokemonId &&
        other.slug == slug &&
        other.localizedName == localizedName &&
        other.regionalNumber == regionalNumber &&
        other.spriteUrl == spriteUrl;
  }

  @override
  int get hashCode =>
      Object.hash(pokemonId, slug, localizedName, regionalNumber, spriteUrl);

  @override
  String toString() =>
      'PokemonSearchCandidate(pokemonId: $pokemonId, slug: $slug, '
      'localizedName: $localizedName, regionalNumber: $regionalNumber)';
}

/// Deterministic numeric + accent-insensitive name matcher and ranker
/// for Pokédex search and autocomplete.
abstract final class PokemonSearchMatcher {
  static const int _scoreExactNumber = 0;
  static const int _scorePrefixNumber = 1;
  static const int _scoreExactName = 2;
  static const int _scorePrefixName = 3;
  static const int _scoreContainsName = 4;

  static final RegExp _digitsOnlyPattern = RegExp(r'^\d+$');
  static final RegExp _separatorPattern = RegExp(r'[-_.\s]+');

  static const Map<String, String> _diacriticMap = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'ç': 'c',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ñ': 'n',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ý': 'y',
    'ÿ': 'y',
    '♀': 'f',
    '♂': 'm',
  };

  /// Parses queries like `'25'`, `'#25'`, `'#0025'`, `'0025'`, and `' 025 '`
  /// into a positive integer.
  ///
  /// Returns `null` when [rawQuery] is empty, non-numeric, or `<= 0`.
  static int? parseNumericQuery(String rawQuery) {
    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) return null;

    final digits = trimmed.startsWith('#')
        ? trimmed.substring(1).trim()
        : trimmed;
    if (!_digitsOnlyPattern.hasMatch(digits)) return null;

    final parsed = int.tryParse(digits);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  /// Lowercases, strips common diacritics and gender symbols, and normalizes
  /// separators (`-`, `_`, `.`, whitespace) into single spaces.
  static String normalizeText(String input) {
    final lower = input.toLowerCase().trim();
    if (lower.isEmpty) return '';

    final buffer = StringBuffer();
    for (var i = 0; i < lower.length; i++) {
      final ch = lower[i];
      buffer.write(_diacriticMap[ch] ?? ch);
    }

    return buffer.toString().replaceAll(_separatorPattern, ' ').trim();
  }

  /// Filters and ranks [candidates] against [query].
  ///
  /// Ranking order:
  /// 0. Exact numeric match (national `pokemonId` or `regionalNumber`)
  /// 1. Numeric prefix match
  /// 2. Exact name/slug match
  /// 3. Prefix name/slug match
  /// 4. Contains name/slug match
  ///
  /// Ties are broken by [PokemonSearchCandidate.displayNumber] ascending,
  /// then [PokemonSearchCandidate.displayName] ascending.
  static List<PokemonSearchCandidate> match({
    required List<PokemonSearchCandidate> candidates,
    required String query,
    int? limit,
  }) {
    if (limit != null && limit <= 0) return const [];

    final trimmed = query.trim();
    if (trimmed.isEmpty || candidates.isEmpty) return const [];

    final numericQuery = parseNumericQuery(trimmed);
    final numericNeedle = numericQuery?.toString();
    final normalizedQuery = normalizeText(trimmed);

    final scored = <_ScoredCandidate>[];
    for (final candidate in candidates) {
      final score = _scoreCandidate(
        candidate,
        numericQuery: numericQuery,
        numericNeedle: numericNeedle,
        normalizedQuery: normalizedQuery,
      );
      if (score != null) {
        scored.add(_ScoredCandidate(candidate: candidate, score: score));
      }
    }

    scored.sort((a, b) {
      final scoreDiff = a.score.compareTo(b.score);
      if (scoreDiff != 0) return scoreDiff;

      final numberDiff = a.candidate.displayNumber.compareTo(
        b.candidate.displayNumber,
      );
      if (numberDiff != 0) return numberDiff;

      final nameDiff = a.candidate.displayName.toLowerCase().compareTo(
        b.candidate.displayName.toLowerCase(),
      );
      if (nameDiff != 0) return nameDiff;

      return a.candidate.pokemonId.compareTo(b.candidate.pokemonId);
    });

    final results = scored.map((entry) => entry.candidate);
    if (limit != null) {
      return results.take(limit).toList(growable: false);
    }
    return results.toList(growable: false);
  }

  /// Returns up to [maxSuggestions] ranked autocomplete suggestions.
  static List<PokemonSearchCandidate> suggest({
    required List<PokemonSearchCandidate> candidates,
    required String query,
    int maxSuggestions = 8,
  }) {
    return match(
      candidates: candidates,
      query: query,
      limit: maxSuggestions,
    );
  }

  static int? _scoreCandidate(
    PokemonSearchCandidate candidate, {
    required int? numericQuery,
    required String? numericNeedle,
    required String normalizedQuery,
  }) {
    if (numericQuery != null && numericNeedle != null) {
      if (candidate.pokemonId == numericQuery ||
          candidate.regionalNumber == numericQuery) {
        return _scoreExactNumber;
      }

      if (candidate.pokemonId.toString().startsWith(numericNeedle) ||
          (candidate.regionalNumber != null &&
              candidate.regionalNumber!.toString().startsWith(numericNeedle))) {
        return _scorePrefixNumber;
      }
    }

    if (normalizedQuery.isEmpty) return null;

    final normalizedLocalized = candidate.localizedName.isNotEmpty
        ? normalizeText(candidate.localizedName)
        : '';
    final normalizedSlug = normalizeText(candidate.slug);

    if ((normalizedLocalized.isNotEmpty &&
            normalizedLocalized == normalizedQuery) ||
        (normalizedSlug.isNotEmpty && normalizedSlug == normalizedQuery)) {
      return _scoreExactName;
    }

    if ((normalizedLocalized.isNotEmpty &&
            normalizedLocalized.startsWith(normalizedQuery)) ||
        (normalizedSlug.isNotEmpty &&
            normalizedSlug.startsWith(normalizedQuery))) {
      return _scorePrefixName;
    }

    if ((normalizedLocalized.isNotEmpty &&
            normalizedLocalized.contains(normalizedQuery)) ||
        (normalizedSlug.isNotEmpty &&
            normalizedSlug.contains(normalizedQuery))) {
      return _scoreContainsName;
    }

    return null;
  }
}

class const _ScoredCandidate({
  required final PokemonSearchCandidate candidate,
  required final int score,
});
