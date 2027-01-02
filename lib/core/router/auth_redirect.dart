import 'package:pokedex_app/core/router/app_deep_links.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';

bool isPublicAuthRoute(String path) {
  return path == '/onboarding' ||
      path == '/welcome' ||
      path.startsWith('/login') ||
      path.startsWith('/register') ||
      path == '/forgot-password';
}

bool isPublicLegalRoute(String path) {
  return path == '/legal/terms' ||
      path == '/legal/privacy' ||
      path == '/legal/account-deletion';
}

bool isGuestShellRoute(String path) {
  return path == '/pokedex' ||
      path.startsWith('/regions') ||
      path == '/favorites' ||
      path == '/profile' ||
      path == '/game' ||
      path == '/leaderboard' ||
      path.startsWith('/pokemon/') ||
      path == '/abilities' ||
      path.startsWith('/abilities/') ||
      path == '/moves' ||
      path.startsWith('/moves/') ||
      path == '/items' ||
      path.startsWith('/items/');
}

bool isGuestAccessibleProfileRoute(String path) {
  return path == '/profile/terms' ||
      path == '/profile/privacy' ||
      path == '/profile/help' ||
      path == '/profile/about' ||
      path == '/support' ||
      path == '/donate';
}

bool isLegalAcceptanceExemptRoute(String path) {
  return isPublicAuthRoute(path) || isPublicLegalRoute(path);
}

/// Returns true when [path] is a valid app route eligible to be captured as a
/// pending deep link across onboarding, legal acceptance, or sign-in.
bool isDeepLinkableRoute(String path) {
  return AppDeepLinks.normalizePath(path) != null;
}

bool _canOpenPendingDeepLink({
  required AuthState auth,
  required String path,
}) {
  if (auth.isAuthenticated) {
    return !auth.needsEmailVerification;
  }
  return isPublicLegalRoute(path) ||
      isGuestShellRoute(path) ||
      isGuestAccessibleProfileRoute(path);
}

/// Resolves auth-aware redirects for the app router.
String? resolveAuthRedirect({
  required AuthState auth,
  required bool onboardingCompleted,
  required bool legalTermsAccepted,
  required String path,
  String? pendingDeepLink,
}) {
  final normalizedPending = pendingDeepLink != null
      ? AppDeepLinks.normalizePath(pendingDeepLink)
      : null;

  if (!onboardingCompleted) {
    if (path == '/onboarding' || isPublicLegalRoute(path)) {
      return null;
    }
    return '/onboarding';
  }

  if (!legalTermsAccepted) {
    if (isLegalAcceptanceExemptRoute(path)) {
      return null;
    }
    return '/welcome';
  }

  final pendingTarget =
      normalizedPending != null &&
          normalizedPending != path &&
          _canOpenPendingDeepLink(auth: auth, path: normalizedPending)
      ? normalizedPending
      : null;

  if (path == '/onboarding') {
    return pendingTarget ?? (auth.isAuthenticated ? '/pokedex' : '/welcome');
  }

  if (!auth.isAuthenticated) {
    if (path == '/login/success' || path == '/register/success') {
      return '/welcome';
    }
    if ((path == '/welcome' || path == '/pokedex') && pendingTarget != null) {
      return pendingTarget;
    }
    if (isPublicAuthRoute(path) ||
        isPublicLegalRoute(path) ||
        isGuestShellRoute(path) ||
        isGuestAccessibleProfileRoute(path)) {
      return null;
    }
    return '/welcome';
  }

  if (auth.needsEmailVerification) {
    const pendingVerificationRoutes = {
      '/register/verify-email',
      '/register/email',
      '/register/success',
    };
    if (pendingVerificationRoutes.contains(path)) return null;
    return '/register/verify-email';
  }

  if (path == '/welcome' || (path == '/pokedex' && pendingTarget != null)) {
    return pendingTarget ?? '/pokedex';
  }

  if (path == '/login/success' || path == '/register/success') {
    return null;
  }

  if (isPublicAuthRoute(path)) {
    return switch (path) {
      '/login' || '/login/email' => '/login/success',
      '/register' || '/register/verify-email' => '/register/success',
      '/register/email' => null,
      _ => pendingTarget ?? '/pokedex',
    };
  }

  return null;
}
