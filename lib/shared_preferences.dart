import 'package:shared_preferences/shared_preferences.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';

// UserSession Model
class UserSession {
  final String token;

  UserSession({required this.token});
}

// Class for managing SharedPreferences (AuthPreferences)
class AuthPreferences {
  static const String _keyToken = 'token';
  static const String _keyIsGlobalAPP = 'isGlobalAPP';
  static const String _keyOmitOnboarding = 'omitOnboarding';
  static const String _keyinitialSyncCompleted = 'initialSyncCompleted';
  static const String _keyUserId = 'userId';
  static const String _keyUserType = 'userType';

  final SharedPreferences _prefs;

  // Private constructor to use an already created instance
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
    await clearOmitBoarding(); //remove omit info
    await clearInitialSyncCompleted(); //remove
    await _prefs.remove(_keyToken); //Remove session info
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

  /// Sets the value of omitOboarding
  Future<void> setOmitOnboarding(bool value) async {
    await _prefs.setBool(_keyOmitOnboarding, value);
  }

  /// get omitOnboarding value
  bool getOmitOnboarding() {
    return _prefs.getBool(_keyOmitOnboarding) ?? false;
  }

  /// Delete the value of isGlobalAPP
  Future<void> clearOmitBoarding() async {
    await _prefs.remove(_keyOmitOnboarding);
  }

  /// Sets the value of omitOboarding
  Future<void> setInitialSyncCompleted(bool value) async {
    await _prefs.setBool(_keyinitialSyncCompleted, value);
  }

  /// get omitOnboarding value
  bool getInitialSyncCompleted() {
    return _prefs.getBool(_keyinitialSyncCompleted) ?? false;
  }

  /// Delete the value of isGlobalAPP
  Future<void> clearInitialSyncCompleted() async {
    await _prefs.remove(_keyinitialSyncCompleted);
  }

  /// Sets the value of userId
  Future<void> setUserId(int value) async {
    await _prefs.setInt(_keyUserId, value);
  }

  /// get userId value
  int? getUserId() {
    return _prefs.getInt(_keyUserId);
  }

  /// Sets the value of userType
  Future<void> setUserType(UserTypeEnum userType) async {
    await _prefs.setInt(_keyUserType, userType.value);
  }

  /// get userType value
  UserTypeEnum? getUserType() {
    final userTypeValue = _prefs.getInt(_keyUserType);
    if (userTypeValue == null) return null;
    return UserTypeEnum.fromValue(userTypeValue);
  }
}
