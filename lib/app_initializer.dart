import 'package:devicelocale/devicelocale.dart';
import 'package:v3_climatica_app/core/enums/country_code_enum.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class AppInitializer {
  /// Executes the app’s initial configuration.
  static Future<void> initializeAppSettings({String? countryIsoAlpha2Code}) async {
    try {
      // Get SharedPreferences instance
      final authPrefs = await AuthPreferences.getInstance();
      final isSessionValid = authPrefs.isSessionValid();

      // Validate if the session is valid
      if (isSessionValid) {
        return;
      }

      // Gets the system locale, e.g., "es_GT"
      String? locale = await Devicelocale.currentLocale;

      // Extracts the country code (if available)
      String countryCode = ""; // default value
      if (locale != null && locale.contains('_')) {
        countryCode = locale.split('_').last;
      } else if (locale != null && locale.contains('-')) {
        countryCode = locale.split('-').last;
      }

      // Determine if the app should run in global mode
      bool isGlobal = countryCode.toUpperCase() != CountryCodeEnum.GT.value;

      // Save the value in SharedPreferences
      await authPrefs.setIsGlobalAPP(isGlobal);
    } catch (e) {
      // Handle initialization errors if needed
    }
  }
}
