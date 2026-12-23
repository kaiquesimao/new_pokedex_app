import 'package:flutter_web_plugins/url_strategy.dart';

/// Configures clean path-based URLs (without `#`) on Flutter Web.
void configureAppUrlStrategy() {
  usePathUrlStrategy();
}
