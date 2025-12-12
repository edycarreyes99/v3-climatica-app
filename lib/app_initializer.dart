import 'package:v3_climatica_app/core/enums/country_code_enum.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class AppInitializer {
  /// Executes the app’s initial configuration.
  static Future<void> initializeAppSettings(String countryIsoAlpha2Code) async {
    try {
      // Get SharedPreferences instance
      final authPrefs = await AuthPreferences.getInstance();

      // Determine if the app should run in global mode
      bool isGlobal = countryIsoAlpha2Code.toUpperCase() != CountryCodeEnum.GT.value;

      // Save the value in SharedPreferences
      await authPrefs.setIsGlobalAPP(isGlobal);
    } catch (e) {
      // Handle initialization errors if needed
    }
  }
}
