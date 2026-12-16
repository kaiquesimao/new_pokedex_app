import 'package:dio/dio.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

const _filtered = '[Filtered]';

const _sensitiveHeaderNames = {
  'authorization',
  'cookie',
  'set-cookie',
  'x-api-key',
  'proxy-authorization',
};

/// Returns `true` when [event] is an auto-captured, handled Dio transport failure
/// (offline, DNS, socket, TLS, or timeout) with no HTTP response status code.
bool isExpectedHandledNetworkEvent(SentryEvent event) {
  final exceptions = event.exceptions;
  if (exceptions == null || exceptions.isEmpty) {
    return false;
  }

  final hasHandledDioAdapterMechanism = exceptions.any(
    (e) =>
        e.mechanism?.type == 'SentryDioClientAdapter' &&
        e.mechanism?.handled == true,
  );
  if (!hasHandledDioAdapterMechanism) {
    return false;
  }

  if (event.contexts.response?.statusCode != null) {
    return false;
  }

  for (final exception in exceptions) {
    final throwable = exception.throwable;
    if (throwable is DioException && throwable.response?.statusCode != null) {
      return false;
    }
  }

  return true;
}

/// Drops expected handled client-side network failures and scrubs sensitive
/// HTTP headers from events before they leave the device.
///
/// Keeps `sendDefaultPii` false while still allowing Dio/failed-request
/// metadata that is useful for debugging.
SentryEvent? scrubSentryEvent(SentryEvent event, Hint hint) {
  if (isExpectedHandledNetworkEvent(event)) {
    return null;
  }

  final request = event.request;
  if (request == null || request.headers.isEmpty) {
    return event;
  }

  final scrubbed = <String, String>{};
  var changed = false;
  for (final entry in request.headers.entries) {
    if (_sensitiveHeaderNames.contains(entry.key.toLowerCase())) {
      scrubbed[entry.key] = _filtered;
      changed = true;
    } else {
      scrubbed[entry.key] = entry.value;
    }
  }

  if (changed) {
    request.headers = scrubbed;
  }
  return event;
}
