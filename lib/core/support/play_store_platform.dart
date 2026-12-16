import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Returns whether Google Play Store CTAs and links may be shown on this device.
///
/// Native builds can always reach the store listing, while Web builds only
/// offer Google Play when running in an Android browser.
bool canOfferPlayStore({bool isWeb = kIsWeb, TargetPlatform? platform}) {
  final target = platform ?? defaultTargetPlatform;
  if (!isWeb) return true;
  return target == TargetPlatform.android;
}

/// Returns whether the app is running on Web inside an Android browser.
bool isAndroidWebBrowser({bool isWeb = kIsWeb, TargetPlatform? platform}) {
  final target = platform ?? defaultTargetPlatform;
  return isWeb && target == TargetPlatform.android;
}

final canOfferPlayStoreProvider = Provider<bool>((ref) => canOfferPlayStore());

final isAndroidWebBrowserProvider = Provider<bool>(
  (ref) => isAndroidWebBrowser(),
);
