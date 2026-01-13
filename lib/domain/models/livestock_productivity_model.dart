class LivestockProductivityModel {
  final int livestockId;
  final int purposeId;
  final int measurementUnitId;
  final int genderId;
  final double min;
  final double max;

  LivestockProductivityModel({
    required this.livestockId,
    required this.purposeId,
    required this.measurementUnitId,
    required this.genderId,
    required this.min,
    required this.max,
  });
}
