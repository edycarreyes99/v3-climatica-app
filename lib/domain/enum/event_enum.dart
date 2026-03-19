/// Defines events.
enum EventEnum {
  
  addCropLivestock(1),
  enableNotification(2),
  completeProfile(3),
  addPlot(4),
  viewForecast(5),
  viewLibrary(6),
  sharedApp(7);

  final int value;

  const EventEnum(this.value);
}
