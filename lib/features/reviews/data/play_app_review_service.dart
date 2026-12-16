import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:in_app_review/in_app_review.dart';
import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/features/reviews/domain/app_review_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// Play Store listing and in-app review via `package:in_app_review`.
class PlayAppReviewService implements AppReviewService {
  new({
    InAppReview? inAppReview,
    this._isWeb = kIsWeb,
    TargetPlatform? targetPlatform,
    Future<bool> Function(Uri uri, {LaunchMode mode})? launch,
    Future<bool> Function(Uri uri)? canLaunch,
  }) : _inAppReview = inAppReview ?? InAppReview.instance,
       _targetPlatform = targetPlatform ?? defaultTargetPlatform,
       _launch = launch ?? launchUrl,
       _canLaunch = canLaunch ?? canLaunchUrl;

  static const String androidPackageId = AppSupportLinks.androidPackageId;

  final InAppReview _inAppReview;
  final bool _isWeb;
  final TargetPlatform _targetPlatform;
  final Future<bool> Function(Uri uri, {LaunchMode mode}) _launch;
  final Future<bool> Function(Uri uri) _canLaunch;

  @override
  Future<bool> requestInAppReviewIfAvailable() async {
    if (_isWeb) return false;
    if (!await _inAppReview.isAvailable()) return false;
    await _inAppReview.requestReview();
    return true;
  }

  @override
  Future<void> rateFromSettings() async {
    if (_isWeb) {
      if (!canOfferPlayStore(isWeb: true, platform: _targetPlatform)) return;
      final opened = await _launch(
        AppSupportLinks.playStoreUri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        throw StateError('Could not launch Google Play listing');
      }
      return;
    }

    // Explicit user action: open the public listing. In-app review often
    // completes without showing UI once the app is on the Play Store.
    final marketUri = Uri.parse(
      'market://details?id=$androidPackageId',
    );
    if (await _canLaunch(marketUri)) {
      final opened = await _launch(
        marketUri,
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    }

    await _inAppReview.openStoreListing();
  }
}
