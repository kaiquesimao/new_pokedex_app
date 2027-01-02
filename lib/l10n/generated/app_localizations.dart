import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// Bottom nav: Pokédex tab
  ///
  /// In en, this message translates to:
  /// **'PokeData'**
  String get navPokedex;

  /// No description provided for @navRegions.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get navRegions;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// Bottom nav: Settings tab
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get navGame;

  /// Help FAQ: changing app language
  ///
  /// In en, this message translates to:
  /// **'How do I change the language?'**
  String get profileHelpLanguageQuestion;

  /// Help FAQ: single app language toggle in profile
  ///
  /// In en, this message translates to:
  /// **'In Settings → Language, tap \"App language\" to switch between Portuguese and English.'**
  String get profileHelpLanguageAnswer;

  /// No description provided for @typeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get typeNormal;

  /// No description provided for @typeFire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get typeFire;

  /// No description provided for @typeWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get typeWater;

  /// No description provided for @typeElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get typeElectric;

  /// No description provided for @typeGrass.
  ///
  /// In en, this message translates to:
  /// **'Grass'**
  String get typeGrass;

  /// No description provided for @typeIce.
  ///
  /// In en, this message translates to:
  /// **'Ice'**
  String get typeIce;

  /// No description provided for @typeFighting.
  ///
  /// In en, this message translates to:
  /// **'Fighting'**
  String get typeFighting;

  /// No description provided for @typePoison.
  ///
  /// In en, this message translates to:
  /// **'Poison'**
  String get typePoison;

  /// No description provided for @typeGround.
  ///
  /// In en, this message translates to:
  /// **'Ground'**
  String get typeGround;

  /// No description provided for @typeFlying.
  ///
  /// In en, this message translates to:
  /// **'Flying'**
  String get typeFlying;

  /// No description provided for @typePsychic.
  ///
  /// In en, this message translates to:
  /// **'Psychic'**
  String get typePsychic;

  /// No description provided for @typeBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get typeBug;

  /// No description provided for @typeRock.
  ///
  /// In en, this message translates to:
  /// **'Rock'**
  String get typeRock;

  /// No description provided for @typeGhost.
  ///
  /// In en, this message translates to:
  /// **'Ghost'**
  String get typeGhost;

  /// No description provided for @typeDragon.
  ///
  /// In en, this message translates to:
  /// **'Dragon'**
  String get typeDragon;

  /// No description provided for @typeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get typeDark;

  /// No description provided for @typeSteel.
  ///
  /// In en, this message translates to:
  /// **'Steel'**
  String get typeSteel;

  /// No description provided for @typeFairy.
  ///
  /// In en, this message translates to:
  /// **'Fairy'**
  String get typeFairy;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing Pokémon saved on this device.'**
  String get offlineBannerMessage;

  /// No description provided for @offlineEmptyTitleConnectivity.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get offlineEmptyTitleConnectivity;

  /// No description provided for @offlineEmptyTitleError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get offlineEmptyTitleError;

  /// No description provided for @offlineRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get offlineRetryButton;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Pokémon...'**
  String get searchHint;

  /// No description provided for @otpCodeSemanticsPrefix.
  ///
  /// In en, this message translates to:
  /// **'Verification code of '**
  String get otpCodeSemanticsPrefix;

  /// No description provided for @otpCodeSemanticsSuffix.
  ///
  /// In en, this message translates to:
  /// **' digits'**
  String get otpCodeSemanticsSuffix;

  /// No description provided for @otpResendSemantics.
  ///
  /// In en, this message translates to:
  /// **'Resend verification code'**
  String get otpResendSemantics;

  /// No description provided for @otpResendButton.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get otpResendButton;

  /// Auth error: invalid email
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get authInvalidEmail;

  /// Auth error: user disabled
  ///
  /// In en, this message translates to:
  /// **'Account disabled'**
  String get authUserDisabled;

  /// Auth error: user not found during sign in
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find an account with this email. Create one to continue.'**
  String get authUserNotFoundSignIn;

  /// Auth error: generic user not found
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get authUserNotFound;

  /// Auth error: wrong password hint
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Try again or use \"Forgot password\".'**
  String get authWrongPassword;

  /// Auth error: email already in use (generic)
  ///
  /// In en, this message translates to:
  /// **'This email is already in use.'**
  String get authEmailAlreadyInUse;

  /// Auth error: email already in use with google hint
  ///
  /// In en, this message translates to:
  /// **'This email is already in use with Google. Use \"I already have an account\" and sign in with Google.'**
  String get authEmailAlreadyInUseGoogle;

  /// Auth error: email already in use with apple hint
  ///
  /// In en, this message translates to:
  /// **'This email is already in use with Apple. Use \"I already have an account\" and sign in with Apple.'**
  String get authEmailAlreadyInUseApple;

  /// Auth error: weak password hint
  ///
  /// In en, this message translates to:
  /// **'Use between 6 and 4096 characters.'**
  String get authWeakPassword;

  /// Auth error: too many requests
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later'**
  String get authTooManyRequests;

  /// Auth error: network request failed
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet'**
  String get authNetworkRequestFailed;

  /// Auth error: requires recent login
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue'**
  String get authRequiresRecentLogin;

  /// Auth error: invalid credential email sign-in
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password. If you don\'t have an account yet, tap \"Create account\".'**
  String get authInvalidCredentialEmailSignIn;

  /// Auth error: invalid credential oauth hint
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. If the problem continues, check SHA-1/SHA-256 in Firebase and download google-services.json again.'**
  String get authInvalidCredentialOauth;

  /// Auth error: account exists with different credential
  ///
  /// In en, this message translates to:
  /// **'This email is already registered with another sign-in method. Use Google, Apple or the original method.'**
  String get authAccountExistsWithDifferentCredential;

  /// Auth error: operation not allowed
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not enabled in Firebase'**
  String get authOperationNotAllowed;

  /// Auth error: generic fallback
  ///
  /// In en, this message translates to:
  /// **'Authentication error'**
  String get authGenericError;

  /// App bar title: create account
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccountTitle;

  /// Form field label: email
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// Form field label: password
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Form field label: name
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get authNameLabel;

  /// Register step headline: email
  ///
  /// In en, this message translates to:
  /// **'What\'s your email?'**
  String get authRegisterHeadlineEmail;

  /// Register step headline: password
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get authRegisterHeadlinePassword;

  /// Register step headline: name
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get authRegisterHeadlineName;

  /// Register subtitle: email
  ///
  /// In en, this message translates to:
  /// **'Use a valid email address.'**
  String get authRegisterSubtitleEmail;

  /// Register subtitle: name
  ///
  /// In en, this message translates to:
  /// **'This name will appear in your trainer profile.'**
  String get authRegisterSubtitleName;

  /// Primary button: continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authContinueButton;

  /// Loading: finalizing registration
  ///
  /// In en, this message translates to:
  /// **'Finalizing registration...'**
  String get authLoadingFinalizingRegistration;

  /// Loading: generic wait
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get authLoadingWait;

  /// Verify email app bar title
  ///
  /// In en, this message translates to:
  /// **'Confirm email'**
  String get authVerifyEmailTitle;

  /// Verify email headline
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get authVerifyEmailHeadline;

  /// Verify email message when link sent
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to {email}. Open the email, confirm the link and come back to continue.'**
  String authVerifyEmailLinkSent(Object email);

  /// Verify email message when code sent
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}.'**
  String authVerifyEmailCodeSent(Object email);

  /// Button: already confirmed in email
  ///
  /// In en, this message translates to:
  /// **'I already confirmed in my email'**
  String get authVerifyEmailAlreadyConfirmedButton;

  /// Button: resend email
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get authVerifyEmailResendEmail;

  /// Notice: verification email re-sent
  ///
  /// In en, this message translates to:
  /// **'A new email was sent.'**
  String get authVerifyEmailResentEmail;

  /// Notice: verification code re-sent
  ///
  /// In en, this message translates to:
  /// **'A new code was sent.'**
  String get authVerifyEmailResentCode;

  /// Loading: creating account
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get authVerifyEmailCreatingAccount;

  /// Loading: verifying
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get authVerifyEmailVerifying;

  /// Snack bar: code resent
  ///
  /// In en, this message translates to:
  /// **'Code resent.'**
  String get authForgotCodeResentSnackbar;

  /// App bar title: password reset success
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get authForgotAppBarSuccess;

  /// App bar title: email sent
  ///
  /// In en, this message translates to:
  /// **'Email sent'**
  String get authForgotAppBarEmailSent;

  /// App bar title: recover password
  ///
  /// In en, this message translates to:
  /// **'Recover password'**
  String get authForgotAppBarDefault;

  /// Forgot password headline: email
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgotHeadlineEmail;

  /// Forgot password headline: otp
  ///
  /// In en, this message translates to:
  /// **'Confirm the code'**
  String get authForgotHeadlineOtp;

  /// Forgot password headline: new password
  ///
  /// In en, this message translates to:
  /// **'Create a new password'**
  String get authForgotHeadlineNewPassword;

  /// Forgot password subtitle: email
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a verification code.'**
  String get authForgotSubtitleEmail;

  /// Forgot password subtitle: otp
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {email}.'**
  String authForgotSubtitleOtp(Object email);

  /// Label: new password
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authForgotNewPasswordLabel;

  /// Label: confirm new password
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get authForgotConfirmNewPasswordLabel;

  /// Primary button: send code
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get authForgotPrimaryButtonEmail;

  /// Primary button: save new password
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get authForgotPrimaryButtonNewPassword;

  /// Generic processing label
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get authProcessing;

  /// App bar title: sign in
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLoginTitle;

  /// Login headline
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email'**
  String get authLoginHeadline;

  /// Login instructions paragraph
  ///
  /// In en, this message translates to:
  /// **'Use the email and password registered in the app. Accounts created with Google or Apple must sign in via those buttons.'**
  String get authLoginInstructions;

  /// Short text: forgot password
  ///
  /// In en, this message translates to:
  /// **'Forgot my password'**
  String get authForgotPasswordText;

  /// Login button label
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLoginButtonLabel;

  /// Loading: signing in
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get authLoadingSigningIn;

  /// Welcome page: skip explore button
  ///
  /// In en, this message translates to:
  /// **'Explore without account'**
  String get authWelcomeSkipButton;

  /// Welcome headline question
  ///
  /// In en, this message translates to:
  /// **'Ready for this adventure?'**
  String get authWelcomeQuestion;

  /// Welcome subtitle
  ///
  /// In en, this message translates to:
  /// **'Just create an account and start exploring the world of Pokémon today!'**
  String get authWelcomeSubtitle;

  /// Welcome create account button
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authWelcomeCreateAccount;

  /// Welcome have account link
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get authWelcomeHaveAccount;

  /// Fallback trainer display name
  ///
  /// In en, this message translates to:
  /// **'Trainer'**
  String get authDefaultTrainerName;

  /// Welcome back message
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String authLoginSuccessWelcomeBack(Object name);

  /// Login success subtext
  ///
  /// In en, this message translates to:
  /// **'We hope you had a long journey since the last time you visited us.'**
  String get authLoginSuccessMessage;

  /// Button: continue after login success
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authLoginSuccessContinue;

  /// Semantics: sign in to save favorites
  ///
  /// In en, this message translates to:
  /// **'Sign in to save favorites'**
  String get authLoginRequiredSemanticsLabel;

  /// Title: sign in to save favorites
  ///
  /// In en, this message translates to:
  /// **'Sign in to save favorites'**
  String get authLoginRequiredTitle;

  /// Description: login required to save favorites
  ///
  /// In en, this message translates to:
  /// **'Create an account or sign in to sync your favorite Pokémon.'**
  String get authLoginRequiredDescription;

  /// Login required: sign in button
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLoginRequiredSignIn;

  /// Login required: create account button
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authLoginRequiredCreateAccount;

  /// Legal acceptance required message
  ///
  /// In en, this message translates to:
  /// **'Accept Terms of Use and Privacy Policy to continue.'**
  String get authLegalAcceptTerms;

  /// Spam reminder appended to verification messages
  ///
  /// In en, this message translates to:
  /// **'If you don\'t find it, check your spam or junk folder as well.'**
  String get authSpamReminder;

  /// Unverified email message
  ///
  /// In en, this message translates to:
  /// **'Email not yet verified. Open the sent link and try again. If you don\'t find it, check your spam or junk folder as well.'**
  String get authUnverifiedFirebase;

  /// Service unavailable message
  ///
  /// In en, this message translates to:
  /// **'Service unavailable. Try again later.'**
  String get authServiceUnavailable;

  /// Invalid session message
  ///
  /// In en, this message translates to:
  /// **'Invalid session'**
  String get authInvalidSession;

  /// Validation: fill email and password
  ///
  /// In en, this message translates to:
  /// **'Fill email and password'**
  String get authFillEmailAndPassword;

  /// Validation: fill all fields
  ///
  /// In en, this message translates to:
  /// **'Fill all fields'**
  String get authFillAllFields;

  /// Requires sign in to change password
  ///
  /// In en, this message translates to:
  /// **'Sign in to change the password'**
  String get authSignInToChangePassword;

  /// Requires sign in to continue
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get authSignInToContinue;

  /// Google sign-in unavailable message
  ///
  /// In en, this message translates to:
  /// **'Google sign-in unavailable'**
  String get authLoginWithGoogleUnavailable;

  /// Shown when COOP/COEP blocks Firebase Auth under Wasm
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In needs Wasm without cross-origin isolation. Use --wasm --no-cross-origin-isolation (see launch config Chrome Wasm).'**
  String get authGoogleSignInNeedsWasmWithoutIsolation;

  /// Prompt to use Google button
  ///
  /// In en, this message translates to:
  /// **'Use the Google button to sign in'**
  String get authUseGoogleButton;

  /// Apple sign-in unavailable message
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in unavailable'**
  String get authLoginWithAppleUnavailable;

  /// Apple sign-in iOS only message
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in available on iOS only'**
  String get authLoginWithAppleOnlyOnIOS;

  /// Invalid code message
  ///
  /// In en, this message translates to:
  /// **'Invalid code. Try again.'**
  String get authInvalidCodeTryAgain;

  /// Passwords do not match error
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsDoNotMatch;

  /// Prompt to enter current password
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get authEnterYourCurrentPassword;

  /// Prompt to enter your name
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get authEnterYourName;

  /// No description provided for @authDisplayNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name too long (max. {maxLength} characters).'**
  String authDisplayNameTooLong(int maxLength);

  /// Current password incorrect error
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect'**
  String get authCurrentPasswordIncorrect;

  /// Instruction to create account before verifying email
  ///
  /// In en, this message translates to:
  /// **'Create an account before verifying the email'**
  String get authCreateAccountBeforeVerifying;

  /// Instruction to use email link to reset password
  ///
  /// In en, this message translates to:
  /// **'Use the link sent by email to reset your password'**
  String get authUseLinkToResetPassword;

  /// Validation: new email must differ
  ///
  /// In en, this message translates to:
  /// **'The new email must be different from the current one'**
  String get authNewEmailDifferentFromCurrent;

  /// Verify email screen title for password reset
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authForgotVerifyEmailTitle;

  /// Message: verification link sent for password reset
  ///
  /// In en, this message translates to:
  /// **'We sent a link to reset your password to {email}.'**
  String authForgotVerifyEmailSent(Object email);

  /// Button: back to login
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get authBackToLogin;

  /// Forgot password success title
  ///
  /// In en, this message translates to:
  /// **'Password reset successful!'**
  String get authForgotSuccessTitle;

  /// Forgot password success subtitle
  ///
  /// In en, this message translates to:
  /// **'Use your new password to sign in to PokeData.'**
  String get authForgotSuccessSubtitle;

  /// Register page headline
  ///
  /// In en, this message translates to:
  /// **'Almost ready to explore this world!'**
  String get authRegisterWelcomeHeadline;

  /// Register page subtitle
  ///
  /// In en, this message translates to:
  /// **'How would you like to connect?'**
  String get authRegisterSubtitle;

  /// No description provided for @profileLogoutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileLogoutButton;

  /// Profile: logged in as
  ///
  /// In en, this message translates to:
  /// **'You are signed in as {name}.'**
  String profileLoggedInAs(Object name);

  /// No description provided for @profileNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotificationsTitle;

  /// No description provided for @profileNotifyNewPokemon.
  ///
  /// In en, this message translates to:
  /// **'New Pokémon'**
  String get profileNotifyNewPokemon;

  /// No description provided for @profileNotifyAppUpdates.
  ///
  /// In en, this message translates to:
  /// **'App updates'**
  String get profileNotifyAppUpdates;

  /// No description provided for @profilePublicProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Show my trainer name on the leaderboard'**
  String get profilePublicProfileLabel;

  /// No description provided for @profileLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguageTitle;

  /// No description provided for @profileAppLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get profileAppLanguageLabel;

  /// No description provided for @profileGeneralTitle.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get profileGeneralTitle;

  /// No description provided for @profileVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get profileVersionLabel;

  /// No description provided for @profileTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get profileTermsLabel;

  /// No description provided for @profilePrivacyLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get profilePrivacyLabel;

  /// No description provided for @profileAccountDeletionLabel.
  ///
  /// In en, this message translates to:
  /// **'Account and data deletion'**
  String get profileAccountDeletionLabel;

  /// No description provided for @profileHelpLabel.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get profileHelpLabel;

  /// No description provided for @profileAboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profileAboutLabel;

  /// Profile/About: open voluntary donation page (Ko-fi)
  ///
  /// In en, this message translates to:
  /// **'Support the project'**
  String get profileSupportLabel;

  /// SnackBar when url_launcher fails to open the donation link
  ///
  /// In en, this message translates to:
  /// **'Could not open the donation page. Try again later.'**
  String get profileSupportError;

  /// No description provided for @profileRateAppLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get profileRateAppLabel;

  /// No description provided for @profileRateAppError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the store listing. Try again later.'**
  String get profileRateAppError;

  /// SnackBar after a flexible Play in-app update finishes downloading
  ///
  /// In en, this message translates to:
  /// **'Update downloaded. Restart to install.'**
  String get appUpdateReadyMessage;

  /// SnackBar action that applies a downloaded flexible update
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get appUpdateRestartAction;

  /// No description provided for @profileActionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Action completed'**
  String get profileActionSuccess;

  /// Evolution trigger: level
  ///
  /// In en, this message translates to:
  /// **'Level {minLevel}'**
  String evolutionTriggerLevel(Object minLevel);

  /// No description provided for @evolutionTriggerTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get evolutionTriggerTrade;

  /// No description provided for @evolutionTriggerUseItem.
  ///
  /// In en, this message translates to:
  /// **'Use item'**
  String get evolutionTriggerUseItem;

  /// No description provided for @evolutionTriggerLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get evolutionTriggerLevelUp;

  /// No description provided for @evolutionTriggerOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get evolutionTriggerOther;

  /// No description provided for @evolutionTriggerDuringDay.
  ///
  /// In en, this message translates to:
  /// **'During the day'**
  String get evolutionTriggerDuringDay;

  /// No description provided for @evolutionTriggerAtNight.
  ///
  /// In en, this message translates to:
  /// **'At night'**
  String get evolutionTriggerAtNight;

  /// Evolution trigger: holding item
  ///
  /// In en, this message translates to:
  /// **'Holding {heldItem}'**
  String evolutionTriggerHoldingItem(Object heldItem);

  /// No description provided for @statHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get statHp;

  /// No description provided for @statAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get statAttack;

  /// No description provided for @statDefense.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get statDefense;

  /// No description provided for @statSpecialAttack.
  ///
  /// In en, this message translates to:
  /// **'Sp. Atk'**
  String get statSpecialAttack;

  /// No description provided for @statSpecialDefense.
  ///
  /// In en, this message translates to:
  /// **'Sp. Def'**
  String get statSpecialDefense;

  /// No description provided for @statSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get statSpeed;

  /// No description provided for @abilityHiddenSuffix.
  ///
  /// In en, this message translates to:
  /// **' (hidden)'**
  String get abilityHiddenSuffix;

  /// No description provided for @genderNone.
  ///
  /// In en, this message translates to:
  /// **'Genderless'**
  String get genderNone;

  /// No description provided for @genderMaleOnly.
  ///
  /// In en, this message translates to:
  /// **'Male only'**
  String get genderMaleOnly;

  /// No description provided for @genderFemaleOnly.
  ///
  /// In en, this message translates to:
  /// **'Female only'**
  String get genderFemaleOnly;

  /// Gender ratio female percent
  ///
  /// In en, this message translates to:
  /// **'{percent}% female'**
  String genderFemalePercent(String percent);

  /// No description provided for @hatchNever.
  ///
  /// In en, this message translates to:
  /// **'Does not hatch from egg'**
  String get hatchNever;

  /// Egg hatch steps
  ///
  /// In en, this message translates to:
  /// **'{steps} steps'**
  String hatchSteps(String steps);

  /// No description provided for @filterTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterTypeLabel;

  /// No description provided for @filterClearButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get filterClearButton;

  /// No description provided for @filterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get filterAllTypes;

  /// No description provided for @filterGenerationLabel.
  ///
  /// In en, this message translates to:
  /// **'Generation'**
  String get filterGenerationLabel;

  /// No description provided for @filterAdvancedLabel.
  ///
  /// In en, this message translates to:
  /// **'Advanced filters'**
  String get filterAdvancedLabel;

  /// No description provided for @filterTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Types'**
  String get filterTypesTitle;

  /// No description provided for @filterTypeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Pokémon type filter'**
  String get filterTypeSemantics;

  /// No description provided for @filterAdvancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced filters'**
  String get filterAdvancedTitle;

  /// No description provided for @filterWeaknessTitle.
  ///
  /// In en, this message translates to:
  /// **'Weakness'**
  String get filterWeaknessTitle;

  /// No description provided for @filterHeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get filterHeightTitle;

  /// No description provided for @filterWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get filterWeightTitle;

  /// No description provided for @filterFormsLabel.
  ///
  /// In en, this message translates to:
  /// **'Forms'**
  String get filterFormsLabel;

  /// No description provided for @filterFormsTitle.
  ///
  /// In en, this message translates to:
  /// **'Forms'**
  String get filterFormsTitle;

  /// No description provided for @filterFormsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Pokémon form category filter'**
  String get filterFormsSemantics;

  /// No description provided for @filterFormMega.
  ///
  /// In en, this message translates to:
  /// **'Mega'**
  String get filterFormMega;

  /// No description provided for @filterFormGigantamax.
  ///
  /// In en, this message translates to:
  /// **'Gigantamax'**
  String get filterFormGigantamax;

  /// No description provided for @filterFormRegional.
  ///
  /// In en, this message translates to:
  /// **'Regional'**
  String get filterFormRegional;

  /// No description provided for @filterFormOtherSpecial.
  ///
  /// In en, this message translates to:
  /// **'Other specials'**
  String get filterFormOtherSpecial;

  /// No description provided for @filterShowShinyLabel.
  ///
  /// In en, this message translates to:
  /// **'Show shiny in list'**
  String get filterShowShinyLabel;

  /// No description provided for @filterSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get filterSortTitle;

  /// No description provided for @filterSortSemantics.
  ///
  /// In en, this message translates to:
  /// **'Pokémon list sort order'**
  String get filterSortSemantics;

  /// No description provided for @filterNoPokemonFound.
  ///
  /// In en, this message translates to:
  /// **'No Pokémon found'**
  String get filterNoPokemonFound;

  /// Home section title for recently viewed Pokémon
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentPokemonTitle;

  /// Action that clears the recently viewed Pokémon history
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get recentPokemonClear;

  /// Semantics label for a recently viewed Pokémon chip
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String recentPokemonOpenSemantics(String name);

  /// No description provided for @sortNumberAsc.
  ///
  /// In en, this message translates to:
  /// **'Lowest number'**
  String get sortNumberAsc;

  /// No description provided for @sortNumberDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest number'**
  String get sortNumberDesc;

  /// No description provided for @sortNameAsc.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get sortNameAsc;

  /// No description provided for @sortNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Z-A'**
  String get sortNameDesc;

  /// No description provided for @heightBucketSmall.
  ///
  /// In en, this message translates to:
  /// **'Short (< 1 m)'**
  String get heightBucketSmall;

  /// No description provided for @heightBucketMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium (1–2 m)'**
  String get heightBucketMedium;

  /// No description provided for @heightBucketLarge.
  ///
  /// In en, this message translates to:
  /// **'Tall (> 2 m)'**
  String get heightBucketLarge;

  /// No description provided for @weightBucketLight.
  ///
  /// In en, this message translates to:
  /// **'Light (< 10 kg)'**
  String get weightBucketLight;

  /// No description provided for @weightBucketMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium (10–100 kg)'**
  String get weightBucketMedium;

  /// No description provided for @weightBucketHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy (> 100 kg)'**
  String get weightBucketHeavy;

  /// No description provided for @generationPicker.
  ///
  /// In en, this message translates to:
  /// **'Generation {roman}'**
  String generationPicker(Object roman);

  /// No description provided for @generationFallback.
  ///
  /// In en, this message translates to:
  /// **'Generation {id}'**
  String generationFallback(int id);

  /// No description provided for @regionGenerationBadgeEn.
  ///
  /// In en, this message translates to:
  /// **'GEN {roman}'**
  String regionGenerationBadgeEn(Object roman);

  /// No description provided for @regionGenerationBadgePt.
  ///
  /// In en, this message translates to:
  /// **'{number}ª GENERATION'**
  String regionGenerationBadgePt(int number);

  /// No description provided for @favoritesGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'You need to sign in to do this.'**
  String get favoritesGuestTitle;

  /// No description provided for @favoritesGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To access this feature, sign in or create an account. Do it now!'**
  String get favoritesGuestSubtitle;

  /// No description provided for @favoritesGuestAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in or register'**
  String get favoritesGuestAction;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You have not favorited any Pokémon :('**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon on your favorite Pokémon and they will appear here.'**
  String get favoritesEmptySubtitle;

  /// No description provided for @favoritesRemovedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from favorites'**
  String favoritesRemovedSnackbar(Object name);

  /// No description provided for @pokemonDetailEvolutions.
  ///
  /// In en, this message translates to:
  /// **'Evolutions'**
  String get pokemonDetailEvolutions;

  /// No description provided for @pokemonDetailNoEvolution.
  ///
  /// In en, this message translates to:
  /// **'This Pokémon does not evolve.'**
  String get pokemonDetailNoEvolution;

  /// No description provided for @pokemonDetailStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get pokemonDetailStats;

  /// No description provided for @pokemonDetailWeaknesses.
  ///
  /// In en, this message translates to:
  /// **'Weaknesses'**
  String get pokemonDetailWeaknesses;

  /// No description provided for @detailWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get detailWeight;

  /// No description provided for @detailHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get detailHeight;

  /// No description provided for @detailCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get detailCategory;

  /// No description provided for @detailAbility.
  ///
  /// In en, this message translates to:
  /// **'Ability'**
  String get detailAbility;

  /// No description provided for @detailGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get detailGender;

  /// Semantics: flavor text MT in progress
  ///
  /// In en, this message translates to:
  /// **'Translating description...'**
  String get flavorTextTranslating;

  /// No description provided for @favoriteAddSemantics.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get favoriteAddSemantics;

  /// No description provided for @favoriteRemoveSemantics.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favoriteRemoveSemantics;

  /// No description provided for @authContinueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueWithApple;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get authContinueWithEmail;

  /// No description provided for @legalAcceptPrefix.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the '**
  String get legalAcceptPrefix;

  /// No description provided for @legalAcceptMiddle.
  ///
  /// In en, this message translates to:
  /// **' and the '**
  String get legalAcceptMiddle;

  /// No description provided for @legalLoadTermsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the terms of use.'**
  String get legalLoadTermsError;

  /// No description provided for @legalLoadPrivacyError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the privacy policy.'**
  String get legalLoadPrivacyError;

  /// No description provided for @legalLoadAccountDeletionError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the account deletion information.'**
  String get legalLoadAccountDeletionError;

  /// No description provided for @helpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get helpFaqTitle;

  /// No description provided for @helpSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get helpSupportTitle;

  /// No description provided for @helpSupportBody.
  ///
  /// In en, this message translates to:
  /// **'Did not find what you need? Report the problem through the form below and our team will investigate it. You can attach a photo from your gallery.'**
  String get helpSupportBody;

  /// No description provided for @helpSupportBodyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Did not find what you need? Check the FAQ above. Bug reporting is unavailable in this build (missing Sentry configuration).'**
  String get helpSupportBodyUnavailable;

  /// Opens the bug report form when crash reporting is enabled.
  ///
  /// In en, this message translates to:
  /// **'Report a bug in the app'**
  String get helpReportBugLabel;

  /// No description provided for @helpBugReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get helpBugReportTitle;

  /// No description provided for @helpBugReportNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get helpBugReportNameLabel;

  /// No description provided for @helpBugReportEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get helpBugReportEmailLabel;

  /// No description provided for @helpBugReportMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get helpBugReportMessageLabel;

  /// No description provided for @helpBugReportMessageHint.
  ///
  /// In en, this message translates to:
  /// **'What went wrong? What did you expect?'**
  String get helpBugReportMessageHint;

  /// No description provided for @helpBugReportMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please describe the problem.'**
  String get helpBugReportMessageRequired;

  /// No description provided for @helpBugReportAttachmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachment (optional)'**
  String get helpBugReportAttachmentLabel;

  /// No description provided for @helpBugReportAttachImage.
  ///
  /// In en, this message translates to:
  /// **'Choose image from gallery'**
  String get helpBugReportAttachImage;

  /// No description provided for @helpBugReportRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get helpBugReportRemoveImage;

  /// No description provided for @helpBugReportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get helpBugReportSubmit;

  /// No description provided for @helpBugReportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your report was sent.'**
  String get helpBugReportSuccess;

  /// No description provided for @helpBugReportSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Try again.'**
  String get helpBugReportSubmitError;

  /// No description provided for @helpBugReportPickImageError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the gallery. Try again.'**
  String get helpBugReportPickImageError;

  /// No description provided for @helpExploreGuestQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I explore without an account?'**
  String get helpExploreGuestQuestion;

  /// No description provided for @helpExploreGuestAnswer.
  ///
  /// In en, this message translates to:
  /// **'On the welcome screen, tap \"Explore without account\" to browse the Pokédex, regions, Pokémon details, and play \"Who\'s That Pokémon?\" without signing in. An account is optional and unlocks synced favorites and the online leaderboard.'**
  String get helpExploreGuestAnswer;

  /// No description provided for @helpDiscoveryQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do Pokémon of the Day, Surprise me, and Recent Pokémon work?'**
  String get helpDiscoveryQuestion;

  /// No description provided for @helpDiscoveryAnswer.
  ///
  /// In en, this message translates to:
  /// **'At the top of the PokeData tab, the \"Pokémon of the day\" card highlights a different Pokémon each day. Tap \"Surprise me\" (or \"Random from filter\" when filters are active) to open a random Pokémon. Pokémon you view appear in the \"Recently viewed\" strip for quick access.'**
  String get helpDiscoveryAnswer;

  /// No description provided for @helpFavoriteQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I favorite Pokémon?'**
  String get helpFavoriteQuestion;

  /// No description provided for @helpFavoriteAnswer.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon in the list or on the detail page. On the Favorites tab, you can also swipe a card left to remove it. Sign in to save and sync favorites across devices.'**
  String get helpFavoriteAnswer;

  /// No description provided for @helpSoundQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I hear a Pokémon\'s cry and description?'**
  String get helpSoundQuestion;

  /// No description provided for @helpSoundAnswer.
  ///
  /// In en, this message translates to:
  /// **'On a Pokémon\'s detail page, tap the sound button or the artwork to hear its cry. Swipe the artwork for other forms, and tap the speaker icon on the description to hear it read aloud.'**
  String get helpSoundAnswer;

  /// No description provided for @helpFilterQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I filter the Pokémon list?'**
  String get helpFilterQuestion;

  /// No description provided for @helpFilterAnswer.
  ///
  /// In en, this message translates to:
  /// **'On the PokeData tab, use the search bar (name or number) along with Type, Forms (including Shiny), Sort, Generation, and Advanced filters (weakness, height, and weight). Each region on the Regions tab also has its own search and filters.'**
  String get helpFilterAnswer;

  /// No description provided for @helpMegaFormsQuestion.
  ///
  /// In en, this message translates to:
  /// **'What are mega evolutions and other forms?'**
  String get helpMegaFormsQuestion;

  /// No description provided for @helpMegaFormsAnswer.
  ///
  /// In en, this message translates to:
  /// **'On the PokeData tab, open the Forms filter and select categories (Mega, Gigantamax, Regional, Other specials, or Show Shiny) to display them in the list. On a Pokémon\'s detail page, you can also swipe the artwork to switch between those forms and Shiny.'**
  String get helpMegaFormsAnswer;

  /// No description provided for @helpGameQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do \"Who\'s That Pokémon?\" and the leaderboard work?'**
  String get helpGameQuestion;

  /// No description provided for @helpGameAnswer.
  ///
  /// In en, this message translates to:
  /// **'On the Game tab, identify each Pokémon from its silhouette before time runs out to build your score. When signed in, your best score can be published to the global leaderboard; without an account or internet connection, you can still play locally.'**
  String get helpGameAnswer;

  /// No description provided for @helpUpdatesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where can I see what\'s new and version history?'**
  String get helpUpdatesQuestion;

  /// No description provided for @helpUpdatesAnswer.
  ///
  /// In en, this message translates to:
  /// **'Whenever the app updates, a summary of what\'s new appears automatically. You can also browse the full version history anytime by tapping \"Version\" in Settings or on the About screen.'**
  String get helpUpdatesAnswer;

  /// No description provided for @helpOfflineQuestion.
  ///
  /// In en, this message translates to:
  /// **'Does the app work offline?'**
  String get helpOfflineQuestion;

  /// No description provided for @helpOfflineAnswer.
  ///
  /// In en, this message translates to:
  /// **'Recently visited Pokémon and details remain accessible from local cache, and \"Who\'s That Pokémon?\" can also be played offline. An internet connection is needed to search new Pokémon, refresh data, or publish scores to the global leaderboard.'**
  String get helpOfflineAnswer;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String aboutVersion(Object version, Object build);

  /// No description provided for @aboutVersionLoading.
  ///
  /// In en, this message translates to:
  /// **'Version …'**
  String get aboutVersionLoading;

  /// No description provided for @aboutVersionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Version unavailable'**
  String get aboutVersionUnavailable;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'A fan-made Pokédex to explore Pokémon, regions, favorites, and details — with data from PokéAPI.'**
  String get aboutTagline;

  /// No description provided for @aboutDevelopedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get aboutDevelopedBy;

  /// No description provided for @aboutAcknowledgments.
  ///
  /// In en, this message translates to:
  /// **'Thanks'**
  String get aboutAcknowledgments;

  /// No description provided for @aboutCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get aboutCredits;

  /// No description provided for @aboutKaiqueTitle.
  ///
  /// In en, this message translates to:
  /// **'Kaique Simão'**
  String get aboutKaiqueTitle;

  /// No description provided for @aboutKaiqueBody.
  ///
  /// In en, this message translates to:
  /// **'Creator of PokeData.'**
  String get aboutKaiqueBody;

  /// No description provided for @aboutJuniorTitle.
  ///
  /// In en, this message translates to:
  /// **'Junior Saraiva'**
  String get aboutJuniorTitle;

  /// No description provided for @aboutJuniorBody.
  ///
  /// In en, this message translates to:
  /// **'Created the visual design that inspired this app.'**
  String get aboutJuniorBody;

  /// No description provided for @aboutLinkedInProfile.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn profile'**
  String get aboutLinkedInProfile;

  /// No description provided for @aboutFigmaProject.
  ///
  /// In en, this message translates to:
  /// **'View original design'**
  String get aboutFigmaProject;

  /// No description provided for @aboutCreditPokeApiTitle.
  ///
  /// In en, this message translates to:
  /// **'PokéAPI'**
  String get aboutCreditPokeApiTitle;

  /// No description provided for @aboutCreditPokeApiBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for the Pokémon, species, type, and evolution data used in this app.'**
  String get aboutCreditPokeApiBody;

  /// About page section title for voluntary donations
  ///
  /// In en, this message translates to:
  /// **'Support the project'**
  String get aboutSupportTitle;

  /// About page copy clarifying donations are voluntary and inviting a Google Play rating
  ///
  /// In en, this message translates to:
  /// **'PokeData is free for everyone — no ads, and nothing is locked. If you\'d like to help keep it that way, an optional contribution is always welcome. And if you can\'t donate right now, leaving a rating on Google Play already helps a lot!'**
  String get aboutSupportBody;

  /// About page copy clarifying donations are voluntary on non-Play-Store platforms
  ///
  /// In en, this message translates to:
  /// **'PokeData is free for everyone — no ads, and nothing is locked. If you\'d like to help keep it that way, an optional contribution is always welcome. There\'s no pressure, and supporting doesn\'t change anything in the app.'**
  String get aboutSupportBodyWeb;

  /// About page CTA that opens the Ko-fi donation page
  ///
  /// In en, this message translates to:
  /// **'Donate on Ko-fi'**
  String get aboutSupportButton;

  /// Opportunistic Ko-fi support dialog title
  ///
  /// In en, this message translates to:
  /// **'Thanks for supporting PokeData'**
  String get supportPromptTitle;

  /// Opportunistic support dialog body mentioning both Ko-fi and Google Play rating
  ///
  /// In en, this message translates to:
  /// **'If you can, a coffee helps keep the app running and improving. Can\'t donate right now? No worries — leaving a rating on Google Play already helps a lot!'**
  String get supportPromptBody;

  /// Opportunistic support dialog body when Google Play is unavailable
  ///
  /// In en, this message translates to:
  /// **'If you can, a coffee helps keep the app running and improving.'**
  String get supportPromptBodyWeb;

  /// CTA to rate the app on Google Play
  ///
  /// In en, this message translates to:
  /// **'Rate on Google Play'**
  String get supportPromptRateButton;

  /// Opportunistic Ko-fi support dialog dismiss action
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get supportPromptNotNow;

  /// Dialog title inviting Android web users to install the native Play Store app
  ///
  /// In en, this message translates to:
  /// **'Get PokeData on Google Play'**
  String get androidWebInstallTitle;

  /// Dialog body inviting Android web users to install the native Play Store app
  ///
  /// In en, this message translates to:
  /// **'You\'re using the web version on an Android device. Install the app from Google Play for a faster, fuller experience!'**
  String get androidWebInstallBody;

  /// Primary CTA to open Google Play Store listing on Android web
  ///
  /// In en, this message translates to:
  /// **'Install on Google Play'**
  String get androidWebInstallAction;

  /// Secondary action to keep using the web app on Android web
  ///
  /// In en, this message translates to:
  /// **'Continue on web'**
  String get androidWebInstallContinueWeb;

  /// Soft CTA on empty Favorites that opens the Ko-fi support dialog
  ///
  /// In en, this message translates to:
  /// **'Support with a coffee'**
  String get favoritesEmptySupportCta;

  /// No description provided for @aboutDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'PokeData is an unofficial fan app. It is not developed, endorsed, or affiliated with Nintendo, Creatures Inc., GAME FREAK, or The Pokémon Company. Pokémon © Nintendo / Creatures Inc. / GAME FREAK.'**
  String get aboutDisclaimer;

  /// No description provided for @errorNetworkOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errorNetworkOffline;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again in a moment.'**
  String get errorServiceUnavailable;

  /// No description provided for @errorGenericRetry.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGenericRetry;

  /// No description provided for @errorLoadDataWithStatus.
  ///
  /// In en, this message translates to:
  /// **'Could not load data ({statusCode}). Try again.'**
  String errorLoadDataWithStatus(int statusCode);

  /// No description provided for @errorLoadPokemonList.
  ///
  /// In en, this message translates to:
  /// **'Could not load the Pokémon list'**
  String get errorLoadPokemonList;

  /// No description provided for @errorLoadPokemon.
  ///
  /// In en, this message translates to:
  /// **'Could not load the Pokémon'**
  String get errorLoadPokemon;

  /// No description provided for @errorLoadRegions.
  ///
  /// In en, this message translates to:
  /// **'Could not load the regions'**
  String get errorLoadRegions;

  /// No description provided for @errorLoadRegion.
  ///
  /// In en, this message translates to:
  /// **'Could not load the region'**
  String get errorLoadRegion;

  /// No description provided for @errorLoadPokedex.
  ///
  /// In en, this message translates to:
  /// **'Could not load the Pokédex'**
  String get errorLoadPokedex;

  /// No description provided for @errorLoadGeneration.
  ///
  /// In en, this message translates to:
  /// **'Could not load the generation'**
  String get errorLoadGeneration;

  /// No description provided for @errorLoadType.
  ///
  /// In en, this message translates to:
  /// **'Could not load the type'**
  String get errorLoadType;

  /// No description provided for @errorLoadAbility.
  ///
  /// In en, this message translates to:
  /// **'Could not load the ability'**
  String get errorLoadAbility;

  /// No description provided for @errorLoadEggGroup.
  ///
  /// In en, this message translates to:
  /// **'Could not load the egg group'**
  String get errorLoadEggGroup;

  /// No description provided for @errorLoadItem.
  ///
  /// In en, this message translates to:
  /// **'Could not load the item'**
  String get errorLoadItem;

  /// No description provided for @errorLoadEvolutionChain.
  ///
  /// In en, this message translates to:
  /// **'Could not load the evolution chain'**
  String get errorLoadEvolutionChain;

  /// No description provided for @errorLoadSpecies.
  ///
  /// In en, this message translates to:
  /// **'Could not load the species'**
  String get errorLoadSpecies;

  /// No description provided for @errorLoadForm.
  ///
  /// In en, this message translates to:
  /// **'Could not load the form'**
  String get errorLoadForm;

  /// No description provided for @offlineEmptyCacheDefault.
  ///
  /// In en, this message translates to:
  /// **'No connection and no Pokémon saved on this device.\nConnect once to download the Pokédex.'**
  String get offlineEmptyCacheDefault;

  /// No description provided for @offlinePokemonNotCached.
  ///
  /// In en, this message translates to:
  /// **'This Pokémon is not saved on this device.'**
  String get offlinePokemonNotCached;

  /// No description provided for @offlineRegionPokedexNotCached.
  ///
  /// In en, this message translates to:
  /// **'The {regionName} regional Pokédex is not saved on this device.\nOpen this region online at least once.'**
  String offlineRegionPokedexNotCached(Object regionName);

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {minLength} characters.'**
  String authPasswordTooShort(int minLength);

  /// No description provided for @authPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password must be at most {maxLength} characters.'**
  String authPasswordTooLong(int maxLength);

  /// No description provided for @authEmailAlreadyInUseSignIn.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use. Use \"I already have an account\" to sign in.'**
  String get authEmailAlreadyInUseSignIn;

  /// No description provided for @authEmailAlreadyInUseTrySocial.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use. Try signing in with Google or use \"I already have an account\".'**
  String get authEmailAlreadyInUseTrySocial;

  /// No description provided for @authInvalidCredentialsGeneric.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials. Try again.'**
  String get authInvalidCredentialsGeneric;

  /// No description provided for @profileSocialAccountCredentials.
  ///
  /// In en, this message translates to:
  /// **'Google or Apple accounts cannot change password, email, or name here.'**
  String get profileSocialAccountCredentials;

  /// No description provided for @profileLogoutConfirmSemantics.
  ///
  /// In en, this message translates to:
  /// **'Confirm account sign out'**
  String get profileLogoutConfirmSemantics;

  /// No description provided for @profileLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get profileLogoutConfirmTitle;

  /// No description provided for @profileLogoutConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, sign out'**
  String get profileLogoutConfirmYes;

  /// No description provided for @profileLogoutConfirmYesSemantics.
  ///
  /// In en, this message translates to:
  /// **'Yes, sign out of account'**
  String get profileLogoutConfirmYesSemantics;

  /// No description provided for @profileLogoutConfirmNo.
  ///
  /// In en, this message translates to:
  /// **'No, cancel'**
  String get profileLogoutConfirmNo;

  /// No description provided for @profileLogoutConfirmNoSemantics.
  ///
  /// In en, this message translates to:
  /// **'No, cancel sign out'**
  String get profileLogoutConfirmNoSemantics;

  /// No description provided for @profileDeleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccountButton;

  /// No description provided for @profileDeleteAccountConfirmSemantics.
  ///
  /// In en, this message translates to:
  /// **'Confirm account deletion'**
  String get profileDeleteAccountConfirmSemantics;

  /// No description provided for @profileDeleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account permanently?'**
  String get profileDeleteAccountConfirmTitle;

  /// No description provided for @profileDeleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your account and synced favorites. This cannot be undone.'**
  String get profileDeleteAccountConfirmBody;

  /// No description provided for @profileDeleteAccountConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete account'**
  String get profileDeleteAccountConfirmYes;

  /// No description provided for @profileDeleteAccountConfirmYesSemantics.
  ///
  /// In en, this message translates to:
  /// **'Yes, permanently delete account'**
  String get profileDeleteAccountConfirmYesSemantics;

  /// No description provided for @profileDeleteAccountConfirmNo.
  ///
  /// In en, this message translates to:
  /// **'No, cancel'**
  String get profileDeleteAccountConfirmNo;

  /// No description provided for @profileDeleteAccountConfirmNoSemantics.
  ///
  /// In en, this message translates to:
  /// **'No, cancel account deletion'**
  String get profileDeleteAccountConfirmNoSemantics;

  /// No description provided for @profileDeleteAccountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profileDeleteAccountPasswordHint;

  /// No description provided for @profileDeleteAccountError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account. Try again.'**
  String get profileDeleteAccountError;

  /// No description provided for @profileAccountDeletionLink.
  ///
  /// In en, this message translates to:
  /// **'How account deletion works'**
  String get profileAccountDeletionLink;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'All Pokémon in one place'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse a vast list of Pokémon from every generation by Nintendo'**
  String get onboardingSlide1Subtitle;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Search by type and region'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Pokémon by type, generation, and region to find what you need in seconds.'**
  String get onboardingSlide2Subtitle;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Keep your Pokédex up to date'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up and keep your profile, favorite Pokémon, settings, and more saved in the app, even without an internet connection.'**
  String get onboardingSlide3Subtitle;

  /// No description provided for @onboardingSkipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkipButton;

  /// No description provided for @onboardingContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinueButton;

  /// No description provided for @onboardingStartButton.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get started!'**
  String get onboardingStartButton;

  /// No description provided for @homeTutorialSkipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get homeTutorialSkipButton;

  /// No description provided for @homeTutorialBackButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get homeTutorialBackButton;

  /// No description provided for @homeTutorialNextButton.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get homeTutorialNextButton;

  /// No description provided for @homeTutorialDoneButton.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get homeTutorialDoneButton;

  /// No description provided for @homeTutorialReplayButton.
  ///
  /// In en, this message translates to:
  /// **'View app tutorial again'**
  String get homeTutorialReplayButton;

  /// No description provided for @homeTutorialStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String homeTutorialStepLabel(int current, int total);

  /// No description provided for @homeTutorialSearchAndFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Search, filter & forms'**
  String get homeTutorialSearchAndFiltersTitle;

  /// No description provided for @homeTutorialSearchAndFiltersBody.
  ///
  /// In en, this message translates to:
  /// **'Find any Pokémon by name or number and filter by type, generation, Mega, Gigantamax, and Shiny.'**
  String get homeTutorialSearchAndFiltersBody;

  /// No description provided for @homeTutorialDiscoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily discovery'**
  String get homeTutorialDiscoveryTitle;

  /// No description provided for @homeTutorialDiscoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Check out today\'s Pokémon of the Day or tap \"Surprise me\" to explore a random Pokémon.'**
  String get homeTutorialDiscoveryBody;

  /// No description provided for @homeTutorialDetailCryTitle.
  ///
  /// In en, this message translates to:
  /// **'Pokémon cry & forms'**
  String get homeTutorialDetailCryTitle;

  /// No description provided for @homeTutorialDetailCryBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the sound button or the Pokémon to hear its cry. Swipe the artwork to browse Shiny, Mega, and other forms.'**
  String get homeTutorialDetailCryBody;

  /// No description provided for @homeTutorialDetailAudioAndInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio description & details'**
  String get homeTutorialDetailAudioAndInfoTitle;

  /// No description provided for @homeTutorialDetailAudioAndInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the speaker icon to hear the Pokédex description read aloud. Scroll down for weaknesses, tappable evolutions, and stats.'**
  String get homeTutorialDetailAudioAndInfoBody;

  /// No description provided for @homeTutorialRegionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Regional Pokédex'**
  String get homeTutorialRegionsTitle;

  /// No description provided for @homeTutorialRegionsBody.
  ///
  /// In en, this message translates to:
  /// **'Explore each region and generation separately, from Kanto to Paldea, with dedicated search and filters.'**
  String get homeTutorialRegionsBody;

  /// No description provided for @homeTutorialGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Who\'s That Pokémon?'**
  String get homeTutorialGameTitle;

  /// No description provided for @homeTutorialGameBody.
  ///
  /// In en, this message translates to:
  /// **'Guess silhouettes against the clock and climb the global leaderboard.'**
  String get homeTutorialGameBody;

  /// No description provided for @homeTutorialFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get homeTutorialFavoritesTitle;

  /// No description provided for @homeTutorialFavoritesBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any Pokémon to save it here and sync your favorites across devices with an account.'**
  String get homeTutorialFavoritesBody;

  /// No description provided for @homeTutorialSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings & updates'**
  String get homeTutorialSettingsTitle;

  /// No description provided for @homeTutorialSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Switch language (PT/EN), manage your account, check release history, and replay this tutorial anytime in Help.'**
  String get homeTutorialSettingsBody;

  /// No description provided for @profileCurrentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profileCurrentPasswordLabel;

  /// No description provided for @profileSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSaveButton;

  /// No description provided for @profileFinishButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get profileFinishButton;

  /// No description provided for @profileBackToAccount.
  ///
  /// In en, this message translates to:
  /// **'Back to account'**
  String get profileBackToAccount;

  /// No description provided for @profileEditNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get profileEditNameTitle;

  /// No description provided for @profileEditNameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This name appears on your profile and when you sign in.'**
  String get profileEditNameSubtitle;

  /// No description provided for @profileSecurityPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For security, confirm your password before continuing.'**
  String get profileSecurityPasswordSubtitle;

  /// No description provided for @changePasswordAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordAppBarTitle;

  /// No description provided for @changePasswordAppBarSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get changePasswordAppBarSuccess;

  /// No description provided for @changePasswordHeadlineCurrent.
  ///
  /// In en, this message translates to:
  /// **'What is your current password?'**
  String get changePasswordHeadlineCurrent;

  /// No description provided for @changePasswordHeadlineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm the new password'**
  String get changePasswordHeadlineConfirm;

  /// No description provided for @changePasswordSubtitleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Enter the new password again to confirm.'**
  String get changePasswordSubtitleConfirm;

  /// No description provided for @changePasswordSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get changePasswordSaveButton;

  /// No description provided for @changePasswordSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully!'**
  String get changePasswordSuccessTitle;

  /// No description provided for @changePasswordSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your new password is active. Use it on your next sign-in.'**
  String get changePasswordSuccessSubtitle;

  /// No description provided for @changeEmailAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmailAppBarTitle;

  /// No description provided for @changeEmailAppBarSuccess.
  ///
  /// In en, this message translates to:
  /// **'Email updated'**
  String get changeEmailAppBarSuccess;

  /// No description provided for @changeEmailNewEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get changeEmailNewEmailLabel;

  /// No description provided for @changeEmailHeadlineCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'What is your current password?'**
  String get changeEmailHeadlineCurrentPassword;

  /// No description provided for @changeEmailHeadlineNewEmail.
  ///
  /// In en, this message translates to:
  /// **'What is the new email?'**
  String get changeEmailHeadlineNewEmail;

  /// No description provided for @changeEmailHeadlineVerify.
  ///
  /// In en, this message translates to:
  /// **'Confirm the new email'**
  String get changeEmailHeadlineVerify;

  /// No description provided for @changeEmailSubtitleNewEmailFirebase.
  ///
  /// In en, this message translates to:
  /// **'We will send a verification link to the new address.'**
  String get changeEmailSubtitleNewEmailFirebase;

  /// No description provided for @changeEmailSubtitleNewEmailMock.
  ///
  /// In en, this message translates to:
  /// **'Enter the new email for your account.'**
  String get changeEmailSubtitleNewEmailMock;

  /// No description provided for @changeEmailSubtitleVerifyFirebase.
  ///
  /// In en, this message translates to:
  /// **'Open the link sent to {email} and tap \"I already confirmed\".'**
  String changeEmailSubtitleVerifyFirebase(Object email);

  /// No description provided for @changeEmailSendVerificationButton.
  ///
  /// In en, this message translates to:
  /// **'Send verification'**
  String get changeEmailSendVerificationButton;

  /// No description provided for @changeEmailConfirmCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm code'**
  String get changeEmailConfirmCodeButton;

  /// No description provided for @changeEmailSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Email updated!'**
  String get changeEmailSuccessTitle;

  /// No description provided for @changeEmailSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your account now uses {email}.'**
  String changeEmailSuccessSubtitle(Object email);

  /// No description provided for @authRegisterSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account was created successfully!'**
  String get authRegisterSuccessTitle;

  /// No description provided for @authRegisterSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, trainer! We\'re excited to follow your journey.'**
  String get authRegisterSuccessSubtitle;

  /// No description provided for @trainerAvatarBugCatcherLabel.
  ///
  /// In en, this message translates to:
  /// **'Bug Catcher'**
  String get trainerAvatarBugCatcherLabel;

  /// No description provided for @trainerAvatarPokemaniacLabel.
  ///
  /// In en, this message translates to:
  /// **'Poké Maniac'**
  String get trainerAvatarPokemaniacLabel;

  /// No description provided for @pokemonImageLoadingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading Pokémon image'**
  String get pokemonImageLoadingSemantics;

  /// Semantics: play Pokémon cry on sprite tap
  ///
  /// In en, this message translates to:
  /// **'Play Pokémon cry'**
  String get pokemonCryPlaySemantics;

  /// Semantics: play Pokémon flavor text TTS
  ///
  /// In en, this message translates to:
  /// **'Listen to description'**
  String get pokemonDescriptionTtsPlaySemantics;

  /// Semantics: stop Pokémon flavor text TTS
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get pokemonDescriptionTtsStopSemantics;

  /// Detail sprite carousel: default form label
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get pokemonFormLabelNormal;

  /// Detail sprite carousel: shiny form label
  ///
  /// In en, this message translates to:
  /// **'Shiny'**
  String get pokemonFormLabelShiny;

  /// Detail sprite carousel: mega evolution label
  ///
  /// In en, this message translates to:
  /// **'Mega'**
  String get pokemonFormLabelMega;

  /// Detail sprite carousel: Mega X label
  ///
  /// In en, this message translates to:
  /// **'Mega X'**
  String get pokemonFormLabelMegaX;

  /// Detail sprite carousel: Mega Y label
  ///
  /// In en, this message translates to:
  /// **'Mega Y'**
  String get pokemonFormLabelMegaY;

  /// Detail sprite carousel: Alola form label
  ///
  /// In en, this message translates to:
  /// **'Alola'**
  String get pokemonFormLabelAlola;

  /// Detail sprite carousel: Galar form label
  ///
  /// In en, this message translates to:
  /// **'Galar'**
  String get pokemonFormLabelGalar;

  /// Detail sprite carousel: Hisui form label
  ///
  /// In en, this message translates to:
  /// **'Hisui'**
  String get pokemonFormLabelHisui;

  /// Detail sprite carousel: Paldea form label
  ///
  /// In en, this message translates to:
  /// **'Paldea'**
  String get pokemonFormLabelPaldea;

  /// Detail sprite carousel: Gigantamax form label
  ///
  /// In en, this message translates to:
  /// **'Gigantamax'**
  String get pokemonFormLabelGigantamax;

  /// Semantics for detail sprite form carousel
  ///
  /// In en, this message translates to:
  /// **'{formLabel}, swipe to see other forms'**
  String pokemonFormCarouselSemantics(String formLabel);

  /// Shown under the detail sprite while extra forms load
  ///
  /// In en, this message translates to:
  /// **'Loading forms'**
  String get pokemonFormsLoading;

  /// No description provided for @firebaseConfigErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Configuration unavailable'**
  String get firebaseConfigErrorTitle;

  /// No description provided for @firebaseConfigErrorBody.
  ///
  /// In en, this message translates to:
  /// **'This production build requires Firebase. Configure dart_defines.json and rebuild the app with --dart-define-from-file=dart_defines.json.'**
  String get firebaseConfigErrorBody;

  /// No description provided for @gameTitle.
  ///
  /// In en, this message translates to:
  /// **'Who\'s that Pokémon?'**
  String get gameTitle;

  /// No description provided for @gameGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Play as a guest'**
  String get gameGuestMessage;

  /// No description provided for @gameStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get gameStartButton;

  /// No description provided for @gameRoundPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which Pokémon is hidden?'**
  String get gameRoundPrompt;

  /// No description provided for @gameAnswerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get gameAnswerCorrect;

  /// No description provided for @gameAnswerWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong!'**
  String get gameAnswerWrong;

  /// No description provided for @gameAnswerTimeout.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up!'**
  String get gameAnswerTimeout;

  /// No description provided for @gameTimerSemantics.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds remaining'**
  String gameTimerSemantics(int seconds);

  /// No description provided for @gameCorrectWas.
  ///
  /// In en, this message translates to:
  /// **'It was {name}'**
  String gameCorrectWas(String name);

  /// No description provided for @gamePokemonNumber.
  ///
  /// In en, this message translates to:
  /// **'Pokémon #{id}'**
  String gamePokemonNumber(Object id);

  /// No description provided for @gameAnswerSemantics.
  ///
  /// In en, this message translates to:
  /// **'Answer {name}'**
  String gameAnswerSemantics(Object name);

  /// No description provided for @gameScore.
  ///
  /// In en, this message translates to:
  /// **'{score} points'**
  String gameScore(Object score);

  /// No description provided for @gameResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Game result'**
  String get gameResultTitle;

  /// No description provided for @gameBestScore.
  ///
  /// In en, this message translates to:
  /// **'Best score: {score}'**
  String gameBestScore(Object score);

  /// No description provided for @gamePlayAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get gamePlayAgainButton;

  /// No description provided for @gamePublishButton.
  ///
  /// In en, this message translates to:
  /// **'Publish score'**
  String get gamePublishButton;

  /// No description provided for @gameRetryPublicationButton.
  ///
  /// In en, this message translates to:
  /// **'Try publishing again'**
  String get gameRetryPublicationButton;

  /// No description provided for @gamePublicationPending.
  ///
  /// In en, this message translates to:
  /// **'Publishing score...'**
  String get gamePublicationPending;

  /// No description provided for @gamePublicationFailed.
  ///
  /// In en, this message translates to:
  /// **'The score could not be published.'**
  String get gamePublicationFailed;

  /// No description provided for @gamePublishedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your score was published to the leaderboard.'**
  String get gamePublishedMessage;

  /// No description provided for @gamePublicOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to publish your score to the leaderboard.'**
  String get gamePublicOnlyMessage;

  /// No description provided for @gameAbandonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Abandon game'**
  String get gameAbandonTooltip;

  /// No description provided for @gameAbandonTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the game?'**
  String get gameAbandonTitle;

  /// No description provided for @gameAbandonMessage.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this game will be lost.'**
  String get gameAbandonMessage;

  /// No description provided for @gameAbandonButton.
  ///
  /// In en, this message translates to:
  /// **'Leave game'**
  String get gameAbandonButton;

  /// No description provided for @gameKeepPlayingButton.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get gameKeepPlayingButton;

  /// No description provided for @gameLoading.
  ///
  /// In en, this message translates to:
  /// **'Preparing game...'**
  String get gameLoading;

  /// No description provided for @gameError.
  ///
  /// In en, this message translates to:
  /// **'The game could not be started.'**
  String get gameError;

  /// No description provided for @gameOnlineStartError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to the leaderboard. Try again or play offline (unranked).'**
  String get gameOnlineStartError;

  /// No description provided for @gamePlayOfflineButton.
  ///
  /// In en, this message translates to:
  /// **'Play offline (unranked)'**
  String get gamePlayOfflineButton;

  /// No description provided for @gameOfflineNotRankedMessage.
  ///
  /// In en, this message translates to:
  /// **'Offline match: this score won\'t appear on the leaderboard.'**
  String get gameOfflineNotRankedMessage;

  /// No description provided for @gameAnswerError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t submit your answer.'**
  String get gameAnswerError;

  /// No description provided for @gameRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get gameRetryButton;

  /// No description provided for @gameLeaderboardButton.
  ///
  /// In en, this message translates to:
  /// **'View leaderboard'**
  String get gameLeaderboardButton;

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTitle;

  /// No description provided for @leaderboardGeneralTab.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get leaderboardGeneralTab;

  /// No description provided for @leaderboardWeeklyTab.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get leaderboardWeeklyTab;

  /// No description provided for @leaderboardDailyStreakTab.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get leaderboardDailyStreakTab;

  /// No description provided for @leaderboardStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String leaderboardStreakDays(int count);

  /// No description provided for @leaderboardBestStreakSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Best: {count}d'**
  String leaderboardBestStreakSubtitle(int count);

  /// No description provided for @leaderboardCurrentUser.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get leaderboardCurrentUser;

  /// No description provided for @leaderboardAnonymousTrainer.
  ///
  /// In en, this message translates to:
  /// **'Anonymous Trainer'**
  String get leaderboardAnonymousTrainer;

  /// No description provided for @leaderboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scores have been published yet.'**
  String get leaderboardEmpty;

  /// No description provided for @leaderboardOffline.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard unavailable offline.'**
  String get leaderboardOffline;

  /// No description provided for @leaderboardError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the leaderboard.'**
  String get leaderboardError;

  /// No description provided for @leaderboardRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get leaderboardRetry;

  /// No description provided for @leaderboardSignInGuidance.
  ///
  /// In en, this message translates to:
  /// **'Sign in to publish your score and appear with your trainer name.'**
  String get leaderboardSignInGuidance;

  /// No description provided for @dailyChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Challenge'**
  String get dailyChallengeTitle;

  /// No description provided for @dailyChallengeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One Pokémon per day for everyone'**
  String get dailyChallengeSubtitle;

  /// No description provided for @dailyChallengePlayButton.
  ///
  /// In en, this message translates to:
  /// **'Play daily challenge'**
  String get dailyChallengePlayButton;

  /// No description provided for @dailyChallengePlayedBadge.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get dailyChallengePlayedBadge;

  /// No description provided for @dailyChallengeWinBadge.
  ///
  /// In en, this message translates to:
  /// **'You got it!'**
  String get dailyChallengeWinBadge;

  /// No description provided for @dailyChallengeLossBadge.
  ///
  /// In en, this message translates to:
  /// **'Missed today'**
  String get dailyChallengeLossBadge;

  /// No description provided for @dailyChallengeStreakShort.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String dailyChallengeStreakShort(int count);

  /// No description provided for @dailyChallengeBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best: {count}d'**
  String dailyChallengeBestStreak(int count);

  /// No description provided for @dailyChallengeNextIn.
  ///
  /// In en, this message translates to:
  /// **'Next in {time}'**
  String dailyChallengeNextIn(String time);

  /// No description provided for @dailyChallengeDoneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dailyChallengeDoneButton;

  /// No description provided for @dailyChallengeShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share result'**
  String get dailyChallengeShareButton;

  /// No description provided for @dailyChallengeShareCopied.
  ///
  /// In en, this message translates to:
  /// **'Result copied!'**
  String get dailyChallengeShareCopied;

  /// No description provided for @dailyChallengeShareWin.
  ///
  /// In en, this message translates to:
  /// **'PokeData Daily Challenge ({date}) · Got it! ✅ · 🔥 {streak}d streak\n{url}'**
  String dailyChallengeShareWin(String date, int streak, String url);

  /// No description provided for @dailyChallengeShareLoss.
  ///
  /// In en, this message translates to:
  /// **'PokeData Daily Challenge ({date}) · Missed today ❌\n{url}'**
  String dailyChallengeShareLoss(String date, String url);

  /// No description provided for @dailyChallengeViewEntryButton.
  ///
  /// In en, this message translates to:
  /// **'View {name}\'s Pokédex'**
  String dailyChallengeViewEntryButton(String name);

  /// No description provided for @dailyChallengeViewLeaderboardButton.
  ///
  /// In en, this message translates to:
  /// **'View streak leaderboard'**
  String get dailyChallengeViewLeaderboardButton;

  /// No description provided for @dailyChallengeSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync your streak and join the leaderboard.'**
  String get dailyChallengeSignInHint;

  /// No description provided for @dailyChallengeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load today\'s challenge.'**
  String get dailyChallengeLoadError;

  /// No description provided for @dailyChallengeSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Could not submit your answer.'**
  String get dailyChallengeSubmitError;

  /// No description provided for @dailyChallengeCurrentStreakResult.
  ///
  /// In en, this message translates to:
  /// **'Current streak: {count}d'**
  String dailyChallengeCurrentStreakResult(int count);

  /// No description provided for @dailyChallengeTotalWins.
  ///
  /// In en, this message translates to:
  /// **'Total wins: {count}'**
  String dailyChallengeTotalWins(int count);

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String whatsNewVersionLabel(String version);

  /// No description provided for @whatsNewDismissButton.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get whatsNewDismissButton;

  /// No description provided for @whatsNewRateButton.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get whatsNewRateButton;

  /// No description provided for @whatsNewPlayButton.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get whatsNewPlayButton;

  /// No description provided for @whatsNewDonateButton.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get whatsNewDonateButton;

  /// No description provided for @whatsNewSheetSemantics.
  ///
  /// In en, this message translates to:
  /// **'What\'s new in this version'**
  String get whatsNewSheetSemantics;

  /// No description provided for @whatsNewDismissSemantics.
  ///
  /// In en, this message translates to:
  /// **'Close what\'s new'**
  String get whatsNewDismissSemantics;

  /// No description provided for @whatsNewRateSemantics.
  ///
  /// In en, this message translates to:
  /// **'Rate the app on the store'**
  String get whatsNewRateSemantics;

  /// No description provided for @whatsNewPlaySemantics.
  ///
  /// In en, this message translates to:
  /// **'Open the guessing game'**
  String get whatsNewPlaySemantics;

  /// No description provided for @whatsNewDonateSemantics.
  ///
  /// In en, this message translates to:
  /// **'Support PokeData with a voluntary donation'**
  String get whatsNewDonateSemantics;

  /// No description provided for @whatsNewHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Version history'**
  String get whatsNewHistoryTitle;

  /// No description provided for @whatsNewLatestBadge.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get whatsNewLatestBadge;

  /// No description provided for @whatsNewCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get whatsNewCloseButton;

  /// No description provided for @whatsNewEmptyFallback.
  ///
  /// In en, this message translates to:
  /// **'No version history available.'**
  String get whatsNewEmptyFallback;

  /// No description provided for @profileAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get profileAccountTitle;

  /// No description provided for @profileAccountManageHint.
  ///
  /// In en, this message translates to:
  /// **'Manage details, password, and sign out'**
  String get profileAccountManageHint;

  /// No description provided for @profileVersionSemantics.
  ///
  /// In en, this message translates to:
  /// **'View app version history'**
  String get profileVersionSemantics;

  /// No description provided for @pokemonOfTheDayBadge.
  ///
  /// In en, this message translates to:
  /// **'Pokémon of the day'**
  String get pokemonOfTheDayBadge;

  /// No description provided for @surpriseMeButton.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get surpriseMeButton;

  /// No description provided for @pokemonOfTheDayOpenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open Pokémon of the day, {name}'**
  String pokemonOfTheDayOpenSemantics(String name);

  /// No description provided for @surpriseMeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open a random Pokémon'**
  String get surpriseMeSemantics;

  /// No description provided for @surpriseMeFilteredButton.
  ///
  /// In en, this message translates to:
  /// **'Random from filter'**
  String get surpriseMeFilteredButton;

  /// No description provided for @surpriseMeFilteredSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open a random Pokémon from the active filters'**
  String get surpriseMeFilteredSemantics;

  /// Semantics and tooltip for the share button on Pokémon detail header
  ///
  /// In en, this message translates to:
  /// **'Share Pokémon'**
  String get pokemonShareButtonSemantics;

  /// Title of the Pokémon share bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Share Pokémon'**
  String get pokemonShareSheetTitle;

  /// Primary action to share the Pokémon visual PNG card
  ///
  /// In en, this message translates to:
  /// **'Share card'**
  String get pokemonShareCardAction;

  /// Secondary action to share the Pokémon link and message
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get pokemonShareLinkAction;

  /// Action to download the Pokémon visual PNG card on web
  ///
  /// In en, this message translates to:
  /// **'Download card (PNG)'**
  String get pokemonShareDownloadAction;

  /// Confirmation snackbar shown after downloading the Pokémon card PNG
  ///
  /// In en, this message translates to:
  /// **'Card downloaded!'**
  String get pokemonShareCardDownloaded;

  /// Tertiary action to copy the Pokémon URL to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get pokemonShareCopyLinkAction;

  /// Confirmation snackbar shown after copying the Pokémon link
  ///
  /// In en, this message translates to:
  /// **'Link copied!'**
  String get pokemonShareLinkCopied;

  /// Error message shown if sharing fails
  ///
  /// In en, this message translates to:
  /// **'Could not share right now. Try again.'**
  String get pokemonShareError;

  /// Share text for a Pokémon detail page
  ///
  /// In en, this message translates to:
  /// **'Check out {name} ({number}) on PokeData! {url}'**
  String pokemonShareMessage(String name, String number, String url);

  /// No description provided for @pokemonShareStatHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get pokemonShareStatHp;

  /// No description provided for @pokemonShareStatAtk.
  ///
  /// In en, this message translates to:
  /// **'ATK'**
  String get pokemonShareStatAtk;

  /// No description provided for @pokemonShareStatDef.
  ///
  /// In en, this message translates to:
  /// **'DEF'**
  String get pokemonShareStatDef;

  /// No description provided for @pokemonShareStatSpAtk.
  ///
  /// In en, this message translates to:
  /// **'SpA'**
  String get pokemonShareStatSpAtk;

  /// No description provided for @pokemonShareStatSpDef.
  ///
  /// In en, this message translates to:
  /// **'SpD'**
  String get pokemonShareStatSpDef;

  /// No description provided for @pokemonShareStatSpeed.
  ///
  /// In en, this message translates to:
  /// **'Spe'**
  String get pokemonShareStatSpeed;

  /// No description provided for @pokemonShareStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pokemonShareStatTotal;

  /// No description provided for @pokemonShareBranding.
  ///
  /// In en, this message translates to:
  /// **'PokeData · pokedata.kaique.site'**
  String get pokemonShareBranding;

  /// Floating install banner title on Android mobile web
  ///
  /// In en, this message translates to:
  /// **'Get PokeData on Google Play'**
  String get webInstallBannerAndroidTitle;

  /// Floating install banner subtitle on Android mobile web
  ///
  /// In en, this message translates to:
  /// **'Install the official app for quick access and the full experience.'**
  String get webInstallBannerAndroidSubtitle;

  /// Floating install banner CTA button on Android mobile web
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get webInstallBannerAndroidCta;

  /// Floating install banner title on iOS mobile web
  ///
  /// In en, this message translates to:
  /// **'Add PokeData to Home Screen'**
  String get webInstallBannerIosTitle;

  /// Floating install banner subtitle on iOS mobile web
  ///
  /// In en, this message translates to:
  /// **'Launch it like an app right from your iPhone or iPad home screen.'**
  String get webInstallBannerIosSubtitle;

  /// Floating install banner CTA button on iOS mobile web
  ///
  /// In en, this message translates to:
  /// **'How to install'**
  String get webInstallBannerIosCta;

  /// Tooltip and semantics label for dismissing the web install banner
  ///
  /// In en, this message translates to:
  /// **'Dismiss install banner'**
  String get webInstallBannerDismissSemantics;

  /// Bottom sheet title explaining how to add the web app to the iOS Home Screen
  ///
  /// In en, this message translates to:
  /// **'Install on iPhone or iPad'**
  String get iosPwaInstallSheetTitle;

  /// Bottom sheet subtitle explaining how to add the web app to the iOS Home Screen
  ///
  /// In en, this message translates to:
  /// **'Follow these steps in Safari (or your browser\'s Share menu) to add PokeData to your Home Screen.'**
  String get iosPwaInstallSheetSubtitle;

  /// Step 1 of iOS Add to Home Screen instructions
  ///
  /// In en, this message translates to:
  /// **'Tap the Share button in Safari or your browser toolbar.'**
  String get iosPwaInstallStep1;

  /// Step 2 of iOS Add to Home Screen instructions
  ///
  /// In en, this message translates to:
  /// **'Scroll down and tap \"Add to Home Screen\".'**
  String get iosPwaInstallStep2;

  /// Step 3 of iOS Add to Home Screen instructions
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add\" in the top-right corner.'**
  String get iosPwaInstallStep3;

  /// Primary dismiss button on the iOS Add to Home Screen instructions sheet
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get iosPwaInstallDoneButton;

  /// No description provided for @notificationsDailyGameLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge & streak'**
  String get notificationsDailyGameLabel;

  /// No description provided for @notificationsDailyGameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder when you haven\'t played today.'**
  String get notificationsDailyGameSubtitle;

  /// No description provided for @notificationsDiscoveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Discovery & re-engagement'**
  String get notificationsDiscoveryLabel;

  /// No description provided for @notificationsDiscoverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Occasional prompts to explore the Pokédex, regions, and favorites.'**
  String get notificationsDiscoverySubtitle;

  /// No description provided for @notificationsSupportLabel.
  ///
  /// In en, this message translates to:
  /// **'Support & review reminders'**
  String get notificationsSupportLabel;

  /// No description provided for @notificationsSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rare reminders to support the project or rate the app.'**
  String get notificationsSupportSubtitle;

  /// No description provided for @notificationsQuietHoursNote.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours: {startHour}:00–{endHour}:00 · up to {cap}/week'**
  String notificationsQuietHoursNote(String startHour, String endHour, int cap);

  /// No description provided for @notificationsQuietHoursSplitNote.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours: {startHour}:00–{endHour}:00 · daily challenge 1/day + up to {cap}/week for other tips'**
  String notificationsQuietHoursSplitNote(
    String startHour,
    String endHour,
    int cap,
  );

  /// No description provided for @notificationsDailyReminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder time'**
  String get notificationsDailyReminderTimeLabel;

  /// No description provided for @notificationsOpenSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Open system settings'**
  String get notificationsOpenSettingsButton;

  /// No description provided for @notificationsDailyOptInTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak alive!'**
  String get notificationsDailyOptInTitle;

  /// No description provided for @notificationsDailyOptInBody.
  ///
  /// In en, this message translates to:
  /// **'Would you like a daily reminder so you never miss the Who\'s That Pokémon challenge?'**
  String get notificationsDailyOptInBody;

  /// No description provided for @notificationsDailyOptInEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable reminders'**
  String get notificationsDailyOptInEnable;

  /// No description provided for @notificationsDailyOptInLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notificationsDailyOptInLater;

  /// No description provided for @notificationsWebUnsupportedMessage.
  ///
  /// In en, this message translates to:
  /// **'Scheduled notifications aren\'t available in the browser. Use the Android app to receive them.'**
  String get notificationsWebUnsupportedMessage;

  /// No description provided for @notificationsPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is disabled in system settings. Enable it on your device to receive reminders.'**
  String get notificationsPermissionDeniedMessage;

  /// No description provided for @notificationsChannelDailyGameName.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge'**
  String get notificationsChannelDailyGameName;

  /// No description provided for @notificationsChannelDailyGameDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminders for the daily challenge and game streak.'**
  String get notificationsChannelDailyGameDesc;

  /// No description provided for @notificationsChannelDiscoveryName.
  ///
  /// In en, this message translates to:
  /// **'Discovery & re-engagement'**
  String get notificationsChannelDiscoveryName;

  /// No description provided for @notificationsChannelDiscoveryDesc.
  ///
  /// In en, this message translates to:
  /// **'Occasional tips to explore the Pokédex and regions.'**
  String get notificationsChannelDiscoveryDesc;

  /// No description provided for @notificationsChannelSupportName.
  ///
  /// In en, this message translates to:
  /// **'Support & reviews'**
  String get notificationsChannelSupportName;

  /// No description provided for @notificationsChannelSupportDesc.
  ///
  /// In en, this message translates to:
  /// **'Occasional reminders to support or rate PokeData.'**
  String get notificationsChannelSupportDesc;

  /// No description provided for @notificationsDailyGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Who\'s that Pokémon today?'**
  String get notificationsDailyGameTitle;

  /// No description provided for @notificationsDailyGameBody.
  ///
  /// In en, this message translates to:
  /// **'Your daily challenge is ready! Play now to keep your streak going.'**
  String get notificationsDailyGameBody;

  /// No description provided for @notificationsReengagementTitle.
  ///
  /// In en, this message translates to:
  /// **'New discoveries await you'**
  String get notificationsReengagementTitle;

  /// No description provided for @notificationsReengagementBody.
  ///
  /// In en, this message translates to:
  /// **'Jump back into PokeData to explore Pokémon, evolutions, and regions.'**
  String get notificationsReengagementBody;

  /// No description provided for @notificationsDiscoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore something new in PokeData'**
  String get notificationsDiscoveryTitle;

  /// No description provided for @notificationsDiscoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Discover a different Pokémon or revisit a favorite region today.'**
  String get notificationsDiscoveryBody;

  /// No description provided for @notificationsSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying PokeData?'**
  String get notificationsSupportTitle;

  /// No description provided for @notificationsSupportBody.
  ///
  /// In en, this message translates to:
  /// **'The app is free and ad-free. If you\'d like to support it, visit the About page.'**
  String get notificationsSupportBody;

  /// No description provided for @notificationsReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate PokeData'**
  String get notificationsReviewTitle;

  /// No description provided for @notificationsReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Your review helps more trainers discover the app!'**
  String get notificationsReviewBody;

  /// Detail card title for full defensive type effectiveness matrix
  ///
  /// In en, this message translates to:
  /// **'Type effectiveness'**
  String get pokemonDetailTypeEffectiveness;

  /// Bucket label for 4x weakness
  ///
  /// In en, this message translates to:
  /// **'Super weak'**
  String get pokemonDetailEffectivenessQuadWeak;

  /// Bucket label for 2x weakness
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get pokemonDetailEffectivenessDoubleWeak;

  /// Bucket label for 0.5x resistance
  ///
  /// In en, this message translates to:
  /// **'Resistant'**
  String get pokemonDetailEffectivenessHalfResist;

  /// Bucket label for 0.25x resistance
  ///
  /// In en, this message translates to:
  /// **'Very resistant'**
  String get pokemonDetailEffectivenessQuarterResist;

  /// Bucket label for 0x immunity
  ///
  /// In en, this message translates to:
  /// **'Immune'**
  String get pokemonDetailEffectivenessImmune;

  /// No description provided for @pokemonStatsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pokemonStatsTotal;

  /// No description provided for @pokemonStatsViewBars.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get pokemonStatsViewBars;

  /// No description provided for @pokemonStatsViewRadar.
  ///
  /// In en, this message translates to:
  /// **'Radar'**
  String get pokemonStatsViewRadar;

  /// No description provided for @pokemonStatsLevelBase.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get pokemonStatsLevelBase;

  /// No description provided for @pokemonStatsLevel50.
  ///
  /// In en, this message translates to:
  /// **'Lv. 50'**
  String get pokemonStatsLevel50;

  /// No description provided for @pokemonStatsLevel100.
  ///
  /// In en, this message translates to:
  /// **'Lv. 100'**
  String get pokemonStatsLevel100;

  /// No description provided for @pokemonStatsAssumptions.
  ///
  /// In en, this message translates to:
  /// **'Min: 0 IV, 0 EV · Max: 31 IV, 252 EV · Neutral nature'**
  String get pokemonStatsAssumptions;

  /// No description provided for @evolutionTriggerFriendship.
  ///
  /// In en, this message translates to:
  /// **'Friendship'**
  String get evolutionTriggerFriendship;

  /// No description provided for @evolutionTriggerAffection.
  ///
  /// In en, this message translates to:
  /// **'Affection'**
  String get evolutionTriggerAffection;

  /// Evolution trigger: minimum beauty
  ///
  /// In en, this message translates to:
  /// **'Beauty {value}+'**
  String evolutionTriggerBeauty(Object value);

  /// Evolution trigger: knows move
  ///
  /// In en, this message translates to:
  /// **'Knows {move}'**
  String evolutionTriggerKnowsMove(Object move);

  /// Evolution trigger: knows move of type
  ///
  /// In en, this message translates to:
  /// **'Knows {type} move'**
  String evolutionTriggerKnowsMoveType(Object type);

  /// Evolution trigger: trade for specific species
  ///
  /// In en, this message translates to:
  /// **'Trade for {species}'**
  String evolutionTriggerTradeFor(Object species);

  /// Evolution trigger: near location
  ///
  /// In en, this message translates to:
  /// **'Near {location}'**
  String evolutionTriggerNearLocation(Object location);

  /// No description provided for @evolutionTriggerRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get evolutionTriggerRain;

  /// No description provided for @evolutionTriggerTurnUpsideDown.
  ///
  /// In en, this message translates to:
  /// **'Turn device upside down'**
  String get evolutionTriggerTurnUpsideDown;

  /// No description provided for @evolutionTriggerFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get evolutionTriggerFemale;

  /// No description provided for @evolutionTriggerMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get evolutionTriggerMale;

  /// No description provided for @evolutionTriggerAtkGtDef.
  ///
  /// In en, this message translates to:
  /// **'Atk > Def'**
  String get evolutionTriggerAtkGtDef;

  /// No description provided for @evolutionTriggerAtkEqDef.
  ///
  /// In en, this message translates to:
  /// **'Atk = Def'**
  String get evolutionTriggerAtkEqDef;

  /// No description provided for @evolutionTriggerAtkLtDef.
  ///
  /// In en, this message translates to:
  /// **'Atk < Def'**
  String get evolutionTriggerAtkLtDef;

  /// Evolution trigger: party contains species
  ///
  /// In en, this message translates to:
  /// **'Party has {species}'**
  String evolutionTriggerPartySpecies(Object species);

  /// Evolution trigger: party contains type
  ///
  /// In en, this message translates to:
  /// **'Party has {type} type'**
  String evolutionTriggerPartyType(Object type);

  /// No description provided for @evolutionTriggerAtDusk.
  ///
  /// In en, this message translates to:
  /// **'At dusk'**
  String get evolutionTriggerAtDusk;

  /// No description provided for @movesetTitle.
  ///
  /// In en, this message translates to:
  /// **'Moveset'**
  String get movesetTitle;

  /// No description provided for @movesetFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get movesetFilterAll;

  /// No description provided for @movesetFilterLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get movesetFilterLevel;

  /// No description provided for @movesetFilterMachine.
  ///
  /// In en, this message translates to:
  /// **'TM/HM'**
  String get movesetFilterMachine;

  /// No description provided for @movesetFilterEgg.
  ///
  /// In en, this message translates to:
  /// **'Egg'**
  String get movesetFilterEgg;

  /// No description provided for @movesetFilterTutor.
  ///
  /// In en, this message translates to:
  /// **'Tutor'**
  String get movesetFilterTutor;

  /// No description provided for @movesetFilterOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get movesetFilterOther;

  /// No description provided for @movesetBadgeLevelPrefix.
  ///
  /// In en, this message translates to:
  /// **'Lv.'**
  String get movesetBadgeLevelPrefix;

  /// No description provided for @movesetBadgeMachine.
  ///
  /// In en, this message translates to:
  /// **'TM'**
  String get movesetBadgeMachine;

  /// No description provided for @movesetBadgeEgg.
  ///
  /// In en, this message translates to:
  /// **'Egg'**
  String get movesetBadgeEgg;

  /// No description provided for @movesetBadgeTutor.
  ///
  /// In en, this message translates to:
  /// **'Tutor'**
  String get movesetBadgeTutor;

  /// No description provided for @movesetBadgeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get movesetBadgeOther;

  /// No description provided for @movesetStatPower.
  ///
  /// In en, this message translates to:
  /// **'Pow'**
  String get movesetStatPower;

  /// No description provided for @movesetStatAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Acc'**
  String get movesetStatAccuracy;

  /// No description provided for @movesetStatPp.
  ///
  /// In en, this message translates to:
  /// **'PP'**
  String get movesetStatPp;

  /// No description provided for @movesetDamagePhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get movesetDamagePhysical;

  /// No description provided for @movesetDamageSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get movesetDamageSpecial;

  /// No description provided for @movesetDamageStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get movesetDamageStatus;

  /// No description provided for @movesetShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} moves'**
  String movesetShowAll(int count);

  /// No description provided for @movesetShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get movesetShowLess;

  /// Section title for ability effect description
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get abilityEffectTitle;

  /// Short badge shown on Pokémon that have the ability as a hidden ability
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get abilityHiddenBadge;

  /// Count of Pokémon that can have the displayed ability
  ///
  /// In en, this message translates to:
  /// **'{count} Pokémon'**
  String abilityPokemonCount(int count);

  /// Button to load the next batch of Pokémon for an ability
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get abilityLoadMore;

  /// Empty state when an ability has no Pokémon
  ///
  /// In en, this message translates to:
  /// **'No Pokémon found for this ability.'**
  String get abilityEmptyPokemonList;

  /// Expands full ability effect text
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get abilityShowMore;

  /// Collapses full ability effect text
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get abilityShowLess;

  /// No description provided for @errorLoadMove.
  ///
  /// In en, this message translates to:
  /// **'Could not load move details.'**
  String get errorLoadMove;

  /// No description provided for @filterEggGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Egg group'**
  String get filterEggGroupTitle;

  /// No description provided for @filterAbilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Ability'**
  String get filterAbilityTitle;

  /// No description provided for @filterAbilitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search ability...'**
  String get filterAbilitySearchHint;

  /// No description provided for @filterAbilityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No abilities found'**
  String get filterAbilityEmpty;

  /// No description provided for @filterAbilityAny.
  ///
  /// In en, this message translates to:
  /// **'Any ability'**
  String get filterAbilityAny;

  /// No description provided for @filterSpecialCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterSpecialCategoryTitle;

  /// No description provided for @filterCategoryLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get filterCategoryLegendary;

  /// No description provided for @filterCategoryMythical.
  ///
  /// In en, this message translates to:
  /// **'Mythical'**
  String get filterCategoryMythical;

  /// No description provided for @filterCategoryUltraBeast.
  ///
  /// In en, this message translates to:
  /// **'Ultra Beast'**
  String get filterCategoryUltraBeast;

  /// No description provided for @sortBstDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest BST'**
  String get sortBstDesc;

  /// No description provided for @sortBstAsc.
  ///
  /// In en, this message translates to:
  /// **'Lowest BST'**
  String get sortBstAsc;

  /// No description provided for @sortHpDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest HP'**
  String get sortHpDesc;

  /// No description provided for @sortAttackDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest Attack'**
  String get sortAttackDesc;

  /// No description provided for @sortDefenseDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest Defense'**
  String get sortDefenseDesc;

  /// No description provided for @sortSpAtkDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest Sp. Atk'**
  String get sortSpAtkDesc;

  /// No description provided for @sortSpDefDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest Sp. Def'**
  String get sortSpDefDesc;

  /// No description provided for @sortSpeedDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest Speed'**
  String get sortSpeedDesc;

  /// No description provided for @filterTypesUpToTwoHint.
  ///
  /// In en, this message translates to:
  /// **'Select up to 2 types'**
  String get filterTypesUpToTwoHint;

  /// No description provided for @offlinePackTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Pokédex'**
  String get offlinePackTitle;

  /// No description provided for @offlinePackStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready offline'**
  String get offlinePackStatusReady;

  /// No description provided for @offlinePackStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get offlinePackStatusPaused;

  /// No description provided for @offlinePackStatusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get offlinePackStatusDownloading;

  /// No description provided for @offlinePackStatusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get offlinePackStatusError;

  /// No description provided for @offlinePackCoverage.
  ///
  /// In en, this message translates to:
  /// **'{cached} / {total} · {percent}%'**
  String offlinePackCoverage(int cached, int total, int percent);

  /// No description provided for @offlinePackIncludeDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Also download full details (slower)'**
  String get offlinePackIncludeDetailsLabel;

  /// No description provided for @offlinePackDownloadLabel.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get offlinePackDownloadLabel;

  /// No description provided for @offlinePackResumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get offlinePackResumeLabel;

  /// No description provided for @offlinePackPauseLabel.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get offlinePackPauseLabel;

  /// No description provided for @offlinePackRetryLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get offlinePackRetryLabel;

  /// No description provided for @offlinePackClearLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear pack'**
  String get offlinePackClearLabel;

  /// No description provided for @offlinePackBannerPrompt.
  ///
  /// In en, this message translates to:
  /// **'Download Pokédex for offline use'**
  String get offlinePackBannerPrompt;

  /// No description provided for @offlinePackBannerDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading offline pack… {percent}%'**
  String offlinePackBannerDownloading(int percent);

  /// No description provided for @offlinePackBannerDismissSemantics.
  ///
  /// In en, this message translates to:
  /// **'Dismiss offline download banner'**
  String get offlinePackBannerDismissSemantics;

  /// No description provided for @referenceDexMovesTitle.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get referenceDexMovesTitle;

  /// No description provided for @referenceDexItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get referenceDexItemsTitle;

  /// No description provided for @referenceDexAbilitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get referenceDexAbilitiesTitle;

  /// No description provided for @referenceDexSearchMovesHint.
  ///
  /// In en, this message translates to:
  /// **'Search moves...'**
  String get referenceDexSearchMovesHint;

  /// No description provided for @referenceDexSearchItemsHint.
  ///
  /// In en, this message translates to:
  /// **'Search items...'**
  String get referenceDexSearchItemsHint;

  /// No description provided for @referenceDexSearchAbilitiesHint.
  ///
  /// In en, this message translates to:
  /// **'Search abilities...'**
  String get referenceDexSearchAbilitiesHint;

  /// No description provided for @referenceDexEmptySearchMessage.
  ///
  /// In en, this message translates to:
  /// **'No results match your search.'**
  String get referenceDexEmptySearchMessage;

  /// No description provided for @referenceDexEmptyListMessage.
  ///
  /// In en, this message translates to:
  /// **'No entries found.'**
  String get referenceDexEmptyListMessage;

  /// No description provided for @referenceDexEffectTitle.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get referenceDexEffectTitle;

  /// No description provided for @referenceDexPowerLabel.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get referenceDexPowerLabel;

  /// No description provided for @referenceDexAccuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get referenceDexAccuracyLabel;

  /// No description provided for @referenceDexPpLabel.
  ///
  /// In en, this message translates to:
  /// **'PP'**
  String get referenceDexPpLabel;

  /// No description provided for @referenceDexPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get referenceDexPriorityLabel;

  /// No description provided for @referenceDexPhysicalLabel.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get referenceDexPhysicalLabel;

  /// No description provided for @referenceDexSpecialLabel.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get referenceDexSpecialLabel;

  /// No description provided for @referenceDexStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get referenceDexStatusLabel;

  /// No description provided for @referenceDexLearnedByTitle.
  ///
  /// In en, this message translates to:
  /// **'Learned by'**
  String get referenceDexLearnedByTitle;

  /// No description provided for @referenceDexHeldByTitle.
  ///
  /// In en, this message translates to:
  /// **'Held by'**
  String get referenceDexHeldByTitle;

  /// No description provided for @referenceDexCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get referenceDexCostLabel;

  /// No description provided for @referenceDexCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get referenceDexCategoryLabel;

  /// No description provided for @referenceDexFreeLabel.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get referenceDexFreeLabel;

  /// No description provided for @referenceDexNoPokemonMessage.
  ///
  /// In en, this message translates to:
  /// **'No Pokémon found.'**
  String get referenceDexNoPokemonMessage;

  /// No description provided for @referenceDexShowMoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get referenceDexShowMoreLabel;

  /// No description provided for @referenceDexShowLessLabel.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get referenceDexShowLessLabel;

  /// No description provided for @eggGroupMonster.
  ///
  /// In en, this message translates to:
  /// **'Monster'**
  String get eggGroupMonster;

  /// No description provided for @eggGroupWater1.
  ///
  /// In en, this message translates to:
  /// **'Water 1'**
  String get eggGroupWater1;

  /// No description provided for @eggGroupBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get eggGroupBug;

  /// No description provided for @eggGroupFlying.
  ///
  /// In en, this message translates to:
  /// **'Flying'**
  String get eggGroupFlying;

  /// No description provided for @eggGroupGround.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get eggGroupGround;

  /// No description provided for @eggGroupFairy.
  ///
  /// In en, this message translates to:
  /// **'Fairy'**
  String get eggGroupFairy;

  /// No description provided for @eggGroupPlant.
  ///
  /// In en, this message translates to:
  /// **'Grass'**
  String get eggGroupPlant;

  /// No description provided for @eggGroupHumanshape.
  ///
  /// In en, this message translates to:
  /// **'Human-Like'**
  String get eggGroupHumanshape;

  /// No description provided for @eggGroupWater3.
  ///
  /// In en, this message translates to:
  /// **'Water 3'**
  String get eggGroupWater3;

  /// No description provided for @eggGroupMineral.
  ///
  /// In en, this message translates to:
  /// **'Mineral'**
  String get eggGroupMineral;

  /// No description provided for @eggGroupIndeterminate.
  ///
  /// In en, this message translates to:
  /// **'Amorphous'**
  String get eggGroupIndeterminate;

  /// No description provided for @eggGroupWater2.
  ///
  /// In en, this message translates to:
  /// **'Water 2'**
  String get eggGroupWater2;

  /// No description provided for @eggGroupDitto.
  ///
  /// In en, this message translates to:
  /// **'Ditto'**
  String get eggGroupDitto;

  /// No description provided for @eggGroupDragon.
  ///
  /// In en, this message translates to:
  /// **'Dragon'**
  String get eggGroupDragon;

  /// No description provided for @eggGroupNoEggs.
  ///
  /// In en, this message translates to:
  /// **'No Eggs Discovered'**
  String get eggGroupNoEggs;

  /// No description provided for @pokemonStatsLevelMode.
  ///
  /// In en, this message translates to:
  /// **'By level'**
  String get pokemonStatsLevelMode;

  /// No description provided for @pokemonStatsLevelPrefix.
  ///
  /// In en, this message translates to:
  /// **'Lv.'**
  String get pokemonStatsLevelPrefix;

  /// No description provided for @pokemonStatsAssumptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculation parameters'**
  String get pokemonStatsAssumptionsTitle;

  /// No description provided for @pokemonStatsAssumptionsMin.
  ///
  /// In en, this message translates to:
  /// **'Min: 0 IV · 0 EV'**
  String get pokemonStatsAssumptionsMin;

  /// No description provided for @pokemonStatsAssumptionsMax.
  ///
  /// In en, this message translates to:
  /// **'Max: 31 IV · 252 EV'**
  String get pokemonStatsAssumptionsMax;

  /// No description provided for @pokemonStatsAssumptionsNature.
  ///
  /// In en, this message translates to:
  /// **'Neutral nature (1.0×)'**
  String get pokemonStatsAssumptionsNature;

  /// No description provided for @movesetSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search move...'**
  String get movesetSearchHint;

  /// No description provided for @movesetSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No moves match your search.'**
  String get movesetSearchEmpty;

  /// No description provided for @movesetSortByLevel.
  ///
  /// In en, this message translates to:
  /// **'Level · A–Z'**
  String get movesetSortByLevel;

  /// No description provided for @movesetSortAlpha.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get movesetSortAlpha;

  /// No description provided for @detailAbilitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get detailAbilitiesTitle;

  /// No description provided for @searchScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Search by...'**
  String get searchScopeTitle;

  /// No description provided for @searchScopePokemon.
  ///
  /// In en, this message translates to:
  /// **'Pokémon'**
  String get searchScopePokemon;

  /// No description provided for @searchScopePokemonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search by name or Pokédex number'**
  String get searchScopePokemonSubtitle;

  /// No description provided for @searchScopeMovesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Power, accuracy, type, and learners'**
  String get searchScopeMovesSubtitle;

  /// No description provided for @searchScopeItemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Effect, cost, and wild holders'**
  String get searchScopeItemsSubtitle;

  /// No description provided for @searchScopeAbilitiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Effect and Pokémon with each ability'**
  String get searchScopeAbilitiesSubtitle;

  /// No description provided for @filterSortPrefix.
  ///
  /// In en, this message translates to:
  /// **'Sort:'**
  String get filterSortPrefix;

  /// No description provided for @filterCategoryChipLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategoryChipLabel;

  /// No description provided for @notificationsOptInTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications?'**
  String get notificationsOptInTitle;

  /// No description provided for @notificationsOptInBody.
  ///
  /// In en, this message translates to:
  /// **'Get friendly reminders for the daily challenge, featured Pokémon, and app updates. No spam.'**
  String get notificationsOptInBody;

  /// No description provided for @notificationsOptInEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationsOptInEnable;

  /// No description provided for @notificationsOptInLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notificationsOptInLater;

  /// No description provided for @filterMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get filterMoveTitle;

  /// No description provided for @filterMoveSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search move...'**
  String get filterMoveSearchHint;

  /// No description provided for @filterMoveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No moves found'**
  String get filterMoveEmpty;

  /// No description provided for @filterMoveAny.
  ///
  /// In en, this message translates to:
  /// **'Any move'**
  String get filterMoveAny;

  /// No description provided for @filterItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get filterItemTitle;

  /// No description provided for @filterItemSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search item...'**
  String get filterItemSearchHint;

  /// No description provided for @filterItemEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get filterItemEmpty;

  /// No description provided for @filterItemAny.
  ///
  /// In en, this message translates to:
  /// **'Any item'**
  String get filterItemAny;

  /// No description provided for @movesetFilterZMove.
  ///
  /// In en, this message translates to:
  /// **'Z-Move'**
  String get movesetFilterZMove;

  /// No description provided for @movesetFilterGMax.
  ///
  /// In en, this message translates to:
  /// **'G-Max'**
  String get movesetFilterGMax;

  /// No description provided for @movesetBadgeZMove.
  ///
  /// In en, this message translates to:
  /// **'Z-Move'**
  String get movesetBadgeZMove;

  /// No description provided for @movesetBadgeGMax.
  ///
  /// In en, this message translates to:
  /// **'G-Max'**
  String get movesetBadgeGMax;

  /// No description provided for @movesDexCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get movesDexCategoryAll;

  /// No description provided for @movesDexCategoryZMoves.
  ///
  /// In en, this message translates to:
  /// **'Z-Moves'**
  String get movesDexCategoryZMoves;

  /// No description provided for @movesDexCategoryGMax.
  ///
  /// In en, this message translates to:
  /// **'G-Max'**
  String get movesDexCategoryGMax;

  /// No description provided for @movesDexCategoryMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get movesDexCategoryMax;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
