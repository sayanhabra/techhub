import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
  ];

  /// Application brand name
  ///
  /// In en, this message translates to:
  /// **'TechHub+'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your Everyday Digital Toolkit.'**
  String get tagline;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @bengali.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get bengali;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get hindi;

  /// No description provided for @designSystemPreview.
  ///
  /// In en, this message translates to:
  /// **'Design System Preview'**
  String get designSystemPreview;

  /// No description provided for @typographyTitle.
  ///
  /// In en, this message translates to:
  /// **'Typography Scale'**
  String get typographyTitle;

  /// No description provided for @colorPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand Color Palette'**
  String get colorPaletteTitle;

  /// No description provided for @buttonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buttons & Feedback'**
  String get buttonsTitle;

  /// No description provided for @inputsTitle.
  ///
  /// In en, this message translates to:
  /// **'Text Fields'**
  String get inputsTitle;

  /// No description provided for @cardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cards & States'**
  String get cardsTitle;

  /// No description provided for @primaryButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Action'**
  String get primaryButtonLabel;

  /// No description provided for @secondaryButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Secondary Action'**
  String get secondaryButtonLabel;

  /// No description provided for @inputHint.
  ///
  /// In en, this message translates to:
  /// **'Search tools, PDFs, or calculators'**
  String get inputHint;

  /// No description provided for @inputLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Input'**
  String get inputLabel;

  /// No description provided for @sampleCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline PDF & Image Suite'**
  String get sampleCardTitle;

  /// No description provided for @sampleCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fast, private on-device processing with zero uploads.'**
  String get sampleCardSubtitle;

  /// No description provided for @emptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent items yet'**
  String get emptyStateTitle;

  /// No description provided for @emptyStateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tools you open or favorite will appear here for quick access.'**
  String get emptyStateSubtitle;

  /// No description provided for @initializingApp.
  ///
  /// In en, this message translates to:
  /// **'Preparing your toolkit...'**
  String get initializingApp;

  /// No description provided for @initializationErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not start TechHub+'**
  String get initializationErrorTitle;

  /// No description provided for @initializationErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Local settings failed to load. Please retry.'**
  String get initializationErrorSubtitle;

  /// No description provided for @welcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeGreeting;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fast, privacy-first tools ready on your device'**
  String get welcomeSubtitle;

  /// No description provided for @notificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications will be available in a future release.'**
  String get notificationsUnavailable;

  /// No description provided for @featuredBannerBadge.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE-FIRST'**
  String get featuredBannerBadge;

  /// No description provided for @featuredBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Private Mobile Toolbox'**
  String get featuredBannerTitle;

  /// No description provided for @featuredBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PDF, image, QR, and everyday utilities designed to run locally without uploads.'**
  String get featuredBannerSubtitle;

  /// No description provided for @exploreTools.
  ///
  /// In en, this message translates to:
  /// **'Explore Tools'**
  String get exploreTools;

  /// No description provided for @popularTools.
  ///
  /// In en, this message translates to:
  /// **'Popular Tools'**
  String get popularTools;

  /// No description provided for @toolCategories.
  ///
  /// In en, this message translates to:
  /// **'Tool Categories'**
  String get toolCategories;

  /// No description provided for @recentlyUsed.
  ///
  /// In en, this message translates to:
  /// **'Recently Used'**
  String get recentlyUsed;

  /// No description provided for @noRecentToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent tools yet'**
  String get noRecentToolsTitle;

  /// No description provided for @noRecentToolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tools you run will appear here once utility engines arrive in Phase 7.'**
  String get noRecentToolsSubtitle;

  /// No description provided for @premiumPromoTitle.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ Pro (Coming Soon)'**
  String get premiumPromoTitle;

  /// No description provided for @premiumPromoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI tools, cloud sync, and ad-free pro packs will launch after core utilities.'**
  String get premiumPromoSubtitle;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get learnMore;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @searchToolsHint.
  ///
  /// In en, this message translates to:
  /// **'Search PDF, image, QR, or smart tools...'**
  String get searchToolsHint;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @recentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently Added'**
  String get recentlyAdded;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching tools'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or clear the active category filter.'**
  String get emptySearchSubtitle;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @demoCatalogNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview catalog — live backend sync starts in Phase 6.'**
  String get demoCatalogNotice;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineReady;

  /// No description provided for @onlineRequired.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineRequired;

  /// No description provided for @premiumLabel.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get premiumLabel;

  /// No description provided for @previewNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Tool Execution Coming Soon'**
  String get previewNoticeTitle;

  /// No description provided for @previewNoticeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is a UI shell preview. Local utility engines and backend APIs will be wired in upcoming phases.'**
  String get previewNoticeSubtitle;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @toolNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Tool not found'**
  String get toolNotFoundTitle;

  /// No description provided for @toolNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The requested tool link is unavailable or invalid.'**
  String get toolNotFoundSubtitle;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorite tools yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon on any tool card to keep it handy here.'**
  String get favoritesEmptySubtitle;

  /// No description provided for @browseTools.
  ///
  /// In en, this message translates to:
  /// **'Browse Tools'**
  String get browseTools;

  /// No description provided for @favoritesPreviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview mode: favorites are stored in memory until offline cache and account sync are added.'**
  String get favoritesPreviewNotice;

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavorites;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get addedToFavorites;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// No description provided for @guestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Using TechHub+ locally without an account'**
  String get guestSubtitle;

  /// No description provided for @accountSignInPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Account & Sync'**
  String get accountSignInPlaceholder;

  /// No description provided for @accountSignInComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Sign-in and cloud backup will be available in Phase 5.'**
  String get accountSignInComingSoon;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @aboutTechHub.
  ///
  /// In en, this message translates to:
  /// **'About TechHub+'**
  String get aboutTechHub;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0 (Shell Preview)'**
  String get appVersionLabel;

  /// No description provided for @privacySummary.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ processes local files on your device wherever possible. Online features (such as AI tools and cloud sync) will request explicit action when integrated.'**
  String get privacySummary;

  /// No description provided for @termsSummary.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ utilities are provided for everyday productivity. Licensed media, offers, and recovery guides follow platform storage rules and copyright policies.'**
  String get termsSummary;

  /// No description provided for @aboutSummary.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ brings PDF tools, image utilities, QR tools, calculators, guides, and optional AI utilities together in one clean, privacy-focused app.'**
  String get aboutSummary;

  /// No description provided for @pageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFoundTitle;

  /// No description provided for @pageNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The requested route does not exist in TechHub+.'**
  String get pageNotFoundSubtitle;

  /// No description provided for @catPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF Tools'**
  String get catPdf;

  /// No description provided for @catImage.
  ///
  /// In en, this message translates to:
  /// **'Image Tools'**
  String get catImage;

  /// No description provided for @catQr.
  ///
  /// In en, this message translates to:
  /// **'QR & Barcode'**
  String get catQr;

  /// No description provided for @catEveryday.
  ///
  /// In en, this message translates to:
  /// **'Smart Tools'**
  String get catEveryday;

  /// No description provided for @catGuides.
  ///
  /// In en, this message translates to:
  /// **'Guides'**
  String get catGuides;

  /// No description provided for @catAi.
  ///
  /// In en, this message translates to:
  /// **'AI Utilities'**
  String get catAi;

  /// No description provided for @toolsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tools'**
  String toolsCount(int count);

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @welcomeBackAuth.
  ///
  /// In en, this message translates to:
  /// **'Sign in to TechHub+'**
  String get welcomeBackAuth;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Access cloud sync, AI credits, and your saved tools.'**
  String get loginSubtitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a free TechHub+ account using your email.'**
  String get registerSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get fullNameHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign In'**
  String get alreadyHaveAccount;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'New to TechHub+? Create Account'**
  String get noAccountYet;

  /// No description provided for @agreeTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms & Conditions and Privacy Policy.'**
  String get agreeTermsLabel;

  /// No description provided for @mustAgreeTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms & Conditions and Privacy Policy.'**
  String get mustAgreeTerms;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get fullNameRequired;

  /// No description provided for @fullNameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters.'**
  String get fullNameMinLength;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You can continue using offline tools as a guest after logging out.'**
  String get logoutConfirmMessage;

  /// No description provided for @loggedOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Signed out safely.'**
  String get loggedOutMessage;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account Permanently?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your TechHub+ account and all synced cloud data.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @accountDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account and synced data have been deleted.'**
  String get accountDeletedMessage;

  /// No description provided for @authenticatedStatus.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get authenticatedStatus;

  /// No description provided for @guestModeBadge.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestModeBadge;

  /// No description provided for @memberBadge.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get memberBadge;

  /// No description provided for @accountDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get accountDetailsTitle;

  /// No description provided for @accountEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmailLabel;

  /// No description provided for @accountRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Role'**
  String get accountRoleLabel;

  /// No description provided for @sessionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get sessionExpiredMessage;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailConflict.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get authEmailConflict;

  /// No description provided for @authRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again.'**
  String get authRateLimited;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable. Check your connection and retry.'**
  String get authNetworkError;

  /// No description provided for @authGenericError.
  ///
  /// In en, this message translates to:
  /// **'Authentication could not be completed. Please try again.'**
  String get authGenericError;

  /// No description provided for @welcomeUserGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String welcomeUserGreeting(String name);

  /// No description provided for @featuredTools.
  ///
  /// In en, this message translates to:
  /// **'Featured Tools'**
  String get featuredTools;

  /// No description provided for @hybridMode.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get hybridMode;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMore;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResultsTitle;

  /// No description provided for @noToolsAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'No tools available'**
  String get noToolsAvailableTitle;

  /// No description provided for @noToolsAvailableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The catalog is currently empty. Pull down or retry to check again.'**
  String get noToolsAvailableSubtitle;

  /// No description provided for @catalogLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to load catalog'**
  String get catalogLoadErrorTitle;

  /// No description provided for @toolDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tool Details'**
  String get toolDetailsTitle;

  /// No description provided for @minAppVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum App Version'**
  String get minAppVersionLabel;

  /// No description provided for @executionModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Execution Mode'**
  String get executionModeLabel;

  /// No description provided for @featuredTagLabel.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featuredTagLabel;

  /// No description provided for @clientSearchNotice.
  ///
  /// In en, this message translates to:
  /// **'Connected to live catalog; search filters fetched tools by name and description.'**
  String get clientSearchNotice;

  /// No description provided for @favoritesSyncDeferredNotice.
  ///
  /// In en, this message translates to:
  /// **'Favorite syncing with your TechHub+ account will arrive in a future phase.'**
  String get favoritesSyncDeferredNotice;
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
      <String>['bn', 'en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
