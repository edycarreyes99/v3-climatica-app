import 'package:v3_climatica_app/data/api/dtos/sync/achievement_event_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/achievement_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/assessment_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/crop_disease_crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/producer_experience_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/seed_category_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/irrigation_water_source_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/crop_file_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/crop_practice_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/crop_variety_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/question_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/question_type_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/resilience_level_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/map_classification_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/cultivation_frequency_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/department_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_crop_file_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_livestock_classification_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_livestock_file_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_livestock_prevention_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_livestock_symptom_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_livestock_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_livestock_transmission_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_livestock_treatment_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/event_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/gender_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/livestock_birth_weight_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/livestock_characteristic_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/livestock_characteristic_type_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/livestock_file_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/livestock_management_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/livestock_productivity_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/livestock_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/measurement_unit_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/onboarding_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/management_type_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/parasite_file_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/parasite_livestock_classification_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/parasite_livestock_control_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/parasite_livestock_control_type_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/parasite_livestock_damage_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/parasite_livestock_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_classification_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_cycle_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_file_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_manage_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_manage_type_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_nutrition_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_pasture_use_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_use_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pest_crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pest_file_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pest_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/purpose_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/sowing_calendar_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/stage_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/technology_level_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_types_data_response.dart';

class CatalogSyncResponse {
  final bool success;
  final CatalogsSyncData data;

  CatalogSyncResponse({
    required this.success,
    required this.data,
  });

  factory CatalogSyncResponse.fromJson(Map<String, dynamic> json) {
    return CatalogSyncResponse(
      success: json['success'] ?? false,
      data: CatalogsSyncData.fromJson(json['data'] ?? {}),
    );
  }
}

class CatalogsSyncData {
  final List<CropSyncItemResponse> cropList;
  final List<LivestockSyncItemResponse> livestockList;
  final List<PastureSyncItemResponse> pastureList;
  final OnboardingDataResponse onboarding;
  final UserTypesDataResponse userType;
  final List<DepartmentSyncItemResponse> departments;
  final MeasurementUnitDataResponse measurementUnit;
  final List<MapClassificationSyncItemResponse> mapClassifications;
  final List<PurposeSyncItemResponse> purposes;
  final List<PestSyncItemResponse> pests;
  final List<PestCropSyncItemResponse> pestCrops;
  final List<DiseaseCropSyncItemResponse> diseaseCrops;
  final List<CropDiseaseCropSyncItemResponse> cropDiseaseCrops;
  final List<PestFileSyncItemResponse> pestFiles;
  final List<DiseaseCropFileSyncItemResponse> diseaseCropFiles;
  final List<GenderSyncItemResponse> genders;
  final List<LivestockBirthWeightSyncItemResponse> livestockBirthWeights;
  final List<LivestockCharacteristicSyncItemResponse> livestockCharacteristics;
  final List<LivestockCharacteristicTypeSyncItemResponse> livestockCharacteristicTypes;
  final List<LivestockManagementSyncItemResponse> livestockManagements;
  final List<LivestockProductivitySyncItemResponse> livestockProductivity;
  final List<ManagementTypeSyncItemResponse> managementTypes;
  final List<TechnologyLevelSyncItemResponse> technologyLevels;
  final List<LivestockFileSyncItemResponse> livestockFiles;
  final List<ParasiteFileSyncItemResponse> parasiteFiles;
  final List<ParasiteLivestockSyncItemResponse> parasiteLivestock;
  final List<ParasiteLivestockClassificationSyncItemResponse> parasiteLivestockClassifications;
  final List<ParasiteLivestockControlSyncItemResponse> parasiteLivestockControls;
  final List<ParasiteLivestockControlTypeSyncItemResponse> parasiteLivestockControlTypes;
  final List<ParasiteLivestockDamageSyncItemResponse> parasiteLivestockDamages;
  final List<DiseaseLivestockSyncItemResponse> diseaseLivestock;
  final List<DiseaseLivestockClassificationSyncItemResponse> diseaseLivestockClassifications;
  final List<DiseaseLivestockFileSyncItemResponse> diseaseLivestockFiles;
  final List<DiseaseLivestockPreventionSyncItemResponse> diseaseLivestockPreventions;
  final List<DiseaseLivestockSymptomSyncItemResponse> diseaseLivestockSymptoms;
  final List<DiseaseLivestockTransmissionSyncItemResponse> diseaseLivestockTransmissions;
  final List<DiseaseLivestockTreatmentSyncItemResponse> diseaseLivestockTreatments;
  final List<CropFileSyncItemResponse> cropFiles;
  final List<CropPracticeSyncItemResponse> cropPractices;
  final List<CropVarietySyncItemResponse> cropVarieties;
  final List<StageSyncItemResponse> stages;
  final List<ProducerExperienceSyncItemResponse> producerExperiences;
  final List<SeedCategorySyncItemResponse> seedCategories;
  final List<IrrigationWaterSourceSyncItemResponse> irrigationWaterSources;
  final List<PastureClassificationSyncItemResponse> pastureClassifications;
  final List<PastureCycleSyncItemResponse> pastureCycles;
  final List<PastureFileSyncItemResponse> pastureFiles;
  final List<PastureManageSyncItemResponse> pastureManages;
  final List<PastureManageTypeSyncItemResponse> pastureManageTypes;
  final List<PastureNutritionSyncItemResponse> pastureNutritions;
  final List<PasturePastureUseSyncItemResponse> pasturePastureUses;
  final List<PastureUseSyncItemResponse> pastureUses;
  final List<CultivationFrequencySyncItemResponse> cultivationFrequencies;
  final List<SowingCalendarSyncItemResponse> sowingCalendar;
  final List<AchievementSyncItemResponse> achievements;
  final List<EventSyncItemResponse> events;
  final List<AchievementEventSyncItemResponse> achievementEvents;
  final List<AssessmentSyncItemResponse> assessments;
  final List<QuestionTypeSyncItemResponse> questionTypes;
  final List<QuestionSyncItemResponse> questions;
  final List<ResilienceLevelSyncItemResponse> resilienceLevels;


