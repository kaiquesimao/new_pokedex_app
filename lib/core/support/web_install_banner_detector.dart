import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/support/web_install_banner_detector_stub.dart'
    if (dart.library.js_interop) 'package:pokedex_app/core/support/web_install_banner_detector_web.dart'
    as impl;
import 'package:pokedex_app/core/support/web_install_banner_policy.dart';

export 'web_install_banner_detector_stub.dart'
    if (dart.library.js_interop) 'web_install_banner_detector_web.dart';
export 'web_install_banner_policy.dart'
    show
        WebInstallBannerPlatform,
        WebInstallEnvironment,
        parseWebInstallPlatform;

/// Resolves the current web install banner environment asynchronously.
final webInstallEnvironmentProvider = FutureProvider<WebInstallEnvironment>(
  (ref) => impl.detectWebInstallEnvironment(),
);
