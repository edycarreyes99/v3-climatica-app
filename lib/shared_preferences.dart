// Modelo UserSession similar a Kotlin data class
import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  final String token;

  UserSession({required this.token});
}

// Clase para manejar SharedPreferences (AuthPreferences)
class AuthPreferences {
  static const String _keyToken = 'token';
  static const String _keyIsGlobalAPP = 'isGlobalAPP';

  final SharedPreferences _prefs;

  // Constructor privado para usar instancia ya creada
  AuthPreferences._(this._prefs);

  static Future<AuthPreferences> getInstance() async {
    final prefs = await SharedPreferences.getInstance();
    return AuthPreferences._(prefs);
  }

  Future<void> saveSession() async {
    await _prefs.setString(_keyToken, "");
  }

  // Limpiar sesión (logout)
  Future<void> clearSession() async {
    await _prefs.remove(_keyToken);
  }

  // Obtener sesión
  UserSession? getSession() {
    final token = _prefs.getString(_keyToken);

    if (token == null) {
      return null;
    }

    return UserSession(token: token);
  }

  /// Sets the value of isGlobalAPP
  Future<void> setIsGlobalAPP(bool value) async {
    await _prefs.setBool(_keyIsGlobalAPP, value);
  }

  /// Gets the value of isGlobalAPP (default `false`)
  bool getIsGlobalAPP() {
    return _prefs.getBool(_keyIsGlobalAPP) ?? false;
  }

  /// Delete the value of isGlobalAPP
  Future<void> clearIsGlobalAPP() async {
    await _prefs.remove(_keyIsGlobalAPP);
  }
}
