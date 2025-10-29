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

  Future<void> saveSession(String token, {DateTime? expiresAt}) async {
    await _prefs.setString(_keyToken, token);

  }

  // remove session info
  Future<void> clearSession() async {
    await _prefs.remove(_keyToken);
  }

  // get session info
  UserSession? getSession() {
    final token = _prefs.getString(_keyToken);

    if (token == null || token.isEmpty) return null;

    return UserSession(token: token);
  }

  bool isSessionValid() {
    final session = getSession();
    if (session == null) return false;

    return session.token.isNotEmpty;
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
