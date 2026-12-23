class const ChangelogRelease({
  required final String version,
  required final int versionCode,
  required final String date,
  required final List<String> notes,
}) {
  String get formattedBody => notes.map((note) => '• $note').join('\n');
}
