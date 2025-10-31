import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @recordSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'The changes have been saved successfully.'**
  String get recordSavedSuccessfully;

  /// No description provided for @authenticationErrorCodeInvalidUser.
  ///
  /// In en, this message translates to:
  /// **'Invalid user.'**
  String get authenticationErrorCodeInvalidUser;

  /// No description provided for @authenticationErrorCodeUserSuspended.
  ///
  /// In en, this message translates to:
  /// **'User has been deactivated, can\'t login.'**
  String get authenticationErrorCodeUserSuspended;

  /// No description provided for @authenticationErrorCodeUserPasswordIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Username or password are incorrect.'**
  String get authenticationErrorCodeUserPasswordIncorrect;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get confirmLogout;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get connectionError;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No Internet'**
  String get noInternet;

  /// No description provided for @noInternetMessage.
  ///
  /// In en, this message translates to:
  /// **'No internet connection detected. Please connect and restart the app.'**
  String get noInternetMessage;

  /// No description provided for @serverErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'There was a problem connecting to the server. Would you like to retry or exit the app?'**
  String get serverErrorMessage;

  /// No description provided for @splashScreenStartingApp.
  ///
  /// In en, this message translates to:
  /// **'Starting application...'**
  String get splashScreenStartingApp;

  /// No description provided for @splashScreenCheckingConnection.
  ///
  /// In en, this message translates to:
  /// **'Checking internet connection...'**
  String get splashScreenCheckingConnection;

  /// No description provided for @splashScreenNoInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get splashScreenNoInternetConnection;

  /// No description provided for @splashScreenPreparingSync.
  ///
  /// In en, this message translates to:
  /// **'Preparing synchronization...'**
  String get splashScreenPreparingSync;

  /// No description provided for @splashScreenSyncingCountries.
  ///
  /// In en, this message translates to:
  /// **'Loading countries...'**
  String get splashScreenSyncingCountries;

  /// No description provided for @splashScreenCountriesLoaded.
  ///
  /// In en, this message translates to:
  /// **'Countries loaded successfully!'**
  String get splashScreenCountriesLoaded;

  /// No description provided for @splashScreenSyncError.
  ///
  /// In en, this message translates to:
  /// **'Error connecting to server.'**
  String get splashScreenSyncError;

  /// No description provided for @splashScreenAllSynced.
  ///
  /// In en, this message translates to:
  /// **'All catalogs synchronized successfully!'**
  String get splashScreenAllSynced;

  /// No description provided for @splashScreenValidatingSession.
  ///
  /// In en, this message translates to:
  /// **'Validating session...'**
  String get splashScreenValidatingSession;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
