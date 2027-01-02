// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navPokedex => 'PokeData';

  @override
  String get navRegions => 'Regions';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navAccount => 'Account';

  @override
  String get navSettings => 'Settings';

  @override
  String get navGame => 'Game';

  @override
  String get profileHelpLanguageQuestion => 'How do I change the language?';

  @override
  String get profileHelpLanguageAnswer =>
      'In Settings → Language, tap \"App language\" to switch between Portuguese and English.';

  @override
  String get typeNormal => 'Normal';

  @override
  String get typeFire => 'Fire';

  @override
  String get typeWater => 'Water';

  @override
  String get typeElectric => 'Electric';

  @override
  String get typeGrass => 'Grass';

  @override
  String get typeIce => 'Ice';

  @override
  String get typeFighting => 'Fighting';

  @override
  String get typePoison => 'Poison';

  @override
  String get typeGround => 'Ground';

  @override
  String get typeFlying => 'Flying';

  @override
  String get typePsychic => 'Psychic';

  @override
  String get typeBug => 'Bug';

  @override
  String get typeRock => 'Rock';

  @override
  String get typeGhost => 'Ghost';

  @override
  String get typeDragon => 'Dragon';

  @override
  String get typeDark => 'Dark';

  @override
  String get typeSteel => 'Steel';

  @override
  String get typeFairy => 'Fairy';

  @override
  String get offlineBannerMessage =>
      'You are offline. Showing Pokémon saved on this device.';

  @override
  String get offlineEmptyTitleConnectivity => 'No connection';

  @override
  String get offlineEmptyTitleError => 'Failed to load';

  @override
  String get offlineRetryButton => 'Try again';

  @override
  String get searchHint => 'Search Pokémon...';

  @override
  String get otpCodeSemanticsPrefix => 'Verification code of ';

  @override
  String get otpCodeSemanticsSuffix => ' digits';

  @override
  String get otpResendSemantics => 'Resend verification code';

  @override
  String get otpResendButton => 'Resend code';

  @override
  String get authInvalidEmail => 'Invalid email';

  @override
  String get authUserDisabled => 'Account disabled';

  @override
  String get authUserNotFoundSignIn =>
      'We couldn\'t find an account with this email. Create one to continue.';

  @override
  String get authUserNotFound => 'User not found';

  @override
  String get authWrongPassword =>
      'Incorrect password. Try again or use \"Forgot password\".';

  @override
  String get authEmailAlreadyInUse => 'This email is already in use.';

  @override
  String get authEmailAlreadyInUseGoogle =>
      'This email is already in use with Google. Use \"I already have an account\" and sign in with Google.';

  @override
  String get authEmailAlreadyInUseApple =>
      'This email is already in use with Apple. Use \"I already have an account\" and sign in with Apple.';

  @override
  String get authWeakPassword => 'Use between 6 and 4096 characters.';

  @override
  String get authTooManyRequests => 'Too many attempts. Try again later';

  @override
  String get authNetworkRequestFailed => 'No connection. Check your internet';

  @override
  String get authRequiresRecentLogin => 'Please sign in again to continue';

  @override
  String get authInvalidCredentialEmailSignIn =>
      'Incorrect email or password. If you don\'t have an account yet, tap \"Create account\".';

  @override
  String get authInvalidCredentialOauth =>
      'Sign-in failed. If the problem continues, check SHA-1/SHA-256 in Firebase and download google-services.json again.';

  @override
  String get authAccountExistsWithDifferentCredential =>
      'This email is already registered with another sign-in method. Use Google, Apple or the original method.';

  @override
  String get authOperationNotAllowed =>
      'This sign-in method is not enabled in Firebase';

  @override
  String get authGenericError => 'Authentication error';

  @override
  String get authCreateAccountTitle => 'Create account';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authNameLabel => 'Name';

  @override
  String get authRegisterHeadlineEmail => 'What\'s your email?';

  @override
  String get authRegisterHeadlinePassword => 'Create a password';

  @override
  String get authRegisterHeadlineName => 'What should we call you?';

  @override
  String get authRegisterSubtitleEmail => 'Use a valid email address.';

  @override
  String get authRegisterSubtitleName =>
      'This name will appear in your trainer profile.';

  @override
  String get authContinueButton => 'Continue';

  @override
  String get authLoadingFinalizingRegistration => 'Finalizing registration...';

  @override
  String get authLoadingWait => 'Please wait...';

  @override
  String get authVerifyEmailTitle => 'Confirm email';

  @override
  String get authVerifyEmailHeadline => 'Confirm your email';

  @override
  String authVerifyEmailLinkSent(Object email) {
    return 'We sent a verification link to $email. Open the email, confirm the link and come back to continue.';
  }

  @override
  String authVerifyEmailCodeSent(Object email) {
    return 'We sent a 6-digit code to $email.';
  }

  @override
  String get authVerifyEmailAlreadyConfirmedButton =>
      'I already confirmed in my email';

  @override
  String get authVerifyEmailResendEmail => 'Resend email';

  @override
  String get authVerifyEmailResentEmail => 'A new email was sent.';

  @override
  String get authVerifyEmailResentCode => 'A new code was sent.';

  @override
  String get authVerifyEmailCreatingAccount => 'Creating account...';

  @override
  String get authVerifyEmailVerifying => 'Verifying...';

  @override
  String get authForgotCodeResentSnackbar => 'Code resent.';

  @override
  String get authForgotAppBarSuccess => 'Password reset';

  @override
  String get authForgotAppBarEmailSent => 'Email sent';

  @override
  String get authForgotAppBarDefault => 'Recover password';

  @override
  String get authForgotHeadlineEmail => 'Forgot your password?';

  @override
  String get authForgotHeadlineOtp => 'Confirm the code';

  @override
  String get authForgotHeadlineNewPassword => 'Create a new password';

  @override
  String get authForgotSubtitleEmail =>
      'Enter your email to receive a verification code.';

  @override
  String authForgotSubtitleOtp(Object email) {
    return 'Enter the 6-digit code sent to $email.';
  }

  @override
  String get authForgotNewPasswordLabel => 'New password';

  @override
  String get authForgotConfirmNewPasswordLabel => 'Confirm new password';

  @override
  String get authForgotPrimaryButtonEmail => 'Send code';

  @override
  String get authForgotPrimaryButtonNewPassword => 'Save new password';

  @override
  String get authProcessing => 'Processing...';

  @override
  String get authLoginTitle => 'Sign in';

  @override
  String get authLoginHeadline => 'Sign in with your email';

  @override
  String get authLoginInstructions =>
      'Use the email and password registered in the app. Accounts created with Google or Apple must sign in via those buttons.';

  @override
  String get authForgotPasswordText => 'Forgot my password';

  @override
  String get authLoginButtonLabel => 'Sign in';

  @override
  String get authLoadingSigningIn => 'Signing in...';

  @override
  String get authWelcomeSkipButton => 'Explore without account';

  @override
  String get authWelcomeQuestion => 'Ready for this adventure?';

  @override
  String get authWelcomeSubtitle =>
      'Just create an account and start exploring the world of Pokémon today!';

  @override
  String get authWelcomeCreateAccount => 'Create account';

  @override
  String get authWelcomeHaveAccount => 'I already have an account';

  @override
  String get authDefaultTrainerName => 'Trainer';

  @override
  String authLoginSuccessWelcomeBack(Object name) {
    return 'Welcome back, $name!';
  }

  @override
  String get authLoginSuccessMessage =>
      'We hope you had a long journey since the last time you visited us.';

  @override
  String get authLoginSuccessContinue => 'Continue';

  @override
  String get authLoginRequiredSemanticsLabel => 'Sign in to save favorites';

  @override
  String get authLoginRequiredTitle => 'Sign in to save favorites';

  @override
  String get authLoginRequiredDescription =>
      'Create an account or sign in to sync your favorite Pokémon.';

  @override
  String get authLoginRequiredSignIn => 'Sign in';

  @override
  String get authLoginRequiredCreateAccount => 'Create account';

  @override
  String get authLegalAcceptTerms =>
      'Accept Terms of Use and Privacy Policy to continue.';

  @override
  String get authSpamReminder =>
      'If you don\'t find it, check your spam or junk folder as well.';

  @override
  String get authUnverifiedFirebase =>
      'Email not yet verified. Open the sent link and try again. If you don\'t find it, check your spam or junk folder as well.';

  @override
  String get authServiceUnavailable => 'Service unavailable. Try again later.';

  @override
  String get authInvalidSession => 'Invalid session';

  @override
  String get authFillEmailAndPassword => 'Fill email and password';

  @override
  String get authFillAllFields => 'Fill all fields';

  @override
  String get authSignInToChangePassword => 'Sign in to change the password';

  @override
  String get authSignInToContinue => 'Sign in to continue';

  @override
  String get authLoginWithGoogleUnavailable => 'Google sign-in unavailable';

  @override
  String get authGoogleSignInNeedsWasmWithoutIsolation =>
      'Google Sign-In needs Wasm without cross-origin isolation. Use --wasm --no-cross-origin-isolation (see launch config Chrome Wasm).';

  @override
  String get authUseGoogleButton => 'Use the Google button to sign in';

  @override
  String get authLoginWithAppleUnavailable => 'Apple sign-in unavailable';

  @override
  String get authLoginWithAppleOnlyOnIOS =>
      'Apple sign-in available on iOS only';

  @override
  String get authInvalidCodeTryAgain => 'Invalid code. Try again.';

  @override
  String get authPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get authEnterYourCurrentPassword => 'Enter your current password';

  @override
  String get authEnterYourName => 'Enter your name';

  @override
  String authDisplayNameTooLong(int maxLength) {
    return 'Name too long (max. $maxLength characters).';
  }

  @override
  String get authCurrentPasswordIncorrect => 'Current password is incorrect';

  @override
  String get authCreateAccountBeforeVerifying =>
      'Create an account before verifying the email';

  @override
  String get authUseLinkToResetPassword =>
      'Use the link sent by email to reset your password';

  @override
  String get authNewEmailDifferentFromCurrent =>
      'The new email must be different from the current one';

  @override
  String get authForgotVerifyEmailTitle => 'Check your email';

  @override
  String authForgotVerifyEmailSent(Object email) {
    return 'We sent a link to reset your password to $email.';
  }

  @override
  String get authBackToLogin => 'Back to login';

  @override
  String get authForgotSuccessTitle => 'Password reset successful!';

  @override
  String get authForgotSuccessSubtitle =>
      'Use your new password to sign in to PokeData.';

  @override
  String get authRegisterWelcomeHeadline =>
      'Almost ready to explore this world!';

  @override
  String get authRegisterSubtitle => 'How would you like to connect?';

  @override
  String get profileLogoutButton => 'Sign out';

  @override
  String profileLoggedInAs(Object name) {
    return 'You are signed in as $name.';
  }

  @override
  String get profileNotificationsTitle => 'Notifications';

  @override
  String get profileNotifyNewPokemon => 'New Pokémon';

  @override
  String get profileNotifyAppUpdates => 'App updates';

  @override
  String get profilePublicProfileLabel =>
      'Show my trainer name on the leaderboard';

  @override
  String get profileLanguageTitle => 'Language';

  @override
  String get profileAppLanguageLabel => 'App language';

  @override
  String get profileGeneralTitle => 'General';

  @override
  String get profileVersionLabel => 'Version';

  @override
  String get profileTermsLabel => 'Terms of use';

  @override
  String get profilePrivacyLabel => 'Privacy policy';

  @override
  String get profileAccountDeletionLabel => 'Account and data deletion';

  @override
  String get profileHelpLabel => 'Help';

  @override
  String get profileAboutLabel => 'About';

  @override
  String get profileSupportLabel => 'Support the project';

  @override
  String get profileSupportError =>
      'Could not open the donation page. Try again later.';

  @override
  String get profileRateAppLabel => 'Rate the app';

  @override
  String get profileRateAppError =>
      'Could not open the store listing. Try again later.';

  @override
  String get appUpdateReadyMessage => 'Update downloaded. Restart to install.';

  @override
  String get appUpdateRestartAction => 'Restart';

  @override
  String get profileActionSuccess => 'Action completed';

  @override
  String evolutionTriggerLevel(Object minLevel) {
    return 'Level $minLevel';
  }

  @override
  String get evolutionTriggerTrade => 'Trade';

  @override
  String get evolutionTriggerUseItem => 'Use item';

  @override
  String get evolutionTriggerLevelUp => 'Level up';

  @override
  String get evolutionTriggerOther => 'Other';

  @override
  String get evolutionTriggerDuringDay => 'During the day';

  @override
  String get evolutionTriggerAtNight => 'At night';

  @override
  String evolutionTriggerHoldingItem(Object heldItem) {
    return 'Holding $heldItem';
  }

  @override
  String get statHp => 'HP';

  @override
  String get statAttack => 'Attack';

  @override
  String get statDefense => 'Defense';

  @override
  String get statSpecialAttack => 'Sp. Atk';

  @override
  String get statSpecialDefense => 'Sp. Def';

  @override
  String get statSpeed => 'Speed';

  @override
  String get abilityHiddenSuffix => ' (hidden)';

  @override
  String get genderNone => 'Genderless';

  @override
  String get genderMaleOnly => 'Male only';

  @override
  String get genderFemaleOnly => 'Female only';

  @override
  String genderFemalePercent(String percent) {
    return '$percent% female';
  }

  @override
  String get hatchNever => 'Does not hatch from egg';

  @override
  String hatchSteps(String steps) {
    return '$steps steps';
  }

  @override
  String get filterTypeLabel => 'Type';

  @override
  String get filterClearButton => 'Clear';

  @override
  String get filterAllTypes => 'All types';

  @override
  String get filterGenerationLabel => 'Generation';

  @override
  String get filterAdvancedLabel => 'Advanced filters';

  @override
  String get filterTypesTitle => 'Types';

  @override
  String get filterTypeSemantics => 'Pokémon type filter';

  @override
  String get filterAdvancedTitle => 'Advanced filters';

  @override
  String get filterWeaknessTitle => 'Weakness';

  @override
  String get filterHeightTitle => 'Height';

  @override
  String get filterWeightTitle => 'Weight';

  @override
  String get filterFormsLabel => 'Forms';

  @override
  String get filterFormsTitle => 'Forms';

  @override
  String get filterFormsSemantics => 'Pokémon form category filter';

  @override
  String get filterFormMega => 'Mega';

  @override
  String get filterFormGigantamax => 'Gigantamax';

  @override
  String get filterFormRegional => 'Regional';

  @override
  String get filterFormOtherSpecial => 'Other specials';

  @override
  String get filterShowShinyLabel => 'Show shiny in list';

  @override
  String get filterSortTitle => 'Sort';

  @override
  String get filterSortSemantics => 'Pokémon list sort order';

  @override
  String get filterNoPokemonFound => 'No Pokémon found';

  @override
  String get recentPokemonTitle => 'Recent';

  @override
  String get recentPokemonClear => 'Clear';

  @override
  String recentPokemonOpenSemantics(String name) {
    return 'Open $name';
  }

  @override
  String get sortNumberAsc => 'Lowest number';

  @override
  String get sortNumberDesc => 'Highest number';

  @override
  String get sortNameAsc => 'A-Z';

  @override
  String get sortNameDesc => 'Z-A';

  @override
  String get heightBucketSmall => 'Short (< 1 m)';

  @override
  String get heightBucketMedium => 'Medium (1–2 m)';

  @override
  String get heightBucketLarge => 'Tall (> 2 m)';

  @override
  String get weightBucketLight => 'Light (< 10 kg)';

  @override
  String get weightBucketMedium => 'Medium (10–100 kg)';

  @override
  String get weightBucketHeavy => 'Heavy (> 100 kg)';

  @override
  String generationPicker(Object roman) {
    return 'Generation $roman';
  }

  @override
  String generationFallback(int id) {
    return 'Generation $id';
  }

  @override
  String regionGenerationBadgeEn(Object roman) {
    return 'GEN $roman';
  }

  @override
  String regionGenerationBadgePt(int number) {
    return '$numberª GENERATION';
  }

  @override
  String get favoritesGuestTitle => 'You need to sign in to do this.';

  @override
  String get favoritesGuestSubtitle =>
      'To access this feature, sign in or create an account. Do it now!';

  @override
  String get favoritesGuestAction => 'Sign in or register';

  @override
  String get favoritesEmptyTitle => 'You have not favorited any Pokémon :(';

  @override
  String get favoritesEmptySubtitle =>
      'Tap the heart icon on your favorite Pokémon and they will appear here.';

  @override
  String favoritesRemovedSnackbar(Object name) {
    return '$name removed from favorites';
  }

  @override
  String get pokemonDetailEvolutions => 'Evolutions';

  @override
  String get pokemonDetailNoEvolution => 'This Pokémon does not evolve.';

  @override
  String get pokemonDetailStats => 'Stats';

  @override
  String get pokemonDetailWeaknesses => 'Weaknesses';

  @override
  String get detailWeight => 'Weight';

  @override
  String get detailHeight => 'Height';

  @override
  String get detailCategory => 'Category';

  @override
  String get detailAbility => 'Ability';

  @override
  String get detailGender => 'Gender';

  @override
  String get flavorTextTranslating => 'Translating description...';

  @override
  String get favoriteAddSemantics => 'Add to favorites';

  @override
  String get favoriteRemoveSemantics => 'Remove from favorites';

  @override
  String get authContinueWithApple => 'Continue with Apple';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authContinueWithEmail => 'Continue with email';

  @override
  String get legalAcceptPrefix => 'I have read and accept the ';

  @override
  String get legalAcceptMiddle => ' and the ';

  @override
  String get legalLoadTermsError => 'Could not load the terms of use.';

  @override
  String get legalLoadPrivacyError => 'Could not load the privacy policy.';

  @override
  String get legalLoadAccountDeletionError =>
      'Could not load the account deletion information.';

  @override
  String get helpFaqTitle => 'Frequently asked questions';

  @override
  String get helpSupportTitle => 'Support';

  @override
  String get helpSupportBody =>
      'Did not find what you need? Report the problem through the form below and our team will investigate it. You can attach a photo from your gallery.';

  @override
  String get helpSupportBodyUnavailable =>
      'Did not find what you need? Check the FAQ above. Bug reporting is unavailable in this build (missing Sentry configuration).';

  @override
  String get helpReportBugLabel => 'Report a bug in the app';

  @override
  String get helpBugReportTitle => 'Report a bug';

  @override
  String get helpBugReportNameLabel => 'Name';

  @override
  String get helpBugReportEmailLabel => 'Email';

  @override
  String get helpBugReportMessageLabel => 'Description';

  @override
  String get helpBugReportMessageHint =>
      'What went wrong? What did you expect?';

  @override
  String get helpBugReportMessageRequired => 'Please describe the problem.';

  @override
  String get helpBugReportAttachmentLabel => 'Attachment (optional)';

  @override
  String get helpBugReportAttachImage => 'Choose image from gallery';

  @override
  String get helpBugReportRemoveImage => 'Remove image';

  @override
  String get helpBugReportSubmit => 'Send report';

  @override
  String get helpBugReportSuccess => 'Thanks! Your report was sent.';

  @override
  String get helpBugReportSubmitError =>
      'Could not send the report. Try again.';

  @override
  String get helpBugReportPickImageError =>
      'Could not open the gallery. Try again.';

  @override
  String get helpExploreGuestQuestion => 'How do I explore without an account?';

  @override
  String get helpExploreGuestAnswer =>
      'On the welcome screen, tap \"Explore without account\" to browse the Pokédex, regions, Pokémon details, and play \"Who\'s That Pokémon?\" without signing in. An account is optional and unlocks synced favorites and the online leaderboard.';

  @override
  String get helpDiscoveryQuestion =>
      'How do Pokémon of the Day, Surprise me, and Recent Pokémon work?';

  @override
  String get helpDiscoveryAnswer =>
      'At the top of the PokeData tab, the \"Pokémon of the day\" card highlights a different Pokémon each day. Tap \"Surprise me\" (or \"Random from filter\" when filters are active) to open a random Pokémon. Pokémon you view appear in the \"Recently viewed\" strip for quick access.';

  @override
  String get helpFavoriteQuestion => 'How do I favorite Pokémon?';

  @override
  String get helpFavoriteAnswer =>
      'Tap the heart icon in the list or on the detail page. On the Favorites tab, you can also swipe a card left to remove it. Sign in to save and sync favorites across devices.';

  @override
  String get helpSoundQuestion =>
      'How do I hear a Pokémon\'s cry and description?';

  @override
  String get helpSoundAnswer =>
      'On a Pokémon\'s detail page, tap the sound button or the artwork to hear its cry. Swipe the artwork for other forms, and tap the speaker icon on the description to hear it read aloud.';

  @override
  String get helpFilterQuestion => 'How do I filter the Pokémon list?';

  @override
  String get helpFilterAnswer =>
      'On the PokeData tab, use the search bar (name or number) along with Type, Forms (including Shiny), Sort, Generation, and Advanced filters (weakness, height, and weight). Each region on the Regions tab also has its own search and filters.';

  @override
  String get helpMegaFormsQuestion =>
      'What are mega evolutions and other forms?';

  @override
  String get helpMegaFormsAnswer =>
      'On the PokeData tab, open the Forms filter and select categories (Mega, Gigantamax, Regional, Other specials, or Show Shiny) to display them in the list. On a Pokémon\'s detail page, you can also swipe the artwork to switch between those forms and Shiny.';

  @override
  String get helpGameQuestion =>
      'How do \"Who\'s That Pokémon?\" and the leaderboard work?';

  @override
  String get helpGameAnswer =>
      'On the Game tab, identify each Pokémon from its silhouette before time runs out to build your score. When signed in, your best score can be published to the global leaderboard; without an account or internet connection, you can still play locally.';

  @override
  String get helpUpdatesQuestion =>
      'Where can I see what\'s new and version history?';

  @override
  String get helpUpdatesAnswer =>
      'Whenever the app updates, a summary of what\'s new appears automatically. You can also browse the full version history anytime by tapping \"Version\" in Settings or on the About screen.';

  @override
  String get helpOfflineQuestion => 'Does the app work offline?';

  @override
  String get helpOfflineAnswer =>
      'Recently visited Pokémon and details remain accessible from local cache, and \"Who\'s That Pokémon?\" can also be played offline. An internet connection is needed to search new Pokémon, refresh data, or publish scores to the global leaderboard.';

  @override
  String aboutVersion(Object version, Object build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutVersionLoading => 'Version …';

  @override
  String get aboutVersionUnavailable => 'Version unavailable';

  @override
  String get aboutTagline =>
      'A fan-made Pokédex to explore Pokémon, regions, favorites, and details — with data from PokéAPI.';

  @override
  String get aboutDevelopedBy => 'Created by';

  @override
  String get aboutAcknowledgments => 'Thanks';

  @override
  String get aboutCredits => 'Credits';

  @override
  String get aboutKaiqueTitle => 'Kaique Simão';

  @override
  String get aboutKaiqueBody => 'Creator of PokeData.';

  @override
  String get aboutJuniorTitle => 'Junior Saraiva';

  @override
  String get aboutJuniorBody =>
      'Created the visual design that inspired this app.';

  @override
  String get aboutLinkedInProfile => 'LinkedIn profile';

  @override
  String get aboutFigmaProject => 'View original design';

  @override
  String get aboutCreditPokeApiTitle => 'PokéAPI';

  @override
  String get aboutCreditPokeApiBody =>
      'Thanks for the Pokémon, species, type, and evolution data used in this app.';

  @override
  String get aboutSupportTitle => 'Support the project';

  @override
  String get aboutSupportBody =>
      'PokeData is free for everyone — no ads, and nothing is locked. If you\'d like to help keep it that way, an optional contribution is always welcome. And if you can\'t donate right now, leaving a rating on Google Play already helps a lot!';

  @override
  String get aboutSupportBodyWeb =>
      'PokeData is free for everyone — no ads, and nothing is locked. If you\'d like to help keep it that way, an optional contribution is always welcome. There\'s no pressure, and supporting doesn\'t change anything in the app.';

  @override
  String get aboutSupportButton => 'Donate on Ko-fi';

  @override
  String get supportPromptTitle => 'Thanks for supporting PokeData';

  @override
  String get supportPromptBody =>
      'If you can, a coffee helps keep the app running and improving. Can\'t donate right now? No worries — leaving a rating on Google Play already helps a lot!';

  @override
  String get supportPromptBodyWeb =>
      'If you can, a coffee helps keep the app running and improving.';

  @override
  String get supportPromptRateButton => 'Rate on Google Play';

  @override
  String get supportPromptNotNow => 'Not now';

  @override
  String get androidWebInstallTitle => 'Get PokeData on Google Play';

  @override
  String get androidWebInstallBody =>
      'You\'re using the web version on an Android device. Install the app from Google Play for a faster, fuller experience!';

  @override
  String get androidWebInstallAction => 'Install on Google Play';

  @override
  String get androidWebInstallContinueWeb => 'Continue on web';

  @override
  String get favoritesEmptySupportCta => 'Support with a coffee';

  @override
  String get aboutDisclaimer =>
      'PokeData is an unofficial fan app. It is not developed, endorsed, or affiliated with Nintendo, Creatures Inc., GAME FREAK, or The Pokémon Company. Pokémon © Nintendo / Creatures Inc. / GAME FREAK.';

  @override
  String get errorNetworkOffline => 'No internet connection.';

  @override
  String get errorTooManyRequests =>
      'Too many requests. Wait a moment and try again.';

  @override
  String get errorServiceUnavailable =>
      'The service is temporarily unavailable. Try again in a moment.';

  @override
  String get errorGenericRetry => 'Something went wrong. Try again.';

  @override
  String errorLoadDataWithStatus(int statusCode) {
    return 'Could not load data ($statusCode). Try again.';
  }

  @override
  String get errorLoadPokemonList => 'Could not load the Pokémon list';

  @override
  String get errorLoadPokemon => 'Could not load the Pokémon';

  @override
  String get errorLoadRegions => 'Could not load the regions';

  @override
  String get errorLoadRegion => 'Could not load the region';

  @override
  String get errorLoadPokedex => 'Could not load the Pokédex';

  @override
  String get errorLoadGeneration => 'Could not load the generation';

  @override
  String get errorLoadType => 'Could not load the type';

  @override
  String get errorLoadAbility => 'Could not load the ability';

  @override
  String get errorLoadEggGroup => 'Could not load the egg group';

  @override
  String get errorLoadItem => 'Could not load the item';

  @override
  String get errorLoadEvolutionChain => 'Could not load the evolution chain';

  @override
  String get errorLoadSpecies => 'Could not load the species';

  @override
  String get errorLoadForm => 'Could not load the form';

  @override
  String get offlineEmptyCacheDefault =>
      'No connection and no Pokémon saved on this device.\nConnect once to download the Pokédex.';

  @override
  String get offlinePokemonNotCached =>
      'This Pokémon is not saved on this device.';

  @override
  String offlineRegionPokedexNotCached(Object regionName) {
    return 'The $regionName regional Pokédex is not saved on this device.\nOpen this region online at least once.';
  }

  @override
  String authPasswordTooShort(int minLength) {
    return 'Password must be at least $minLength characters.';
  }

  @override
  String authPasswordTooLong(int maxLength) {
    return 'Password must be at most $maxLength characters.';
  }

  @override
  String get authEmailAlreadyInUseSignIn =>
      'This email is already in use. Use \"I already have an account\" to sign in.';

  @override
  String get authEmailAlreadyInUseTrySocial =>
      'This email is already in use. Try signing in with Google or use \"I already have an account\".';

  @override
  String get authInvalidCredentialsGeneric => 'Invalid credentials. Try again.';

  @override
  String get profileSocialAccountCredentials =>
      'Google or Apple accounts cannot change password, email, or name here.';

  @override
  String get profileLogoutConfirmSemantics => 'Confirm account sign out';

  @override
  String get profileLogoutConfirmTitle => 'Are you sure you want to sign out?';

  @override
  String get profileLogoutConfirmYes => 'Yes, sign out';

  @override
  String get profileLogoutConfirmYesSemantics => 'Yes, sign out of account';

  @override
  String get profileLogoutConfirmNo => 'No, cancel';

  @override
  String get profileLogoutConfirmNoSemantics => 'No, cancel sign out';

  @override
  String get profileDeleteAccountButton => 'Delete account';

  @override
  String get profileDeleteAccountConfirmSemantics => 'Confirm account deletion';

  @override
  String get profileDeleteAccountConfirmTitle =>
      'Delete your account permanently?';

  @override
  String get profileDeleteAccountConfirmBody =>
      'This removes your account and synced favorites. This cannot be undone.';

  @override
  String get profileDeleteAccountConfirmYes => 'Yes, delete account';

  @override
  String get profileDeleteAccountConfirmYesSemantics =>
      'Yes, permanently delete account';

  @override
  String get profileDeleteAccountConfirmNo => 'No, cancel';

  @override
  String get profileDeleteAccountConfirmNoSemantics =>
      'No, cancel account deletion';

  @override
  String get profileDeleteAccountPasswordHint => 'Current password';

  @override
  String get profileDeleteAccountError =>
      'Could not delete account. Try again.';

  @override
  String get profileAccountDeletionLink => 'How account deletion works';

  @override
  String get onboardingSlide1Title => 'All Pokémon in one place';

  @override
  String get onboardingSlide1Subtitle =>
      'Browse a vast list of Pokémon from every generation by Nintendo';

  @override
  String get onboardingSlide2Title => 'Search by type and region';

  @override
  String get onboardingSlide2Subtitle =>
      'Filter Pokémon by type, generation, and region to find what you need in seconds.';

  @override
  String get onboardingSlide3Title => 'Keep your Pokédex up to date';

  @override
  String get onboardingSlide3Subtitle =>
      'Sign up and keep your profile, favorite Pokémon, settings, and more saved in the app, even without an internet connection.';

  @override
  String get onboardingSkipButton => 'Skip';

  @override
  String get onboardingContinueButton => 'Continue';

  @override
  String get onboardingStartButton => 'Let\'s get started!';

  @override
  String get homeTutorialSkipButton => 'Skip';

  @override
  String get homeTutorialBackButton => 'Back';

  @override
  String get homeTutorialNextButton => 'Next';

  @override
  String get homeTutorialDoneButton => 'Got it';

  @override
  String get homeTutorialReplayButton => 'View app tutorial again';

  @override
  String homeTutorialStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get homeTutorialSearchAndFiltersTitle => 'Search, filter & forms';

  @override
  String get homeTutorialSearchAndFiltersBody =>
      'Find any Pokémon by name or number and filter by type, generation, Mega, Gigantamax, and Shiny.';

  @override
  String get homeTutorialDiscoveryTitle => 'Daily discovery';

  @override
  String get homeTutorialDiscoveryBody =>
      'Check out today\'s Pokémon of the Day or tap \"Surprise me\" to explore a random Pokémon.';

  @override
  String get homeTutorialDetailCryTitle => 'Pokémon cry & forms';

  @override
  String get homeTutorialDetailCryBody =>
      'Tap the sound button or the Pokémon to hear its cry. Swipe the artwork to browse Shiny, Mega, and other forms.';

  @override
  String get homeTutorialDetailAudioAndInfoTitle =>
      'Audio description & details';

  @override
  String get homeTutorialDetailAudioAndInfoBody =>
      'Tap the speaker icon to hear the Pokédex description read aloud. Scroll down for weaknesses, tappable evolutions, and stats.';

  @override
  String get homeTutorialRegionsTitle => 'Regional Pokédex';

  @override
  String get homeTutorialRegionsBody =>
      'Explore each region and generation separately, from Kanto to Paldea, with dedicated search and filters.';

  @override
  String get homeTutorialGameTitle => 'Who\'s That Pokémon?';

  @override
  String get homeTutorialGameBody =>
      'Guess silhouettes against the clock and climb the global leaderboard.';

  @override
  String get homeTutorialFavoritesTitle => 'Favorites';

  @override
  String get homeTutorialFavoritesBody =>
      'Tap the heart on any Pokémon to save it here and sync your favorites across devices with an account.';

  @override
  String get homeTutorialSettingsTitle => 'Settings & updates';

  @override
  String get homeTutorialSettingsBody =>
      'Switch language (PT/EN), manage your account, check release history, and replay this tutorial anytime in Help.';

  @override
  String get profileCurrentPasswordLabel => 'Current password';

  @override
  String get profileSaveButton => 'Save';

  @override
  String get profileFinishButton => 'Done';

  @override
  String get profileBackToAccount => 'Back to account';

  @override
  String get profileEditNameTitle => 'Edit name';

  @override
  String get profileEditNameSubtitle =>
      'This name appears on your profile and when you sign in.';

  @override
  String get profileSecurityPasswordSubtitle =>
      'For security, confirm your password before continuing.';

  @override
  String get changePasswordAppBarTitle => 'Change password';

  @override
  String get changePasswordAppBarSuccess => 'Password changed';

  @override
  String get changePasswordHeadlineCurrent => 'What is your current password?';

  @override
  String get changePasswordHeadlineConfirm => 'Confirm the new password';

  @override
  String get changePasswordSubtitleConfirm =>
      'Enter the new password again to confirm.';

  @override
  String get changePasswordSaveButton => 'Save password';

  @override
  String get changePasswordSuccessTitle => 'Password changed successfully!';

  @override
  String get changePasswordSuccessSubtitle =>
      'Your new password is active. Use it on your next sign-in.';

  @override
  String get changeEmailAppBarTitle => 'Change email';

  @override
  String get changeEmailAppBarSuccess => 'Email updated';

  @override
  String get changeEmailNewEmailLabel => 'New email';

  @override
  String get changeEmailHeadlineCurrentPassword =>
      'What is your current password?';

  @override
  String get changeEmailHeadlineNewEmail => 'What is the new email?';

  @override
  String get changeEmailHeadlineVerify => 'Confirm the new email';

  @override
  String get changeEmailSubtitleNewEmailFirebase =>
      'We will send a verification link to the new address.';

  @override
  String get changeEmailSubtitleNewEmailMock =>
      'Enter the new email for your account.';

  @override
  String changeEmailSubtitleVerifyFirebase(Object email) {
    return 'Open the link sent to $email and tap \"I already confirmed\".';
  }

  @override
  String get changeEmailSendVerificationButton => 'Send verification';

  @override
  String get changeEmailConfirmCodeButton => 'Confirm code';

  @override
  String get changeEmailSuccessTitle => 'Email updated!';

  @override
  String changeEmailSuccessSubtitle(Object email) {
    return 'Your account now uses $email.';
  }

  @override
  String get authRegisterSuccessTitle =>
      'Your account was created successfully!';

  @override
  String get authRegisterSuccessSubtitle =>
      'Welcome, trainer! We\'re excited to follow your journey.';

  @override
  String get trainerAvatarBugCatcherLabel => 'Bug Catcher';

  @override
  String get trainerAvatarPokemaniacLabel => 'Poké Maniac';

  @override
  String get pokemonImageLoadingSemantics => 'Loading Pokémon image';

  @override
  String get pokemonCryPlaySemantics => 'Play Pokémon cry';

  @override
  String get pokemonDescriptionTtsPlaySemantics => 'Listen to description';

  @override
  String get pokemonDescriptionTtsStopSemantics => 'Stop reading';

  @override
  String get pokemonFormLabelNormal => 'Normal';

  @override
  String get pokemonFormLabelShiny => 'Shiny';

  @override
  String get pokemonFormLabelMega => 'Mega';

  @override
  String get pokemonFormLabelMegaX => 'Mega X';

  @override
  String get pokemonFormLabelMegaY => 'Mega Y';

  @override
  String get pokemonFormLabelAlola => 'Alola';

  @override
  String get pokemonFormLabelGalar => 'Galar';

  @override
  String get pokemonFormLabelHisui => 'Hisui';

  @override
  String get pokemonFormLabelPaldea => 'Paldea';

  @override
  String get pokemonFormLabelGigantamax => 'Gigantamax';

  @override
  String pokemonFormCarouselSemantics(String formLabel) {
    return '$formLabel, swipe to see other forms';
  }

  @override
  String get pokemonFormsLoading => 'Loading forms';

  @override
  String get firebaseConfigErrorTitle => 'Configuration unavailable';

  @override
  String get firebaseConfigErrorBody =>
      'This production build requires Firebase. Configure dart_defines.json and rebuild the app with --dart-define-from-file=dart_defines.json.';

  @override
  String get gameTitle => 'Who\'s that Pokémon?';

  @override
  String get gameGuestMessage => 'Play as a guest';

  @override
  String get gameStartButton => 'Start game';

  @override
  String get gameRoundPrompt => 'Which Pokémon is hidden?';

  @override
  String get gameAnswerCorrect => 'Correct!';

  @override
  String get gameAnswerWrong => 'Wrong!';

  @override
  String get gameAnswerTimeout => 'Time\'s up!';

  @override
  String gameTimerSemantics(int seconds) {
    return '$seconds seconds remaining';
  }

  @override
  String gameCorrectWas(String name) {
    return 'It was $name';
  }

  @override
  String gamePokemonNumber(Object id) {
    return 'Pokémon #$id';
  }

  @override
  String gameAnswerSemantics(Object name) {
    return 'Answer $name';
  }

  @override
  String gameScore(Object score) {
    return '$score points';
  }

  @override
  String get gameResultTitle => 'Game result';

  @override
  String gameBestScore(Object score) {
    return 'Best score: $score';
  }

  @override
  String get gamePlayAgainButton => 'Play again';

  @override
  String get gamePublishButton => 'Publish score';

  @override
  String get gameRetryPublicationButton => 'Try publishing again';

  @override
  String get gamePublicationPending => 'Publishing score...';

  @override
  String get gamePublicationFailed => 'The score could not be published.';

  @override
  String get gamePublishedMessage =>
      'Your score was published to the leaderboard.';

  @override
  String get gamePublicOnlyMessage =>
      'Sign in to publish your score to the leaderboard.';

  @override
  String get gameAbandonTooltip => 'Abandon game';

  @override
  String get gameAbandonTitle => 'Leave the game?';

  @override
  String get gameAbandonMessage => 'Your progress in this game will be lost.';

  @override
  String get gameAbandonButton => 'Leave game';

  @override
  String get gameKeepPlayingButton => 'Keep playing';

  @override
  String get gameLoading => 'Preparing game...';

  @override
  String get gameError => 'The game could not be started.';

  @override
  String get gameOnlineStartError =>
      'Couldn\'t connect to the leaderboard. Try again or play offline (unranked).';

  @override
  String get gamePlayOfflineButton => 'Play offline (unranked)';

  @override
  String get gameOfflineNotRankedMessage =>
      'Offline match: this score won\'t appear on the leaderboard.';

  @override
  String get gameAnswerError => 'Couldn\'t submit your answer.';

  @override
  String get gameRetryButton => 'Try again';

  @override
  String get gameLeaderboardButton => 'View leaderboard';

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String get leaderboardGeneralTab => 'All time';

  @override
  String get leaderboardWeeklyTab => 'This week';

  @override
  String get leaderboardDailyStreakTab => 'Streak';

  @override
  String leaderboardStreakDays(int count) {
    return '${count}d';
  }

  @override
  String leaderboardBestStreakSubtitle(int count) {
    return 'Best: ${count}d';
  }

  @override
  String get leaderboardCurrentUser => 'You';

  @override
  String get leaderboardAnonymousTrainer => 'Anonymous Trainer';

  @override
  String get leaderboardEmpty => 'No scores have been published yet.';

  @override
  String get leaderboardOffline => 'Leaderboard unavailable offline.';

  @override
  String get leaderboardError => 'Could not load the leaderboard.';

  @override
  String get leaderboardRetry => 'Try again';

  @override
  String get leaderboardSignInGuidance =>
      'Sign in to publish your score and appear with your trainer name.';

  @override
  String get dailyChallengeTitle => 'Daily Challenge';

  @override
  String get dailyChallengeSubtitle => 'One Pokémon per day for everyone';

  @override
  String get dailyChallengePlayButton => 'Play daily challenge';

  @override
  String get dailyChallengePlayedBadge => 'Done today';

  @override
  String get dailyChallengeWinBadge => 'You got it!';

  @override
  String get dailyChallengeLossBadge => 'Missed today';

  @override
  String dailyChallengeStreakShort(int count) {
    return '${count}d';
  }

  @override
  String dailyChallengeBestStreak(int count) {
    return 'Best: ${count}d';
  }

  @override
  String dailyChallengeNextIn(String time) {
    return 'Next in $time';
  }

  @override
  String get dailyChallengeDoneButton => 'Done';

  @override
  String get dailyChallengeShareButton => 'Share result';

  @override
  String get dailyChallengeShareCopied => 'Result copied!';

  @override
  String dailyChallengeShareWin(String date, int streak, String url) {
    return 'PokeData Daily Challenge ($date) · Got it! ✅ · 🔥 ${streak}d streak\n$url';
  }

  @override
  String dailyChallengeShareLoss(String date, String url) {
    return 'PokeData Daily Challenge ($date) · Missed today ❌\n$url';
  }

  @override
  String dailyChallengeViewEntryButton(String name) {
    return 'View $name\'s Pokédex';
  }

  @override
  String get dailyChallengeViewLeaderboardButton => 'View streak leaderboard';

  @override
  String get dailyChallengeSignInHint =>
      'Sign in to sync your streak and join the leaderboard.';

  @override
  String get dailyChallengeLoadError => 'Could not load today\'s challenge.';

  @override
  String get dailyChallengeSubmitError => 'Could not submit your answer.';

  @override
  String dailyChallengeCurrentStreakResult(int count) {
    return 'Current streak: ${count}d';
  }

  @override
  String dailyChallengeTotalWins(int count) {
    return 'Total wins: $count';
  }

  @override
  String get whatsNewTitle => 'What\'s new';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNewDismissButton => 'Got it';

  @override
  String get whatsNewRateButton => 'Rate the app';

  @override
  String get whatsNewPlayButton => 'Play';

  @override
  String get whatsNewDonateButton => 'Donate';

  @override
  String get whatsNewSheetSemantics => 'What\'s new in this version';

  @override
  String get whatsNewDismissSemantics => 'Close what\'s new';

  @override
  String get whatsNewRateSemantics => 'Rate the app on the store';

  @override
  String get whatsNewPlaySemantics => 'Open the guessing game';

  @override
  String get whatsNewDonateSemantics =>
      'Support PokeData with a voluntary donation';

  @override
  String get whatsNewHistoryTitle => 'Version history';

  @override
  String get whatsNewLatestBadge => 'Latest';

  @override
  String get whatsNewCloseButton => 'Close';

  @override
  String get whatsNewEmptyFallback => 'No version history available.';

  @override
  String get profileAccountTitle => 'My account';

  @override
  String get profileAccountManageHint =>
      'Manage details, password, and sign out';

  @override
  String get profileVersionSemantics => 'View app version history';

  @override
  String get pokemonOfTheDayBadge => 'Pokémon of the day';

  @override
  String get surpriseMeButton => 'Surprise me';

  @override
  String pokemonOfTheDayOpenSemantics(String name) {
    return 'Open Pokémon of the day, $name';
  }

  @override
  String get surpriseMeSemantics => 'Open a random Pokémon';

  @override
  String get surpriseMeFilteredButton => 'Random from filter';

  @override
  String get surpriseMeFilteredSemantics =>
      'Open a random Pokémon from the active filters';

  @override
  String get pokemonShareButtonSemantics => 'Share Pokémon';

  @override
  String get pokemonShareSheetTitle => 'Share Pokémon';

  @override
  String get pokemonShareCardAction => 'Share card';

  @override
  String get pokemonShareLinkAction => 'Share link';

  @override
  String get pokemonShareDownloadAction => 'Download card (PNG)';

  @override
  String get pokemonShareCardDownloaded => 'Card downloaded!';

  @override
  String get pokemonShareCopyLinkAction => 'Copy link';

  @override
  String get pokemonShareLinkCopied => 'Link copied!';

  @override
  String get pokemonShareError => 'Could not share right now. Try again.';

  @override
  String pokemonShareMessage(String name, String number, String url) {
    return 'Check out $name ($number) on PokeData! $url';
  }

  @override
  String get pokemonShareStatHp => 'HP';

  @override
  String get pokemonShareStatAtk => 'ATK';

  @override
  String get pokemonShareStatDef => 'DEF';

  @override
  String get pokemonShareStatSpAtk => 'SpA';

  @override
  String get pokemonShareStatSpDef => 'SpD';

  @override
  String get pokemonShareStatSpeed => 'Spe';

  @override
  String get pokemonShareStatTotal => 'Total';

  @override
  String get pokemonShareBranding => 'PokeData · pokedata.kaique.site';

  @override
  String get webInstallBannerAndroidTitle => 'Get PokeData on Google Play';

  @override
  String get webInstallBannerAndroidSubtitle =>
      'Install the official app for quick access and the full experience.';

  @override
  String get webInstallBannerAndroidCta => 'Install';

  @override
  String get webInstallBannerIosTitle => 'Add PokeData to Home Screen';

  @override
  String get webInstallBannerIosSubtitle =>
      'Launch it like an app right from your iPhone or iPad home screen.';

  @override
  String get webInstallBannerIosCta => 'How to install';

  @override
  String get webInstallBannerDismissSemantics => 'Dismiss install banner';

  @override
  String get iosPwaInstallSheetTitle => 'Install on iPhone or iPad';

  @override
  String get iosPwaInstallSheetSubtitle =>
      'Follow these steps in Safari (or your browser\'s Share menu) to add PokeData to your Home Screen.';

  @override
  String get iosPwaInstallStep1 =>
      'Tap the Share button in Safari or your browser toolbar.';

  @override
  String get iosPwaInstallStep2 =>
      'Scroll down and tap \"Add to Home Screen\".';

  @override
  String get iosPwaInstallStep3 => 'Tap \"Add\" in the top-right corner.';

  @override
  String get iosPwaInstallDoneButton => 'Got it';

  @override
  String get notificationsDailyGameLabel => 'Daily challenge & streak';

  @override
  String get notificationsDailyGameSubtitle =>
      'Daily reminder when you haven\'t played today.';

  @override
  String get notificationsDiscoveryLabel => 'Discovery & re-engagement';

  @override
  String get notificationsDiscoverySubtitle =>
      'Occasional prompts to explore the Pokédex, regions, and favorites.';

  @override
  String get notificationsSupportLabel => 'Support & review reminders';

  @override
  String get notificationsSupportSubtitle =>
      'Rare reminders to support the project or rate the app.';

  @override
  String notificationsQuietHoursNote(
    String startHour,
    String endHour,
    int cap,
  ) {
    return 'Quiet hours: $startHour:00–$endHour:00 · up to $cap/week';
  }

  @override
  String notificationsQuietHoursSplitNote(
    String startHour,
    String endHour,
    int cap,
  ) {
    return 'Quiet hours: $startHour:00–$endHour:00 · daily challenge 1/day + up to $cap/week for other tips';
  }

  @override
  String get notificationsDailyReminderTimeLabel => 'Daily reminder time';

  @override
  String get notificationsOpenSettingsButton => 'Open system settings';

  @override
  String get notificationsDailyOptInTitle => 'Keep your streak alive!';

  @override
  String get notificationsDailyOptInBody =>
      'Would you like a daily reminder so you never miss the Who\'s That Pokémon challenge?';

  @override
  String get notificationsDailyOptInEnable => 'Enable reminders';

  @override
  String get notificationsDailyOptInLater => 'Not now';

  @override
  String get notificationsWebUnsupportedMessage =>
      'Scheduled notifications aren\'t available in the browser. Use the Android app to receive them.';

  @override
  String get notificationsPermissionDeniedMessage =>
      'Notification permission is disabled in system settings. Enable it on your device to receive reminders.';

  @override
  String get notificationsChannelDailyGameName => 'Daily challenge';

  @override
  String get notificationsChannelDailyGameDesc =>
      'Reminders for the daily challenge and game streak.';

  @override
  String get notificationsChannelDiscoveryName => 'Discovery & re-engagement';

  @override
  String get notificationsChannelDiscoveryDesc =>
      'Occasional tips to explore the Pokédex and regions.';

  @override
  String get notificationsChannelSupportName => 'Support & reviews';

  @override
  String get notificationsChannelSupportDesc =>
      'Occasional reminders to support or rate PokeData.';

  @override
  String get notificationsDailyGameTitle => 'Who\'s that Pokémon today?';

  @override
  String get notificationsDailyGameBody =>
      'Your daily challenge is ready! Play now to keep your streak going.';

  @override
  String get notificationsReengagementTitle => 'New discoveries await you';

  @override
  String get notificationsReengagementBody =>
      'Jump back into PokeData to explore Pokémon, evolutions, and regions.';

  @override
  String get notificationsDiscoveryTitle => 'Explore something new in PokeData';

  @override
  String get notificationsDiscoveryBody =>
      'Discover a different Pokémon or revisit a favorite region today.';

  @override
  String get notificationsSupportTitle => 'Enjoying PokeData?';

  @override
  String get notificationsSupportBody =>
      'The app is free and ad-free. If you\'d like to support it, visit the About page.';

  @override
  String get notificationsReviewTitle => 'Rate PokeData';

  @override
  String get notificationsReviewBody =>
      'Your review helps more trainers discover the app!';

  @override
  String get pokemonDetailTypeEffectiveness => 'Type effectiveness';

  @override
  String get pokemonDetailEffectivenessQuadWeak => 'Super weak';

  @override
  String get pokemonDetailEffectivenessDoubleWeak => 'Weak';

  @override
  String get pokemonDetailEffectivenessHalfResist => 'Resistant';

  @override
  String get pokemonDetailEffectivenessQuarterResist => 'Very resistant';

  @override
  String get pokemonDetailEffectivenessImmune => 'Immune';

  @override
  String get pokemonStatsTotal => 'Total';

  @override
  String get pokemonStatsViewBars => 'Bars';

  @override
  String get pokemonStatsViewRadar => 'Radar';

  @override
  String get pokemonStatsLevelBase => 'Base';

  @override
  String get pokemonStatsLevel50 => 'Lv. 50';

  @override
  String get pokemonStatsLevel100 => 'Lv. 100';

  @override
  String get pokemonStatsAssumptions =>
      'Min: 0 IV, 0 EV · Max: 31 IV, 252 EV · Neutral nature';

  @override
  String get evolutionTriggerFriendship => 'Friendship';

  @override
  String get evolutionTriggerAffection => 'Affection';

  @override
  String evolutionTriggerBeauty(Object value) {
    return 'Beauty $value+';
  }

  @override
  String evolutionTriggerKnowsMove(Object move) {
    return 'Knows $move';
  }

  @override
  String evolutionTriggerKnowsMoveType(Object type) {
    return 'Knows $type move';
  }

  @override
  String evolutionTriggerTradeFor(Object species) {
    return 'Trade for $species';
  }

  @override
  String evolutionTriggerNearLocation(Object location) {
    return 'Near $location';
  }

  @override
  String get evolutionTriggerRain => 'Rain';

  @override
  String get evolutionTriggerTurnUpsideDown => 'Turn device upside down';

  @override
  String get evolutionTriggerFemale => 'Female';

  @override
  String get evolutionTriggerMale => 'Male';

  @override
  String get evolutionTriggerAtkGtDef => 'Atk > Def';

  @override
  String get evolutionTriggerAtkEqDef => 'Atk = Def';

  @override
  String get evolutionTriggerAtkLtDef => 'Atk < Def';

  @override
  String evolutionTriggerPartySpecies(Object species) {
    return 'Party has $species';
  }

  @override
  String evolutionTriggerPartyType(Object type) {
    return 'Party has $type type';
  }

  @override
  String get evolutionTriggerAtDusk => 'At dusk';

  @override
  String get movesetTitle => 'Moveset';

  @override
  String get movesetFilterAll => 'All';

  @override
  String get movesetFilterLevel => 'Level';

  @override
  String get movesetFilterMachine => 'TM/HM';

  @override
  String get movesetFilterEgg => 'Egg';

  @override
  String get movesetFilterTutor => 'Tutor';

  @override
  String get movesetFilterOther => 'Other';

  @override
  String get movesetBadgeLevelPrefix => 'Lv.';

  @override
  String get movesetBadgeMachine => 'TM';

  @override
  String get movesetBadgeEgg => 'Egg';

  @override
  String get movesetBadgeTutor => 'Tutor';

  @override
  String get movesetBadgeOther => 'Other';

  @override
  String get movesetStatPower => 'Pow';

  @override
  String get movesetStatAccuracy => 'Acc';

  @override
  String get movesetStatPp => 'PP';

  @override
  String get movesetDamagePhysical => 'Physical';

  @override
  String get movesetDamageSpecial => 'Special';

  @override
  String get movesetDamageStatus => 'Status';

  @override
  String movesetShowAll(int count) {
    return 'Show all $count moves';
  }

  @override
  String get movesetShowLess => 'Show fewer';

  @override
  String get abilityEffectTitle => 'Effect';

  @override
  String get abilityHiddenBadge => 'Hidden';

  @override
  String abilityPokemonCount(int count) {
    return '$count Pokémon';
  }

  @override
  String get abilityLoadMore => 'Load more';

  @override
  String get abilityEmptyPokemonList => 'No Pokémon found for this ability.';

  @override
  String get abilityShowMore => 'Show more';

  @override
  String get abilityShowLess => 'Show less';

  @override
  String get errorLoadMove => 'Could not load move details.';

  @override
  String get filterEggGroupTitle => 'Egg group';

  @override
  String get filterAbilityTitle => 'Ability';

  @override
  String get filterAbilitySearchHint => 'Search ability...';

  @override
  String get filterAbilityEmpty => 'No abilities found';

  @override
  String get filterAbilityAny => 'Any ability';

  @override
  String get filterSpecialCategoryTitle => 'Category';

  @override
  String get filterCategoryLegendary => 'Legendary';

  @override
  String get filterCategoryMythical => 'Mythical';

  @override
  String get filterCategoryUltraBeast => 'Ultra Beast';

  @override
  String get sortBstDesc => 'Highest BST';

  @override
  String get sortBstAsc => 'Lowest BST';

  @override
  String get sortHpDesc => 'Highest HP';

  @override
  String get sortAttackDesc => 'Highest Attack';

  @override
  String get sortDefenseDesc => 'Highest Defense';

  @override
  String get sortSpAtkDesc => 'Highest Sp. Atk';

  @override
  String get sortSpDefDesc => 'Highest Sp. Def';

  @override
  String get sortSpeedDesc => 'Highest Speed';

  @override
  String get filterTypesUpToTwoHint => 'Select up to 2 types';

  @override
  String get offlinePackTitle => 'Offline Pokédex';

  @override
  String get offlinePackStatusReady => 'Ready offline';

  @override
  String get offlinePackStatusPaused => 'Paused';

  @override
  String get offlinePackStatusDownloading => 'Downloading…';

  @override
  String get offlinePackStatusError => 'Error';

  @override
  String offlinePackCoverage(int cached, int total, int percent) {
    return '$cached / $total · $percent%';
  }

  @override
  String get offlinePackIncludeDetailsLabel =>
      'Also download full details (slower)';

  @override
  String get offlinePackDownloadLabel => 'Download';

  @override
  String get offlinePackResumeLabel => 'Resume';

  @override
  String get offlinePackPauseLabel => 'Pause';

  @override
  String get offlinePackRetryLabel => 'Retry';

  @override
  String get offlinePackClearLabel => 'Clear pack';

  @override
  String get offlinePackBannerPrompt => 'Download Pokédex for offline use';

  @override
  String offlinePackBannerDownloading(int percent) {
    return 'Downloading offline pack… $percent%';
  }

  @override
  String get offlinePackBannerDismissSemantics =>
      'Dismiss offline download banner';

  @override
  String get referenceDexMovesTitle => 'Moves';

  @override
  String get referenceDexItemsTitle => 'Items';

  @override
  String get referenceDexAbilitiesTitle => 'Abilities';

  @override
  String get referenceDexSearchMovesHint => 'Search moves...';

  @override
  String get referenceDexSearchItemsHint => 'Search items...';

  @override
  String get referenceDexSearchAbilitiesHint => 'Search abilities...';

  @override
  String get referenceDexEmptySearchMessage => 'No results match your search.';

  @override
  String get referenceDexEmptyListMessage => 'No entries found.';

  @override
  String get referenceDexEffectTitle => 'Effect';

  @override
  String get referenceDexPowerLabel => 'Power';

  @override
  String get referenceDexAccuracyLabel => 'Accuracy';

  @override
  String get referenceDexPpLabel => 'PP';

  @override
  String get referenceDexPriorityLabel => 'Priority';

  @override
  String get referenceDexPhysicalLabel => 'Physical';

  @override
  String get referenceDexSpecialLabel => 'Special';

  @override
  String get referenceDexStatusLabel => 'Status';

  @override
  String get referenceDexLearnedByTitle => 'Learned by';

  @override
  String get referenceDexHeldByTitle => 'Held by';

  @override
  String get referenceDexCostLabel => 'Cost';

  @override
  String get referenceDexCategoryLabel => 'Category';

  @override
  String get referenceDexFreeLabel => 'Free';

  @override
  String get referenceDexNoPokemonMessage => 'No Pokémon found.';

  @override
  String get referenceDexShowMoreLabel => 'Show more';

  @override
  String get referenceDexShowLessLabel => 'Show less';

  @override
  String get eggGroupMonster => 'Monster';

  @override
  String get eggGroupWater1 => 'Water 1';

  @override
  String get eggGroupBug => 'Bug';

  @override
  String get eggGroupFlying => 'Flying';

  @override
  String get eggGroupGround => 'Field';

  @override
  String get eggGroupFairy => 'Fairy';

  @override
  String get eggGroupPlant => 'Grass';

  @override
  String get eggGroupHumanshape => 'Human-Like';

  @override
  String get eggGroupWater3 => 'Water 3';

  @override
  String get eggGroupMineral => 'Mineral';

  @override
  String get eggGroupIndeterminate => 'Amorphous';

  @override
  String get eggGroupWater2 => 'Water 2';

  @override
  String get eggGroupDitto => 'Ditto';

  @override
  String get eggGroupDragon => 'Dragon';

  @override
  String get eggGroupNoEggs => 'No Eggs Discovered';

  @override
  String get pokemonStatsLevelMode => 'By level';

  @override
  String get pokemonStatsLevelPrefix => 'Lv.';

  @override
  String get pokemonStatsAssumptionsTitle => 'Calculation parameters';

  @override
  String get pokemonStatsAssumptionsMin => 'Min: 0 IV · 0 EV';

  @override
  String get pokemonStatsAssumptionsMax => 'Max: 31 IV · 252 EV';

  @override
  String get pokemonStatsAssumptionsNature => 'Neutral nature (1.0×)';

  @override
  String get movesetSearchHint => 'Search move...';

  @override
  String get movesetSearchEmpty => 'No moves match your search.';

  @override
  String get movesetSortByLevel => 'Level · A–Z';

  @override
  String get movesetSortAlpha => 'A–Z';

  @override
  String get detailAbilitiesTitle => 'Abilities';

  @override
  String get searchScopeTitle => 'Search by...';

  @override
  String get searchScopePokemon => 'Pokémon';

  @override
  String get searchScopePokemonSubtitle => 'Search by name or Pokédex number';

  @override
  String get searchScopeMovesSubtitle => 'Power, accuracy, type, and learners';

  @override
  String get searchScopeItemsSubtitle => 'Effect, cost, and wild holders';

  @override
  String get searchScopeAbilitiesSubtitle =>
      'Effect and Pokémon with each ability';

  @override
  String get filterSortPrefix => 'Sort:';

  @override
  String get filterCategoryChipLabel => 'Category';

  @override
  String get notificationsOptInTitle => 'Turn on notifications?';

  @override
  String get notificationsOptInBody =>
      'Get friendly reminders for the daily challenge, featured Pokémon, and app updates. No spam.';

  @override
  String get notificationsOptInEnable => 'Enable notifications';

  @override
  String get notificationsOptInLater => 'Not now';

  @override
  String get filterMoveTitle => 'Move';

  @override
  String get filterMoveSearchHint => 'Search move...';

  @override
  String get filterMoveEmpty => 'No moves found';

  @override
  String get filterMoveAny => 'Any move';

  @override
  String get filterItemTitle => 'Item';

  @override
  String get filterItemSearchHint => 'Search item...';

  @override
  String get filterItemEmpty => 'No items found';

  @override
  String get filterItemAny => 'Any item';

  @override
  String get movesetFilterZMove => 'Z-Move';

  @override
  String get movesetFilterGMax => 'G-Max';

  @override
  String get movesetBadgeZMove => 'Z-Move';

  @override
  String get movesetBadgeGMax => 'G-Max';

  @override
  String get movesDexCategoryAll => 'All';

  @override
  String get movesDexCategoryZMoves => 'Z-Moves';

  @override
  String get movesDexCategoryGMax => 'G-Max';

  @override
  String get movesDexCategoryMax => 'Max';
}
