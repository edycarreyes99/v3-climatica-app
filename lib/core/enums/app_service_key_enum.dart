enum AppServiceKey {
  forecast("FORECAST"),
  earlyAlerts("EARLY_ALERTS"),
  sowingCalendar("SOWING_CALENDAR"),
  library("LIBRARY"),
  soilDescriptor("SOIL_DESCRIPTOR"),
  climateMap("CLIMATE_MAP"),
  riskScore("RISK_SCORE"),
  marketPlace("MARKET_PLACE");

  final String value;
  const AppServiceKey(this.value);

  static AppServiceKey? fromNameKey(String nameKey) {
    for (final k in AppServiceKey.values) {
      if (k.value == nameKey) return k;
    }
    return null;
  }
}
