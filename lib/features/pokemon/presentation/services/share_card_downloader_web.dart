import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Triggers a browser file download for the generated PNG share card.
Future<bool> downloadShareCardPng({
  required Uint8List bytes,
  required String fileName,
}) async {
  try {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'image/png'),
    );
    final url = web.URL.createObjectURL(blob);
    try {
      final anchor = web.document.createElement('a') as web.HTMLAnchorElement
        ..href = url
        ..download = fileName
        ..style.display = 'none';
      web.document.body?.appendChild(anchor);
      anchor
        ..click()
        ..remove();
      return true;
    } finally {
      web.URL.revokeObjectURL(url);
    }
  } on Object {
    return false;
  }
}
