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
  String get splashScreenStartingApp => 'Initializing the application…';
}
