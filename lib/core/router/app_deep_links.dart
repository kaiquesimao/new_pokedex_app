/// Canonical external deep link and App Link contract for PokeData.
abstract final class AppDeepLinks {
  static const String webOrigin = 'https://pokedata.kaique.site';
  static const String webHost = 'pokedata.kaique.site';
  static const String customScheme = 'pokedata';

  static final RegExp _positiveIntPattern = RegExp(r'^\d+$');
  static final RegExp _regionSlugPattern = RegExp(r'^[a-zA-Z0-9-]+$');

  static const Set<String> _exactRoutes = {
    '/pokedex',
    '/regions',
    '/moves',
    '/items',
    '/abilities',
    '/game',
    '/leaderboard',
    '/favorites',
    '/profile',
    '/profile/about',
    '/profile/help',
    '/profile/help/report-bug',
    '/profile/terms',
    '/profile/privacy',
    '/profile/account',
    '/profile/edit-name',
    '/profile/change-email',
    '/profile/change-password',
    '/legal/terms',
    '/legal/privacy',
    '/legal/account-deletion',
  };

  static const Map<String, String> _routeAliases = {
    '/support': '/profile/about',
    '/donate': '/profile/about',
  };

  static Uri pokemonUri(int id) => Uri.parse('$webOrigin/pokemon/$id');

  static String pokemonUrl(int id) => '$webOrigin/pokemon/$id';

  /// Parses a Pokémon ID from a route parameter, returning `null` if invalid
  /// or non-positive.
  static int? parsePokemonId(String? rawId) {
    if (rawId == null || !_positiveIntPattern.hasMatch(rawId)) return null;
    final id = int.tryParse(rawId);
    if (id == null || id <= 0) return null;
    return id;
  }

  /// Normalizes an external `https://pokedata.kaique.site/...` or
  /// `pokedata://...` URI into an internal app route path.
  ///
  /// Returns `null` when the scheme, host, path, or route parameter is invalid.
  static String? normalizeExternalUri(Uri uri) {
    final scheme = uri.scheme.toLowerCase();

    if (scheme == 'https') {
      if (uri.host.toLowerCase() != webHost) return null;
      if (uri.hasPort && uri.port != 443) return null;

      final isRootPath = uri.path.isEmpty || uri.path == '/';
      if (isRootPath && uri.fragment.startsWith('/')) {
        final hashPath = Uri.parse(uri.fragment).path;
        return normalizePath(hashPath);
      }

      return normalizePath(uri.path.isEmpty ? '/' : uri.path);
    }

    if (scheme == customScheme) {
      final rawPath = uri.host.isNotEmpty
          ? '/${uri.host.toLowerCase()}${uri.path}'
          : uri.path;
      if (rawPath.isEmpty || rawPath == '/') return '/pokedex';
      return normalizePath(rawPath);
    }

    return null;
  }

  /// Normalizes and validates an internal route path for deep linking.
  ///
  /// Returns `null` for unknown or invalid paths (including invalid Pokémon IDs).
  static String? normalizePath(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) return null;

    var path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    if (path.contains('..') || path.contains('//')) return null;

    // Strip trailing slashes except for the root path.
    while (path.length > 1 && path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }

    if (path == '/') return '/pokedex';

    final alias = _routeAliases[path];
    if (alias != null) return alias;

    if (_exactRoutes.contains(path)) return path;

    final segments = path.substring(1).split('/');
    if (segments.length == 2 && segments[0] == 'pokemon') {
      final id = parsePokemonId(segments[1]);
      return id == null ? null : '/pokemon/$id';
    }

    if (segments.length == 2 && segments[0] == 'regions') {
      final regionName = segments[1];
      if (_regionSlugPattern.hasMatch(regionName)) {
        return '/regions/${regionName.toLowerCase()}';
      }
      return null;
    }

    if (segments.length == 2 && segments[0] == 'abilities') {
      final slug = segments[1];
      if (_regionSlugPattern.hasMatch(slug)) {
        return '/abilities/${slug.toLowerCase()}';
      }
      return null;
    }

    if (segments.length == 2 && segments[0] == 'moves') {
      final slug = segments[1];
      if (_regionSlugPattern.hasMatch(slug)) {
        return '/moves/${slug.toLowerCase()}';
      }
      return null;
    }

    if (segments.length == 2 && segments[0] == 'items') {
      final slug = segments[1];
      if (_regionSlugPattern.hasMatch(slug)) {
        return '/items/${slug.toLowerCase()}';
      }
      return null;
    }

    return null;
  }
}
