/// Defines synchronization phases or errors.
enum SyncStatusEnum {
  idle,
  checkingConnection,
  noInternet,
  preparingSync,
  syncingCountries,
  syncingOnboarding,
  success,
  errorServer,
  validatingSession,
  syncingUserTypes,
}
