import 'package:devicelocale/devicelocale.dart';
import 'package:v3_climatica_app/core/enums/country_code_enum.dart';
import 'package:v3_climatica_app/shared_preferences.dart';

class AppInitializer {
  /// Executes the app’s initial configuration.
  static Future<void> initializeAppSettings() async {
    try {
      // Gets the system locale, e.g., "es_GT"
      String? locale = await Devicelocale.currentLocale;

      // Extracts the country code (if available)
      String countryCode = ""; // default value
      if (locale != null && locale.contains('_')) {
        countryCode = locale.split('_').last;
      } else if (locale != null && locale.contains('-')) {
        countryCode = locale.split('-').last;
      }

      // Get SharedPreferences instance
      final authPrefs = await AuthPreferences.getInstance();

      // Determine if the app should run in global mode
      bool isGlobal = countryCode.toUpperCase() != CountryCodeEnum.GT.value;

      print('AppInitializer: Locale=$locale, CountryCode=$countryCode, isGlobal=$isGlobal');
      // Save the value in SharedPreferences
      await authPrefs.setIsGlobalAPP(isGlobal);
      
    } catch (e) {
      // Handle initialization errors if needed
    }
  }
}
