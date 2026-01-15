class FarmCropModel {
  final int farmCropId;
  final int farmId;
  final int cropId;
  final int? cropVarietyId;

  FarmCropModel({
    required this.farmCropId,
    required this.farmId,
    required this.cropId,
    required this.cropVarietyId,
  });
}
