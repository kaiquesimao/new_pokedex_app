import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/crash_reporting/sentry_event_scrubber.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  group('scrubSentryEvent', () {
    test('redacts sensitive request headers', () {
      final event = SentryEvent(
        request: SentryRequest(
          url: 'https://example.test/api',
          headers: const {
            'Authorization': 'Bearer secret-token',
            'Cookie': 'session=abc',
            'Accept': 'application/json',
          },
        ),
      );

      final scrubbed = scrubSentryEvent(event, Hint());

      expect(scrubbed, isNotNull);
      expect(scrubbed!.request!.headers['Authorization'], '[Filtered]');
      expect(scrubbed.request!.headers['Cookie'], '[Filtered]');
      expect(scrubbed.request!.headers['Accept'], 'application/json');
    });

    test('returns event unchanged when there are no headers', () {
      final event = SentryEvent(
        request: SentryRequest(url: 'https://example.test/api'),
      );

      expect(identical(scrubSentryEvent(event, Hint()), event), isTrue);
    });

    test('drops handled SentryDioClientAdapter transport errors without status code', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/pokemon/25'),
        type: DioExceptionType.connectionTimeout,
      );
      final event = SentryEvent(
        exceptions: [
          SentryException(
            type: 'DioException',
            value: 'HTTP Client Error: connection timeout',
            mechanism: Mechanism(type: 'SentryDioClientAdapter', handled: true),
            throwable: dioError,
          ),
        ],
      );

      expect(scrubSentryEvent(event, Hint()), isNull);
    });

    test('drops chained SocketException + handled SentryDioClientAdapter without status code', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/egg-group/plant'),
        type: DioExceptionType.connectionError,
        error: const SocketException('Failed host lookup'),
      );
      final event = SentryEvent(
        exceptions: [
          SentryException(
            type: 'SocketException',
            value: 'Failed host lookup',
            mechanism: Mechanism(type: 'generic'),
            throwable: dioError.error,
          ),
          SentryException(
            type: 'DioException',
            value: 'HTTP Client Error: connection error',
            mechanism: Mechanism(type: 'SentryDioClientAdapter', handled: true),
            throwable: dioError,
          ),
        ],
      );

      expect(scrubSentryEvent(event, Hint()), isNull);
    });

    test('keeps handled SentryDioClientAdapter events with HTTP status code and scrubs headers', () {
      final requestOptions = RequestOptions(path: '/v1/game/sessions');
      final dioError = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<void>(requestOptions: requestOptions, statusCode: 503),
      );
      final event = SentryEvent(
        request: SentryRequest(
          url: 'https://worker.example.test/v1/game/sessions',
          headers: const {'Authorization': 'Bearer secret'},
        ),
        exceptions: [
          SentryException(
            type: 'DioException',
            value: 'HTTP Client Error with status code: 503',
            mechanism: Mechanism(type: 'SentryDioClientAdapter', handled: true),
            throwable: dioError,
          ),
        ],
        contexts: Contexts(response: SentryResponse(statusCode: 503)),
      );

      final scrubbed = scrubSentryEvent(event, Hint());

      expect(scrubbed, isNotNull);
      expect(scrubbed!.request!.headers['Authorization'], '[Filtered]');
    });

    test('keeps unhandled PlatformDispatcher.onError events even for network errors', () {
      final event = SentryEvent(
        exceptions: [
          SentryException(
            type: 'SocketException',
            value: 'Connection reset by peer',
            mechanism: Mechanism(type: 'PlatformDispatcher.onError', handled: false),
          ),
        ],
      );

      expect(scrubSentryEvent(event, Hint()), isNotNull);
    });
  });
}
