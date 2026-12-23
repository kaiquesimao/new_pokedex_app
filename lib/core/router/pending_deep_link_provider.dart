import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds a deep-link destination captured while diverting the user through
/// onboarding, legal acceptance, or authentication.
class PendingDeepLinkNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void capture(String path) {
    if (state == path) return;
    state = path;
  }

  String? consume() {
    final value = state;
    if (value != null) {
      state = null;
    }
    return value;
  }
}

final pendingDeepLinkProvider =
    NotifierProvider<PendingDeepLinkNotifier, String?>(
      PendingDeepLinkNotifier.new,
    );
