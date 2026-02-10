class FarmPasturePerformanceModel {
  int pastureId;
  final String name;
  final String thumbnail;
  final double minYield;
  final double maxYield;

  FarmPasturePerformanceModel({
    required this.pastureId,
    required this.name,
    required this.thumbnail,
    required this.minYield,
    required this.maxYield,
  });
}
