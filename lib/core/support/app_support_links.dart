import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:url_launcher/url_launcher.dart';

/// External voluntary-support destinations for PokeData.
///
/// Provider (POK-41): **Ko-fi only** — optional tips; no ads; nothing locked in the app.
/// Other contribution methods are deferred; do not add them here until product asks.
abstract final class AppSupportLinks {
  /// Public Android application ID on Google Play.
  static const androidPackageId = 'com.kaiquesimao.pokedex';

  /// Confirmed public Ko-fi page for optional donations.
  static final Uri donationUri = Uri.parse('https://ko-fi.com/kaiquesimao');

  /// Public Google Play Store listing for PokeData.
  static final Uri playStoreUri = Uri.parse(
    'https://play.google.com/store/apps/details?id=$androidPackageId',
  );

  /// Opens [donationUri] in an external browser / custom tab.
  ///
  /// Returns `true` when a handler accepted the URL. Pass [launch] in tests.
  static Future<bool> openDonationPage({
    Future<bool> Function(Uri uri, {LaunchMode mode})? launch,
  }) async {
    final launcher = launch ?? launchUrl;
    return launcher(donationUri, mode: LaunchMode.externalApplication);
  }

  /// Opens [playStoreUri] in an external browser / store app when eligible.
  ///
  /// Returns `false` without launching when [allowed] (defaulting to
  /// [canOfferPlayStore]) is `false`.
  static Future<bool> openPlayStorePage({
    Future<bool> Function(Uri uri, {LaunchMode mode})? launch,
    bool? allowed,
  }) async {
    if (!(allowed ?? canOfferPlayStore())) return false;
    final launcher = launch ?? launchUrl;
    return launcher(playStoreUri, mode: LaunchMode.externalApplication);
  }
}
