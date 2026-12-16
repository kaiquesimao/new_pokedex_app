import 'dart:async' show unawaited;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/core/support/support_prompt_dialog.dart';
import 'package:pokedex_app/core/support/support_prompt_policy.dart';
import 'package:pokedex_app/features/reviews/domain/app_review_service.dart';
import 'package:pokedex_app/features/reviews/presentation/providers/app_review_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Coordinates surprise Ko-fi support modals (daily cooldown + session counts).
class SupportPromptController({
  required final SharedPreferences prefs,
  final AppAnalytics? analytics,
  final AppReviewService? reviewService,
  final bool? showPlayStoreOption,
  final DateTime Function()? clock,
  final DateTime? startedAt,
}) {
  final DateTime Function() _clock = clock ?? DateTime.now;
  late final DateTime _startedAt = startedAt ?? _clock();

  var _sessionDetailOpens = 0;
  var _dialogVisible = false;

  @visibleForTesting
  int get sessionDetailOpens => _sessionDetailOpens;

  /// Increments the session detail-open counter without showing UI.
  @visibleForTesting
  bool recordDetailOpen() {
    _sessionDetailOpens++;
    return SupportPromptPolicy.shouldPromptAfterDetailOpen(_sessionDetailOpens);
  }

  bool get canShowSurpriseToday {
    return SupportPromptPolicy.canShowToday(
      lastShownDayKey: prefs.getString(SupportPromptPolicy.lastShownDateKey),
      now: _clock(),
    );
  }

  bool get pastStartupGrace {
    return SupportPromptPolicy.pastStartupGrace(
      startedAt: _startedAt,
      now: _clock(),
    );
  }

  bool get _canOfferSurprise =>
      !_dialogVisible && canShowSurpriseToday && pastStartupGrace;

  /// User-initiated (Profile/About soft CTAs): always show, no cooldown.
  Future<void> showFromUserAction(BuildContext context) {
    return _present(context, markCooldown: false, trigger: 'favorites_cta');
  }

  /// After adding a favorite; fires only on the 2nd favorite.
  Future<void> maybeAfterSecondFavorite(
    BuildContext context, {
    required int favoriteCountAfterAdd,
  }) async {
    if (!SupportPromptPolicy.shouldPromptAfterFavoriteCount(
      favoriteCountAfterAdd,
    )) {
      return;
    }
    await maybeShowSurprise(context, trigger: 'second_favorite');
  }

  /// Counts a Pokémon detail open; prompts on the 5th open this session.
  Future<void> onPokemonDetailOpened(BuildContext context) async {
    if (!recordDetailOpen()) return;
    await maybeShowSurprise(context, trigger: 'detail_opens');
  }

  /// Empty Favorites landing: auto-popup once if the daily cap allows.
  Future<void> maybeOnEmptyFavorites(BuildContext context) async {
    await maybeShowSurprise(context, trigger: 'empty_favorites');
  }

  /// Who's That Pokémon: after a finished match with a streak of at least
  /// [SupportPromptPolicy.gameCorrectStreakTrigger] correct answers.
  ///
  /// Optional [canPresent] is evaluated after the settle delay so the dialog
  /// never opens if the player already restarted or left the screen.
  Future<void> maybeAfterGameFinished(
    BuildContext context, {
    required int finalScore,
    bool Function()? canPresent,
  }) async {
    if (!SupportPromptPolicy.shouldPromptAfterGameFinished(
      finalScore: finalScore,
    )) {
      return;
    }
    if (!_canOfferSurprise) return;
    // Let the result screen transition settle before dimming the barrier.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!context.mounted) return;
    if (canPresent != null && !canPresent()) return;
    await maybeShowSurprise(context, trigger: 'game_streak');
  }

  Future<void> maybeShowSurprise(
    BuildContext context, {
    String trigger = 'surprise',
  }) async {
    if (!_canOfferSurprise) return;
    await _present(context, markCooldown: true, trigger: trigger);
  }

  Future<void> _present(
    BuildContext context, {
    required bool markCooldown,
    required String trigger,
  }) async {
    if (!context.mounted || _dialogVisible) return;
    _dialogVisible = true;
    try {
      if (markCooldown) {
        await prefs.setString(
          SupportPromptPolicy.lastShownDateKey,
          SupportPromptPolicy.localDayKey(_clock()),
        );
      }
      if (!context.mounted) return;
      await showSupportPromptDialog(
        context,
        analytics: analytics,
        trigger: trigger,
        onRateApp: reviewService?.rateFromSettings,
        showPlayStoreOption: showPlayStoreOption,
      );
    } finally {
      _dialogVisible = false;
    }
  }
}

final supportPromptControllerProvider = Provider<SupportPromptController>((
  ref,
) {
  return SupportPromptController(
    prefs: ref.watch(sharedPreferencesProvider),
    analytics: ref.watch(appAnalyticsProvider),
    reviewService: ref.watch(appReviewServiceProvider),
    showPlayStoreOption: ref.watch(canOfferPlayStoreProvider),
  );
});

/// Fire-and-forget helper for call sites that already hold a [BuildContext].
void scheduleSupportPrompt(
  Future<void> Function() action,
) {
  unawaited(action());
}
