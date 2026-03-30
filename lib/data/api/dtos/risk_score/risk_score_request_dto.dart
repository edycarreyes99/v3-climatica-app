class RiskScoreRequestDto {
  final int cropId;
  final int cropVarietyId;
  final int farmId;
  final int technologyLevelId;
  final int cropAgeYear;
  final int cropAgeMonth;
  final int producerExperienceId;
  final int irrigationWaterSourceId;
  final int seedCategoryId;
  final bool hasIrrigationSystem;
  final bool hasPestControlManagementPlan;
  final bool hasPreviousExperience;
  final int exactPlantingAge;

  RiskScoreRequestDto({
    required this.cropId,
    required this.cropVarietyId,
    required this.farmId,
    required this.technologyLevelId,
    required this.cropAgeYear,
    required this.cropAgeMonth,
    required this.producerExperienceId,
    required this.irrigationWaterSourceId,
    required this.seedCategoryId,
    required this.hasIrrigationSystem,
    required this.hasPestControlManagementPlan,
    required this.hasPreviousExperience,
    required this.exactPlantingAge,
  });

  Map<String, dynamic> toJson() => {
        "cropId": cropId,
        "cropVarietyId": cropVarietyId,
        "farmId": farmId,
        "technologyLevelId": technologyLevelId,
        "cropAgeYear": cropAgeYear,
        "cropAgeMonth": cropAgeMonth,
        "producerExperienceId": producerExperienceId,
        "irrigationWaterSourceId": irrigationWaterSourceId,
        "seedCategoryId": seedCategoryId,
        "hasIrrigationSystem": hasIrrigationSystem,
        "hasPestControlManagementPlan": hasPestControlManagementPlan,
        "hasPreviousExperience": hasPreviousExperience,
        "exactPlantingAge": exactPlantingAge,
      };
}
