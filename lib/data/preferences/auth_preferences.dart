import 'package:shared_preferences/shared_preferences.dart';

// UserSession Model
class UserSession {
  final String token;

  UserSession({required this.token});
}

// Class for managing SharedPreferences (AuthPreferences)
class AuthPreferences {
  static const String _keyToken = 'token';
  static const String _keyIsGlobalAPP = 'isGlobalAPP';
  static const String _keyinitialSyncCompleted = 'initialSyncCompleted';
  static const String _keyUserId = 'userId';
  static const String _keylocale = 'locale';
  static const String _keyCountryId = 'countryId';
  static const String _firstLaunch = 'firstLaunch';
  static const String _deviceUUID = 'deviceUUID';
  static const String _adId = 'adId';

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
    await clearInitialSyncCompleted(); //remove initial sync info
    await clearkeyUserId(); // remove userId info
    await clearKeyCountryId(); // remove countryId info
    await clearLocale();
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

  Future<void> clearkeyUserId() async {
    await _prefs.remove(_keyUserId);
  }

  /// Sets the value of countryId
  Future<void> setCountryId(int value) async {
    await _prefs.setInt(_keyCountryId, value);
  }
  
  /// get countryId value
  int? getCountryId() {
    return _prefs.getInt(_keyCountryId);
  }

  Future<void> clearKeyCountryId() async {
    await _prefs.remove(_keyCountryId);
  }

  Future<void> saveLocale(String code) async {
    await _prefs.setString(_keylocale, code);
  }

  String? getLocale() {
    return _prefs.getString(_keylocale);
  }

  Future<void> clearLocale() async {
    await _prefs.remove(_keylocale);
  }

  bool getIsFirstLaunch() {
    return _prefs.getBool(_firstLaunch) == null;
  }

  Future<void> setIsFirstLaunch(bool value) async {
    await _prefs.setBool(_firstLaunch, value);
  }

  String? getDeviceUUID() {
    return _prefs.getString(_deviceUUID);
  }

  Future<void> setDeviceUUID(String uuid) async {
    await _prefs.setString(_deviceUUID, uuid);
  }

  String? getAdId() {
    return _prefs.getString(_adId);
  }

  Future<void> setAdId(String adId) async {
    await _prefs.setString(_adId, adId);
  }
}