  CatalogsSyncData({
    required this.cropList,
    required this.livestockList,
    required this.pastureList,
    required this.onboarding,
    required this.userType,
    required this.departments,
    required this.measurementUnit,
    required this.mapClassifications,
    required this.purposes,
    required this.pests,
    required this.pestCrops,
    required this.diseaseCrops,
    required this.cropDiseaseCrops,
    required this.pestFiles,
    required this.diseaseCropFiles,
    required this.genders,
    required this.livestockBirthWeights,
    required this.livestockCharacteristics,
    required this.livestockCharacteristicTypes,
    required this.livestockManagements,
    required this.livestockProductivity,
    required this.managementTypes,
    required this.technologyLevels,
    required this.livestockFiles,
    required this.parasiteFiles,
    required this.parasiteLivestock,
    required this.parasiteLivestockClassifications,
    required this.parasiteLivestockControls,
    required this.parasiteLivestockControlTypes,
    required this.parasiteLivestockDamages,
    required this.diseaseLivestock,
    required this.diseaseLivestockClassifications,
    required this.diseaseLivestockFiles,
    required this.diseaseLivestockPreventions,
    required this.diseaseLivestockSymptoms,
    required this.diseaseLivestockTransmissions,
    required this.diseaseLivestockTreatments,
    required this.cropFiles,
    required this.cropPractices,
    required this.cropVarieties,
    required this.stages,
    required this.producerExperiences,
    required this.seedCategories,
    required this.irrigationWaterSources,
    required this.pastureClassifications,
    required this.pastureCycles,
    required this.pastureFiles,
    required this.pastureManages,
    required this.pastureManageTypes,
    required this.pastureNutritions,
    required this.pasturePastureUses,
    required this.pastureUses,
    required this.cultivationFrequencies,
    required this.sowingCalendar,
    required this.achievements,
    required this.events,
    required this.achievementEvents,
    required this.assessments,
    required this.questionTypes,
    required this.questions,
    required this.resilienceLevels,
  });

