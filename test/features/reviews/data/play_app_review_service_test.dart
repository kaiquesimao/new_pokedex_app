import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/features/reviews/data/play_app_review_service.dart';
import 'package:url_launcher/url_launcher.dart';

class _FakeInAppReview implements InAppReview {
  bool available = true;
  int requestReviewCalls = 0;
  int openStoreListingCalls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> openStoreListing({
    String? appStoreId,
    String? microsoftStoreId,
  }) async {
    openStoreListingCalls++;
  }

  @override
  Future<void> requestReview() async {
    requestReviewCalls++;
  }
}

void main() {
  group('PlayAppReviewService on Web', () {
    test(
      'opens Play Store HTTPS listing externally when running on Android Web',
      () async {
        final inAppReview = _FakeInAppReview();
        Uri? launchedUri;
        LaunchMode? launchedMode;

        final service = PlayAppReviewService(
          inAppReview: inAppReview,
          isWeb: true,
          targetPlatform: TargetPlatform.android,
          launch: (uri, {mode = LaunchMode.platformDefault}) async {
            launchedUri = uri;
            launchedMode = mode;
            return true;
          },
        );

        await service.rateFromSettings();

        expect(launchedUri, AppSupportLinks.playStoreUri);
        expect(launchedMode, LaunchMode.externalApplication);
        expect(inAppReview.openStoreListingCalls, 0);
      },
    );

    test('requestInAppReviewIfAvailable returns false on Web', () async {
      final inAppReview = _FakeInAppReview();
      final service = PlayAppReviewService(
        inAppReview: inAppReview,
        isWeb: true,
        targetPlatform: TargetPlatform.android,
      );

      final shown = await service.requestInAppReviewIfAvailable();

      expect(shown, isFalse);
      expect(inAppReview.requestReviewCalls, 0);
    });

    test('does not launch Play Store on non-Android Web platforms', () async {
      for (final platform in const [
        TargetPlatform.windows,
        TargetPlatform.iOS,
      ]) {
        final inAppReview = _FakeInAppReview();
        var launchCalled = false;
        final service = PlayAppReviewService(
          inAppReview: inAppReview,
          isWeb: true,
          targetPlatform: platform,
          launch: (uri, {mode = LaunchMode.platformDefault}) async {
            launchCalled = true;
            return true;
          },
        );

        await service.rateFromSettings();

        expect(launchCalled, isFalse, reason: '$platform should not launch');
        expect(inAppReview.openStoreListingCalls, 0);
      }
    });
  });
}
