import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';

void main() {
  group('canOfferPlayStore', () {
    test('returns true for native builds regardless of platform', () {
      expect(
        canOfferPlayStore(isWeb: false, platform: TargetPlatform.android),
        isTrue,
      );
      expect(
        canOfferPlayStore(isWeb: false, platform: TargetPlatform.iOS),
        isTrue,
      );
    });

    test('returns true on Web when running on Android', () {
      expect(
        canOfferPlayStore(isWeb: true, platform: TargetPlatform.android),
        isTrue,
      );
    });

    test('returns false on Web for non-Android platforms', () {
      for (final platform in const [
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.macOS,
        TargetPlatform.iOS,
      ]) {
        expect(
          canOfferPlayStore(isWeb: true, platform: platform),
          isFalse,
          reason: '$platform on web should not offer Play Store',
        );
      }
    });
  });

  group('isAndroidWebBrowser', () {
    test('returns true only when on Web with Android platform', () {
      expect(
        isAndroidWebBrowser(isWeb: true, platform: TargetPlatform.android),
        isTrue,
      );
      expect(
        isAndroidWebBrowser(isWeb: false, platform: TargetPlatform.android),
        isFalse,
      );
      expect(
        isAndroidWebBrowser(isWeb: true, platform: TargetPlatform.windows),
        isFalse,
      );
      expect(
        isAndroidWebBrowser(isWeb: true, platform: TargetPlatform.iOS),
        isFalse,
      );
    });
  });
}