  factory CatalogsSyncData.fromJson(Map<String, dynamic> json) {
    return CatalogsSyncData(
      cropList: (json['cropList'] as List? ?? [])
          .map((e) => CropSyncItemResponse.fromJson(e))
          .toList(),
      livestockList: (json['livestockList'] as List? ?? [])
          .map((e) => LivestockSyncItemResponse.fromJson(e))
          .toList(),
      pastureList: (json['pastureList'] as List? ?? [])
          .map((e) => PastureSyncItemResponse.fromJson(e))
          .toList(),
      onboarding: OnboardingDataResponse.fromJson(json['onboarding'] ?? {}),
      userType: UserTypesDataResponse.fromJson(json['userType'] ?? {}),
      departments: (json['departments'] as List? ?? [])
          .map((e) => DepartmentSyncItemResponse.fromJson(e))
          .toList(),
      measurementUnit: MeasurementUnitDataResponse.fromJson(
        json['measurementUnit'] ?? {},
      ),
      mapClassifications: (json['mapClassifications'] as List? ?? [])
          .map((e) => MapClassificationSyncItemResponse.fromJson(e))
          .toList(),
      purposes: (json['purposes'] as List? ?? [])
          .map((e) => PurposeSyncItemResponse.fromJson(e))
          .toList(),
      pests: (json['pests'] as List? ?? [])
          .map((e) => PestSyncItemResponse.fromJson(e))
          .toList(),
      pestCrops: (json['pestCrops'] as List? ?? [])
          .map((e) => PestCropSyncItemResponse.fromJson(e))
          .toList(),
      diseaseCrops: (json['diseaseCrops'] as List? ?? [])
          .map((e) => DiseaseCropSyncItemResponse.fromJson(e))
          .toList(),
      cropDiseaseCrops: (json['cropDiseaseCrops'] as List? ?? [])
          .map((e) => CropDiseaseCropSyncItemResponse.fromJson(e))
          .toList(),
      pestFiles: (json['pestFiles'] as List? ?? [])
          .map((e) => PestFileSyncItemResponse.fromJson(e))
          .toList(),
      diseaseCropFiles: (json['diseaseCropFiles'] as List? ?? [])
          .map((e) => DiseaseCropFileSyncItemResponse.fromJson(e))
          .toList(),
      genders: (json['genders'] as List? ?? [])
          .map((e) => GenderSyncItemResponse.fromJson(e))
          .toList(),
      livestockBirthWeights: (json['livestockBirthWeights'] as List? ?? [])
          .map((e) => LivestockBirthWeightSyncItemResponse.fromJson(e))
          .toList(),
      livestockCharacteristics: (json['livestockCharacteristics'] as List? ?? [])
          .map((e) => LivestockCharacteristicSyncItemResponse.fromJson(e))
          .toList(),
      livestockCharacteristicTypes: (json['livestockCharacteristicTypes'] as List? ?? [])
          .map((e) => LivestockCharacteristicTypeSyncItemResponse.fromJson(e))
          .toList(),
      livestockManagements: (json['livestockManagement'] as List? ?? [])
          .map((e) => LivestockManagementSyncItemResponse.fromJson(e))
          .toList(),
      livestockProductivity: (json['livestockProductivity'] as List? ?? [])
          .map((e) => LivestockProductivitySyncItemResponse.fromJson(e))
          .toList(),
      managementTypes: (json['managementTypes'] as List? ?? [])
          .map((e) => ManagementTypeSyncItemResponse.fromJson(e))
          .toList(),
      technologyLevels: (json['technologyLevels'] as List? ?? [])
          .map((e) => TechnologyLevelSyncItemResponse.fromJson(e))
          .toList(),
      livestockFiles: (json['livestockFiles'] as List? ?? [])
          .map((e) => LivestockFileSyncItemResponse.fromJson(e))
          .toList(),
      parasiteFiles: (json['parasiteFiles'] as List? ?? [])
          .map((e) => ParasiteFileSyncItemResponse.fromJson(e))
          .toList(),
      parasiteLivestock: (json['parasiteLivestock'] as List? ?? [])
          .map((e) => ParasiteLivestockSyncItemResponse.fromJson(e))
          .toList(),
      parasiteLivestockClassifications: (json['parasiteLivestockClassifications'] as List? ?? [])
          .map((e) => ParasiteLivestockClassificationSyncItemResponse.fromJson(e))
          .toList(),
      parasiteLivestockControls: (json['parasiteLivestockControls'] as List? ?? [])
          .map((e) => ParasiteLivestockControlSyncItemResponse.fromJson(e))
          .toList(),
      parasiteLivestockControlTypes: (json['parasiteLivestockControlTypes'] as List? ?? [])
          .map((e) => ParasiteLivestockControlTypeSyncItemResponse.fromJson(e))
          .toList(),
      parasiteLivestockDamages: (json['parasiteLivestockDamages'] as List? ?? [])
          .map((e) => ParasiteLivestockDamageSyncItemResponse.fromJson(e))
          .toList(),
      diseaseLivestock: (json['diseaseLivestock'] as List? ?? [])
          .map((e) => DiseaseLivestockSyncItemResponse.fromJson(e))
          .toList(),
      diseaseLivestockClassifications: (json['diseaseLivestockClassifications'] as List? ?? [])
          .map((e) => DiseaseLivestockClassificationSyncItemResponse.fromJson(e))
          .toList(),
      diseaseLivestockFiles: (json['diseaseLivestockFiles'] as List? ?? [])
          .map((e) => DiseaseLivestockFileSyncItemResponse.fromJson(e))
          .toList(),
      diseaseLivestockPreventions: (json['diseaseLivestockPreventions'] as List? ?? [])
          .map((e) => DiseaseLivestockPreventionSyncItemResponse.fromJson(e))
          .toList(),
      diseaseLivestockSymptoms: (json['diseaseLivestockSymptoms'] as List? ?? [])
          .map((e) => DiseaseLivestockSymptomSyncItemResponse.fromJson(e))
          .toList(),
      diseaseLivestockTransmissions: (json['diseaseLivestockTransmissions'] as List? ?? [])
          .map((e) => DiseaseLivestockTransmissionSyncItemResponse.fromJson(e))
          .toList(),
      diseaseLivestockTreatments: (json['diseaseLivestockTreatments'] as List? ?? [])
          .map((e) => DiseaseLivestockTreatmentSyncItemResponse.fromJson(e))
          .toList(),
      cropFiles: (json['cropFiles'] as List? ?? [])
          .map((e) => CropFileSyncItemResponse.fromJson(e))
          .toList(),
      cropPractices: (json['cropPractices'] as List? ?? [])
          .map((e) => CropPracticeSyncItemResponse.fromJson(e))
          .toList(),
      cropVarieties: (json['cropVarieties'] as List? ?? [])
          .map((e) => CropVarietySyncItemResponse.fromJson(e))
          .toList(),
      stages: (json['stages'] as List? ?? [])
          .map((e) => StageSyncItemResponse.fromJson(e))
          .toList(),
      producerExperiences: (json['producerExperiences'] as List? ?? [])
          .map((e) => ProducerExperienceSyncItemResponse.fromJson(e))
          .toList(),
      seedCategories: (json['seedCategories'] as List? ?? [])
          .map((e) => SeedCategorySyncItemResponse.fromJson(e))
          .toList(),
      irrigationWaterSources: (json['irrigationWaterSources'] as List? ?? [])
          .map((e) => IrrigationWaterSourceSyncItemResponse.fromJson(e))
          .toList(),
      pastureClassifications: (json['pastureClassifications'] as List? ?? [])
          .map((e) => PastureClassificationSyncItemResponse.fromJson(e))
          .toList(),
      pastureCycles: (json['pastureCycles'] as List? ?? [])
          .map((e) => PastureCycleSyncItemResponse.fromJson(e))
          .toList(),
      pastureFiles: (json['pastureFiles'] as List? ?? [])
          .map((e) => PastureFileSyncItemResponse.fromJson(e))
          .toList(),
      pastureManages: (json['pastureManages'] as List? ?? [])
          .map((e) => PastureManageSyncItemResponse.fromJson(e))
          .toList(),
      pastureManageTypes: (json['pastureManageTypes'] as List? ?? [])
          .map((e) => PastureManageTypeSyncItemResponse.fromJson(e))
          .toList(),
      pastureNutritions: (json['pastureNutrition'] as List? ?? [])
          .map((e) => PastureNutritionSyncItemResponse.fromJson(e))
          .toList(),
      pasturePastureUses: (json['pasturePastureUses'] as List? ?? [])
          .map((e) => PasturePastureUseSyncItemResponse.fromJson(e))
          .toList(),
      pastureUses: (json['pastureUses'] as List? ?? [])
          .map((e) => PastureUseSyncItemResponse.fromJson(e))
          .toList(),
      cultivationFrequencies: (json['cultivationFrequencies'] as List? ?? [])
          .map((e) => CultivationFrequencySyncItemResponse.fromJson(e))
          .toList(),
      sowingCalendar: (json['sowingCalendar'] as List? ?? [])
          .map((e) => SowingCalendarSyncItemResponse.fromJson(e))
          .toList(),
      achievements: (json['achievements'] as List? ?? [])
          .map((e) => AchievementSyncItemResponse.fromJson(e))
          .toList(),
      events: (json['events'] as List? ?? [])
          .map((e) => EventSyncItemResponse.fromJson(e))
          .toList(),
      achievementEvents: (json['achievementEvents'] as List? ?? [])
          .map((e) => AchievementEventSyncItemResponse.fromJson(e))
          .toList(),
      assessments: (json['assessments'] as List? ?? [])
          .map((e) => AssessmentSyncItemResponse.fromJson(e))
          .toList(),
      questionTypes: (json['questionTypes'] as List? ?? [])
          .map((e) => QuestionTypeSyncItemResponse.fromJson(e))
          .toList(),
      questions: (json['questions'] as List? ?? [])
          .map((e) => QuestionSyncItemResponse.fromJson(e))
          .toList(),
      resilienceLevels: (json['resilienceLevels'] as List? ?? [])
          .map((e) => ResilienceLevelSyncItemResponse.fromJson(e))
          .toList(),
    );
  }
}
