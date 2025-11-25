/// Defines synchronization phases or errors.
enum SyncStatusEnum {
  idle,
  checkingConnection,
  noInternet,
  preparingSync,
  syncingCountries,
  syncingOnboarding,
  syncingCrop,
  syncingLiveStock,
  syncingPasture,
  success,
  errorServer,
  validatingSession,
  syncingUserTypes,
  validatingInterest,
}
