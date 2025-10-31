// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get recordSavedSuccessfully => 'The changes have been saved successfully.';

  @override
  String get authenticationErrorCodeInvalidUser => 'Invalid user.';

  @override
  String get authenticationErrorCodeUserSuspended => 'User has been deactivated, can\'t login.';

  @override
  String get authenticationErrorCodeUserPasswordIncorrect => 'Username or password are incorrect.';

  @override
  String get confirmLogout => 'Are you sure you want to logout?';

  @override
  String get retry => 'Retry';

  @override
  String get exit => 'Exit';

  @override
  String get connectionError => 'Connection Error';

  @override
  String get noInternet => 'No Internet';

  @override
  String get noInternetMessage => 'No internet connection detected. Please connect and restart the app.';

  @override
  String get serverErrorMessage => 'There was a problem connecting to the server. Would you like to retry or exit the app?';

  @override
  String get splashScreenStartingApp => 'Starting application...';

  @override
  String get splashScreenCheckingConnection => 'Checking internet connection...';

  @override
  String get splashScreenNoInternetConnection => 'No internet connection.';

  @override
  String get splashScreenPreparingSync => 'Preparing synchronization...';

  @override
  String get splashScreenSyncingCountries => 'Loading countries...';

  @override
  String get splashScreenCountriesLoaded => 'Countries loaded successfully!';

  @override
  String get splashScreenSyncError => 'Error connecting to server.';

  @override
  String get splashScreenAllSynced => 'All catalogs synchronized successfully!';

  @override
  String get splashScreenValidatingSession => 'Validating session...';
}
