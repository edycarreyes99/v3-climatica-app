/// Defines synchronization phases or errors.
enum SyncStatusEnum {
  idle,
  checkingConnection,
  noInternet,
  preparingSync,
  syncingCountries,
  success,
  errorServer,
  validatingSession,
}
