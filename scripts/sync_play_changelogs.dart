import 'dart:convert';
import 'dart:io';

const _releasesPath = 'assets/changelogs/releases.json';
const _playMaxLength = 500;
const _localeMap = <String, String>{
  'pt': 'pt-BR',
  'en': 'en-US',
};

void main(List<String> args) {
  final options = _parseArgs(args);
  if (options == null) {
    exitCode = 64;
    return;
  }

  final file = File(_releasesPath);
  if (!file.existsSync()) {
    stderr.writeln('Error: $_releasesPath not found.');
    exitCode = 1;
    return;
  }

  final releases = _loadAndValidateReleases(file);
  if (releases == null) {
    exitCode = 1;
    return;
  }

  final target = options.latest
      ? releases.first
      : releases
            .where((release) => release.versionCode == options.versionCode)
            .firstOrNull;

  if (target == null) {
    stderr.writeln(
      'Error: no entry with versionCode ${options.versionCode} found in '
      '$_releasesPath.\nAdd the release entry for versionCode '
      '${options.versionCode} to $_releasesPath first.',
    );
    exitCode = 1;
    return;
  }

  var hasError = false;
  for (final entry in _localeMap.entries) {
    final jsonLocale = entry.key;
    final playLocale = entry.value;
    final notes = target.notes[jsonLocale] ?? const <String>[];
    final body = _formatPlayNotes(notes);
    final charCount = body.trim().length;

    if (charCount > _playMaxLength) {
      stderr.writeln(
        'Error: $playLocale notes for versionCode ${target.versionCode} '
        '(${target.version}) exceed $_playMaxLength characters '
        '($charCount chars).',
      );
      hasError = true;
      continue;
    }

    final outputPath =
        'store/google_play/$playLocale/changelogs/${target.versionCode}.txt';
    final outputFile = File(outputPath);

    if (options.checkOnly) {
      if (!outputFile.existsSync()) {
        stderr.writeln('Error: missing $outputPath (run without --check).');
        hasError = true;
        continue;
      }
      final existing = _normalizeLineEndings(outputFile.readAsStringSync());
      final expected = _normalizeLineEndings(body);
      if (existing != expected) {
        stderr.writeln(
          'Error: $outputPath is out of sync with $_releasesPath '
          '(run dart run scripts/sync_play_changelogs.dart '
          '--version-code ${target.versionCode}).',
        );
        hasError = true;
        continue;
      }
      stdout.writeln(
        'OK: $playLocale changelog for ${target.version} '
        '(+${target.versionCode}) is in sync ($charCount/$_playMaxLength chars).',
      );
    } else {
      outputFile.parent.createSync(recursive: true);
      outputFile.writeAsStringSync(body);
      stdout.writeln(
        'Synced: $outputPath ($charCount/$_playMaxLength chars).',
      );
    }
  }

  if (hasError) {
    exitCode = 1;
  }
}

String _formatPlayNotes(List<String> notes) {
  final lines = notes.map((note) => '• $note').join('\n');
  return '$lines\n';
}

String _normalizeLineEndings(String text) {
  return text.replaceAll('\r\n', '\n').trim();
}

_CliOptions? _parseArgs(List<String> args) {
  int? versionCode;
  var latest = false;
  var checkOnly = false;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--latest') {
      latest = true;
    } else if (arg == '--check') {
      checkOnly = true;
    } else if (arg == '--version-code') {
      if (i + 1 >= args.length) {
        stderr.writeln('Error: --version-code requires an integer value.');
        return null;
      }
      final parsed = int.tryParse(args[++i]);
      if (parsed == null || parsed < 1) {
        stderr.writeln('Error: --version-code must be a positive integer.');
        return null;
      }
      versionCode = parsed;
    } else {
      stderr.writeln('Error: unknown argument "$arg".');
      _printUsage();
      return null;
    }
  }

  if (latest == (versionCode != null)) {
    stderr.writeln(
      'Error: pass exactly one of --latest or --version-code <N>.',
    );
    _printUsage();
    return null;
  }

  return _CliOptions(
    versionCode: versionCode,
    latest: latest,
    checkOnly: checkOnly,
  );
}

void _printUsage() {
  stderr.writeln(
    'Usage: dart run scripts/sync_play_changelogs.dart '
    '(--latest | --version-code <N>) [--check]',
  );
}

List<_ReleaseEntry>? _loadAndValidateReleases(File file) {
  final Object? decoded;
  try {
    decoded = jsonDecode(file.readAsStringSync());
  } on FormatException catch (e) {
    stderr.writeln('Error: invalid JSON in $_releasesPath: ${e.message}');
    return null;
  }

  if (decoded is! Map<String, Object?> || decoded['releases'] is! List) {
    stderr.writeln('Error: $_releasesPath must contain a "releases" array.');
    return null;
  }

  final rawList = decoded['releases']! as List<Object?>;
  if (rawList.isEmpty) {
    stderr.writeln('Error: $_releasesPath "releases" array must not be empty.');
    return null;
  }

  final seenCodes = <int>{};
  int? previousCode;
  final releases = <_ReleaseEntry>[];

  for (var i = 0; i < rawList.length; i++) {
    final item = rawList[i];
    if (item is! Map<String, Object?>) {
      stderr.writeln('Error: releases[$i] must be an object.');
      return null;
    }

    final version = item['version'];
    final versionCode = item['versionCode'];
    final date = item['date'];
    final rawNotes = item['notes'];

    if (version is! String || version.trim().isEmpty) {
      stderr.writeln('Error: releases[$i].version must be a non-empty string.');
      return null;
    }
    if (versionCode is! int || versionCode < 1) {
      stderr.writeln(
        'Error: releases[$i].versionCode must be a positive integer.',
      );
      return null;
    }
    if (!seenCodes.add(versionCode)) {
      stderr.writeln('Error: duplicate versionCode $versionCode.');
      return null;
    }
    if (previousCode != null && versionCode >= previousCode) {
      stderr.writeln(
        'Error: releases must be sorted by versionCode descending '
        '(found $versionCode after $previousCode).',
      );
      return null;
    }
    previousCode = versionCode;

    if (date is! String || date.trim().isEmpty) {
      stderr.writeln('Error: releases[$i].date must be a non-empty string.');
      return null;
    }
    if (rawNotes is! Map<String, Object?>) {
      stderr.writeln('Error: releases[$i].notes must be an object.');
      return null;
    }

    final parsedNotes = <String, List<String>>{};
    for (final locale in _localeMap.keys) {
      final list = rawNotes[locale];
      if (list is! List<Object?> || list.isEmpty) {
        stderr.writeln(
          'Error: releases[$i].notes.$locale must be a non-empty array.',
        );
        return null;
      }
      final trimmed = <String>[];
      for (var j = 0; j < list.length; j++) {
        final note = list[j];
        if (note is! String || note.trim().isEmpty) {
          stderr.writeln(
            'Error: releases[$i].notes.$locale[$j] must be a non-empty string.',
          );
          return null;
        }
        trimmed.add(note.trim());
      }
      parsedNotes[locale] = trimmed;
    }

    releases.add(
      _ReleaseEntry(
        version: version.trim(),
        versionCode: versionCode,
        notes: parsedNotes,
      ),
    );
  }

  return releases;
}

class const _CliOptions({
  required final int? versionCode,
  required final bool latest,
  required final bool checkOnly,
});

class const _ReleaseEntry({
  required final String version,
  required final int versionCode,
  required final Map<String, List<String>> notes,
});
