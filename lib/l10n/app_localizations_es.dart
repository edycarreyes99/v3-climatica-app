// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get shiftErrorCodeActive =>
      'There is already a turn that is open, you cannot start another one.';

  @override
  String get shiftErrorCodeClosed => 'Shift is already closed.';

  @override
  String get shiftErrorCodeInvalidUser =>
      'The user cannot close the selected shift.';

  @override
  String get recordSavedSuccessfully =>
      'The changes have been saved successfully.';

  @override
  String get confirmLogout => 'Are you sure you want to logout?';

  @override
  String get orderLoaded => 'The order has been loaded successfully.';

  @override
  String get authenticationErrorCodeInvalidUser => 'Invalid user.';

  @override
  String get authenticationErrorCodeUserSuspended =>
      'User has been deactivated, can\'t login';

  @override
  String get authenticationErrorCodeUserPasswordIncorrect =>
      'Username or password are incorrect.';

  @override
  String get orderErrorCodePeriodClosed =>
      'The accounting period is closed, this action cannot be executed.';

  @override
  String get orderErrorCodeShiftClosed => 'Shift is closed.';
}
