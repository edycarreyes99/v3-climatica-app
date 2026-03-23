enum EventEnum {
  addCropLivestock(1),
  enableNotification(2),
  completeProfile(3),
  addPlot(4),
  viewForecast(5),
  viewLibrary(6),
  sharedApp(7);

  final int id;
  const EventEnum(this.id);

  static EventEnum? fromValue(int id) {
    for (final e in EventEnum.values) {
      if (e.id == id) return e;
    }
    return null;
  }
}
