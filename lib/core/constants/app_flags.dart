class AppFlags {
  static const _path = 'assets/flags';

    static const Map<String, String> flags = {
    'ni': '$_path/ni.svg', // Nicaragua
    'hn': '$_path/hn.svg', // Honduras
    'gt': '$_path/gt.svg', // Guatemala
    'ec': '$_path/ec.svg', // Ecuador
    'sv': '$_path/sv.svg', // El Salvador
    'cr': '$_path/cr.svg', // Costa Rica
    'py': '$_path/py.svg', // Paraguay
    'pa': '$_path/pa.svg', // Panamá
    'do': '$_path/do.svg', // República Dominicana
  };

  static String? getFlag(String code) {
    final normalized = code.toLowerCase();
    return flags[normalized];
  }
}