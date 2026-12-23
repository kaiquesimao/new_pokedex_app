import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/core/support/web_install_banner_policy.dart';
import 'package:web/web.dart' as web;

extension type _NavigatorWithInstallApis(JSObject _) implements JSObject {
  external bool? get standalone;
  external JSPromise<JSArray<_RelatedApp>> getInstalledRelatedApps();
}

extension type _RelatedApp(JSObject _) implements JSObject {
  external String? get id;
  external String? get platform;
}

/// Detects the current browser platform, standalone PWA status, and installed
/// Google Play app status using Wasm-safe `package:web` + `dart:js_interop`.
Future<WebInstallEnvironment> detectWebInstallEnvironment() async {
  final navigator = web.window.navigator;
  final platform = parseWebInstallPlatform(
    userAgent: navigator.userAgent,
    maxTouchPoints: navigator.maxTouchPoints,
  );
  if (platform == WebInstallBannerPlatform.none) {
    return WebInstallEnvironment.unsupported;
  }

  final isStandalone = _isStandalone(navigator);
  final isNativeAppInstalled =
      platform == WebInstallBannerPlatform.android &&
      !isStandalone &&
      await _isNativeAppInstalled(navigator);

  return WebInstallEnvironment(
    platform: platform,
    isStandalone: isStandalone,
    isNativeAppInstalled: isNativeAppInstalled,
  );
}

bool _isStandalone(web.Navigator navigator) {
  try {
    if (web.window.matchMedia('(display-mode: standalone)').matches) {
      return true;
    }
  } on Object {
    // Ignore environments where matchMedia is unavailable.
  }

  try {
    final jsNav = _NavigatorWithInstallApis(navigator);
    if (jsNav.hasProperty('standalone'.toJS).toDart &&
        jsNav.standalone == true) {
      return true;
    }
  } on Object {
    // Ignore browsers that do not expose navigator.standalone.
  }

  return false;
}

Future<bool> _isNativeAppInstalled(web.Navigator navigator) async {
  try {
    final jsNav = _NavigatorWithInstallApis(navigator);
    if (!jsNav.hasProperty('getInstalledRelatedApps'.toJS).toDart) {
      return false;
    }
    final method = jsNav.getProperty('getInstalledRelatedApps'.toJS);
    if (!method.typeofEquals('function')) {
      return false;
    }
    final apps = await jsNav.getInstalledRelatedApps().toDart;
    for (final app in apps.toDart) {
      if (app.id == AppSupportLinks.androidPackageId ||
          app.platform == 'play') {
        return true;
      }
    }
  } on Object {
    // Unsupported browser, non-secure context, or permission denied.
  }
  return false;
}
