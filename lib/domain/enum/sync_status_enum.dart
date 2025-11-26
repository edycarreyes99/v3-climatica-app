/// Defines synchronization phases or errors.
enum SyncStatusEnum {
  idle,
  checkingConnection,
  noInternet,
  preparingSync,
  syncingCountries,
  syncingUserInformation,
  syncingCatalogs,
  success,
  errorServer,
  validatingSession,
  syncingUserTypes,
  validatingInterest,
  syncingCountryDepartment
  syncingDepartment
}
