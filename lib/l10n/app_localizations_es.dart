// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get recordSavedSuccessfully => 'Los cambios se han guardado correctamente.';

  @override
  String get authenticationErrorCodeInvalidUser => 'Usuario inválido.';

  @override
  String get authenticationErrorCodeUserSuspended => 'La usuario ha sido desactivada, no puede iniciar sesión.';

  @override
  String get authenticationErrorCodeUserPasswordIncorrect => 'El nombre de usuario o la contraseña son incorrectos.';

  @override
  String get confirmLogout => '¿Estás segura de que quieres cerrar sesión?';

  @override
  String get splashScreenStartingApp => 'Iniciando la aplicación...';
}
