import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/features/whats_new/domain/changelog_release.dart';

/// Bundled release history JSON (single source of truth for app + Play notes).
const whatsNewChangelogAssetPath = 'assets/changelogs/releases.json';

class WhatsNewChangelogLoader {
  new({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Loads all bundled releases ordered newest-first (descending `versionCode`).
  ///
  /// Prefers [locale] notes and falls back to the other supported locale when
  /// missing or empty. Returns an empty list when the asset is missing, blank,
  /// or malformed.
  Future<List<ChangelogRelease>> loadReleases({
    required AppLocale locale,
  }) async {
    final String raw;
    try {
      raw = (await _bundle.loadString(whatsNewChangelogAssetPath)).trim();
      // AssetBundle.loadString reports a missing file as FlutterError.
      // ignore: avoid_catching_errors
    } on FlutterError {
      return const [];
    }
    if (raw.isEmpty) return const [];

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return const [];
    }

    if (decoded is! Map<String, Object?>) return const [];
    final rawReleases = decoded['releases'];
    if (rawReleases is! List<Object?>) return const [];

    final preferredCode = locale.languageCode;
    final fallbackCode = switch (locale) {
      AppLocale.pt => AppLocale.en.languageCode,
      AppLocale.en => AppLocale.pt.languageCode,
    };

    final releases = <ChangelogRelease>[];
    for (final item in rawReleases) {
      if (item is! Map<String, Object?>) continue;
      final version = item['version'];
      final versionCode = item['versionCode'];
      final date = item['date'];
      final notesMap = item['notes'];

      if (version is! String || version.trim().isEmpty) continue;
      if (versionCode is! int) continue;
      if (date is! String || date.trim().isEmpty) continue;
      if (notesMap is! Map<String, Object?>) continue;

      final preferredNotes = _extractNotes(notesMap[preferredCode]);
      final notes = preferredNotes.isNotEmpty
          ? preferredNotes
          : _extractNotes(notesMap[fallbackCode]);
      if (notes.isEmpty) continue;

      releases.add(
        ChangelogRelease(
          version: version.trim(),
          versionCode: versionCode,
          date: date.trim(),
          notes: notes,
        ),
      );
    }

    releases.sort((a, b) => b.versionCode.compareTo(a.versionCode));
    return List.unmodifiable(releases);
  }

  List<String> _extractNotes(Object? raw) {
    if (raw is! List<Object?>) return const [];
    return [
      for (final entry in raw)
        if (entry is String && entry.trim().isNotEmpty) entry.trim(),
    ];
  }
}
