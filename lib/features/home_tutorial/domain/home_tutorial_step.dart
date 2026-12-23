import 'package:pokedex_app/l10n/generated/app_localizations.dart';

/// Guided coach-mark steps spanning the main app screens and flows.
enum HomeTutorialStepId {
  searchAndFilters,
  discovery,
  detailCry,
  detailAudioAndInfo,
  regions,
  game,
  favorites,
  settings;

  /// Shell branch index hosting this step's screen.
  int get shellBranchIndex => switch (this) {
    HomeTutorialStepId.searchAndFilters ||
    HomeTutorialStepId.discovery ||
    HomeTutorialStepId.detailCry ||
    HomeTutorialStepId.detailAudioAndInfo => 0,
    HomeTutorialStepId.regions => 1,
    HomeTutorialStepId.game => 2,
    HomeTutorialStepId.favorites => 3,
    HomeTutorialStepId.settings => 4,
  };

  /// Whether this step requires the Pokémon detail route (`/pokemon/:id`).
  bool get requiresDetailRoute => switch (this) {
    HomeTutorialStepId.detailCry ||
    HomeTutorialStepId.detailAudioAndInfo => true,
    _ => false,
  };
}

extension HomeTutorialStepIdL10n on HomeTutorialStepId {
  String title(AppLocalizations l10n) => switch (this) {
    HomeTutorialStepId.searchAndFilters =>
      l10n.homeTutorialSearchAndFiltersTitle,
    HomeTutorialStepId.discovery => l10n.homeTutorialDiscoveryTitle,
    HomeTutorialStepId.detailCry => l10n.homeTutorialDetailCryTitle,
    HomeTutorialStepId.detailAudioAndInfo =>
      l10n.homeTutorialDetailAudioAndInfoTitle,
    HomeTutorialStepId.regions => l10n.homeTutorialRegionsTitle,
    HomeTutorialStepId.game => l10n.homeTutorialGameTitle,
    HomeTutorialStepId.favorites => l10n.homeTutorialFavoritesTitle,
    HomeTutorialStepId.settings => l10n.homeTutorialSettingsTitle,
  };

  String body(AppLocalizations l10n) => switch (this) {
    HomeTutorialStepId.searchAndFilters =>
      l10n.homeTutorialSearchAndFiltersBody,
    HomeTutorialStepId.discovery => l10n.homeTutorialDiscoveryBody,
    HomeTutorialStepId.detailCry => l10n.homeTutorialDetailCryBody,
    HomeTutorialStepId.detailAudioAndInfo =>
      l10n.homeTutorialDetailAudioAndInfoBody,
    HomeTutorialStepId.regions => l10n.homeTutorialRegionsBody,
    HomeTutorialStepId.game => l10n.homeTutorialGameBody,
    HomeTutorialStepId.favorites => l10n.homeTutorialFavoritesBody,
    HomeTutorialStepId.settings => l10n.homeTutorialSettingsBody,
  };
}
