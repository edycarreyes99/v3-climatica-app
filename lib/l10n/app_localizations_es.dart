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
  String get authenticationErrorCodeUserSuspended => 'La usuaria ha sido desactivada, no puede iniciar sesión.';

  @override
  String get authenticationErrorCodeUserPasswordIncorrect => 'El nombre de usuario o la contraseña son incorrectos.';

  @override
  String get confirmLogout => '¿Estás segura de que quieres cerrar sesión?';

  @override
  String get retry => 'Reintentar';

  @override
  String get exit => 'Salir';

  @override
  String get connectionError => 'Error de conexión';

  @override
  String get noInternet => 'Sin conexión a internet';

  @override
  String get noInternetMessage => 'No se ha detectado conexión a internet. Conéctate y reinicia la aplicación.';

  @override
  String get serverErrorMessage => 'Hubo un problema al conectar con el servidor. ¿Quieres reintentar o salir de la aplicación?';

  @override
  String get splashScreenStartingApp => 'Iniciando aplicación...';

  @override
  String get splashScreenCheckingConnection => 'Verificando conexión a internet...';

  @override
  String get splashScreenNoInternetConnection => 'Sin conexión a internet.';

  @override
  String get splashScreenPreparingSync => 'Preparando sincronización...';

  @override
  String get splashScreenSyncingCountries => 'Cargando países...';

  @override
  String get splashScreenCountriesLoaded => '¡Países cargados correctamente!';

  @override
  String get splashScreenSyncError => 'Error al conectar con el servidor.';

  @override
  String get splashScreenAllSynced => '¡Todos los catálogos se sincronizaron correctamente!';

  @override
  String get splashScreenValidatingSession => 'Validando sesión...';
}
