import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/locator.dart';

class LocaleProvider extends ChangeNotifier {
  final authPrefs = locator<AuthPreferences>();

  Locale _locale = const Locale('es'); // default
  Locale get locale => _locale;

  void loadlocale() {
    final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
    loadSaveLocale(systemLocale);
  }

  void loadSaveLocale(Locale systemLocale) {
    final saved = authPrefs.getLocale();

    if (saved != null) {
      _locale = Locale(saved);
    } else {
      if (_isSupported(systemLocale.languageCode)) {
        _locale = Locale(systemLocale.languageCode);
      } else {
        _locale = const Locale('es');
      }
    }

    notifyListeners();
  }

  void setLocale(String languageCode) {
    _locale = Locale(languageCode);
    authPrefs.saveLocale(languageCode);
    notifyListeners();
  }
  
  bool _isSupported(String code) {
    return ['es', 'en'].contains(code);
  }
}
