import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/daily_challenge.dart';

enum DailyChallengePhase { idle, loading, loaded, submitting, error }

@immutable
class const DailyChallengeState({
  final DailyChallengePhase phase = DailyChallengePhase.idle,
  final DailyChallengeStatusModel? status,
  final Object? error,
  final int? selectedOptionId,
}) {
  bool get alreadyPlayed => status?.alreadyPlayed ?? false;

  DailyStreakModel get streak => status?.streak ?? const DailyStreakModel();

  DailyChallengeState copyWith({
    DailyChallengePhase? phase,
    DailyChallengeStatusModel? status,
    Object? error,
    bool clearError = false,
    int? selectedOptionId,
    bool clearSelection = false,
  }) {
    return DailyChallengeState(
      phase: phase ?? this.phase,
      status: status ?? this.status,
      error: clearError ? null : (error ?? this.error),
      selectedOptionId: clearSelection
          ? null
          : (selectedOptionId ?? this.selectedOptionId),
    );
  }
}

/// Optional clock override so tests can pin the local calendar day deterministically.
final dailyChallengeClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

class DailyChallengeController extends Notifier<DailyChallengeState> {
  int _generation = 0;

  @override
  DailyChallengeState build() {
    // Re-load automatically when the authenticated user changes.
    ref.watch(authProvider.select((auth) => auth.uid));
    unawaited(Future.microtask(load));
    return const DailyChallengeState(phase: DailyChallengePhase.loading);
  }

  Future<void> load({bool force = false}) async {
    if (!ref.mounted) return;
    final dateKey = formatLocalDateKey(ref.read(dailyChallengeClockProvider)());
    if (!force &&
        state.phase == DailyChallengePhase.loaded &&
        state.status?.dateKey == dateKey) {
      return;
    }

    final generation = ++_generation;
    state = state.copyWith(phase: DailyChallengePhase.loading, clearError: true);
    try {
      final status = await ref
          .read(guessThePokemonRepositoryProvider)
          .getDailyChallenge(dateKey);
      if (!ref.mounted || generation != _generation) return;
      state = DailyChallengeState(
        phase: DailyChallengePhase.loaded,
        status: status,
        selectedOptionId: status.attempt?.selectedOptionId,
      );
    } on Object catch (error) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        phase: DailyChallengePhase.error,
        error: error,
      );
    }
  }

  Future<void> submitAnswer(int optionId) async {
    if (!ref.mounted) return;
    final currentStatus = state.status;
    if (currentStatus == null ||
        currentStatus.alreadyPlayed ||
        state.phase == DailyChallengePhase.submitting) {
      return;
    }

    final dateKey = currentStatus.dateKey;
    final generation = ++_generation;
    state = state.copyWith(
      phase: DailyChallengePhase.submitting,
      selectedOptionId: optionId,
      clearError: true,
    );
    try {
      final updated = await ref
          .read(guessThePokemonRepositoryProvider)
          .submitDailyAnswer(dateKey: dateKey, optionId: optionId);
      if (!ref.mounted || generation != _generation) return;
      state = DailyChallengeState(
        phase: DailyChallengePhase.loaded,
        status: updated,
        selectedOptionId: updated.attempt?.selectedOptionId ?? optionId,
      );
    } on Object catch (error) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        phase: DailyChallengePhase.loaded,
        error: error,
      );
    }
  }

  /// Refreshes automatically if the local calendar day rolled over since load.
  Future<void> refreshIfNewDay() async {
    final today = formatLocalDateKey(ref.read(dailyChallengeClockProvider)());
    if (state.status?.dateKey != today) {
      await load(force: true);
    }
  }
}

final dailyChallengeProvider =
    NotifierProvider<DailyChallengeController, DailyChallengeState>(
      DailyChallengeController.new,
    );

/// Whether the current user/guest has already completed today's daily challenge.
///
/// Consumed by notification scheduling hooks (POK-42) to suppress reminders
/// once today's attempt is recorded.
final dailyChallengeCompletedTodayProvider = Provider<bool>((ref) {
  final state = ref.watch(dailyChallengeProvider);
  final today = formatLocalDateKey(ref.watch(dailyChallengeClockProvider)());
  final status = state.status;
  return status != null && status.dateKey == today && status.alreadyPlayed;
});
