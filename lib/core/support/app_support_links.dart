import 'package:url_launcher/url_launcher.dart';

/// External voluntary-support destinations for PokeData.
///
/// Provider (POK-41): **Buy Me a Coffee only** — optional tips; no ads; nothing locked in the app.
/// Other contribution methods are deferred; do not add them here until product asks.
abstract final class AppSupportLinks {
  /// Confirmed public Buy Me a Coffee page for optional donations.
  static final Uri donationUri = Uri.parse('https://buymeacoffee.com/kaique.dev');

  /// Opens [donationUri] in an external browser / custom tab.
  ///
  /// Returns `true` when a handler accepted the URL. Pass [launch] in tests.
  static Future<bool> openDonationPage({
    Future<bool> Function(Uri uri, {LaunchMode mode})? launch,
  }) async {
    final launcher = launch ?? launchUrl;
    return launcher(donationUri, mode: LaunchMode.externalApplication);
  }
}
