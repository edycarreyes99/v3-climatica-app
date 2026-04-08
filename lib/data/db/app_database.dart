import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:v3_climatica_app/data/db/dao/achievement_dao.dart';
import 'package:v3_climatica_app/data/db/dao/achievement_event_dao.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_disease_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_practice_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_variety_dao.dart';
import 'package:v3_climatica_app/data/db/dao/department_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/location_dao.dart';
import 'package:v3_climatica_app/data/db/dao/map_classification_dao.dart';
import 'package:v3_climatica_app/data/db/dao/assessment_dao.dart';
import 'package:v3_climatica_app/data/db/dao/question_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/question_dao.dart';
import 'package:v3_climatica_app/data/db/dao/resilience_level_dao.dart';
import 'package:v3_climatica_app/data/db/dao/submission_dao.dart';
import 'package:v3_climatica_app/data/db/dao/cultivation_frequency_dao.dart';
import 'package:v3_climatica_app/data/db/dao/event_dao.dart';
import 'package:v3_climatica_app/data/db/dao/sowing_calendar_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_crop_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_classification_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_prevention_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_symptom_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_transmission_dao.dart';
import 'package:v3_climatica_app/data/db/dao/disease_livestock_treatment_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_highlight_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/gender_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_birth_weight_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_characteristic_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_characteristic_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_management_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_productivity_dao.dart';
import 'package:v3_climatica_app/data/db/dao/measurement_unit_dao.dart';
import 'package:v3_climatica_app/data/db/dao/onboarding_dao.dart';
import 'package:v3_climatica_app/data/db/dao/management_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_classification_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_control_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_control_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_damage_dao.dart';
import 'package:v3_climatica_app/data/db/dao/parasite_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_classification_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_cycle_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_manage_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_manage_type_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_nutrition_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_pasture_use_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_use_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pest_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pest_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pest_file_dao.dart';
import 'package:v3_climatica_app/data/db/dao/country_service_dao.dart';
import 'package:v3_climatica_app/data/db/dao/purpose_dao.dart';
import 'package:v3_climatica_app/data/db/dao/stage_dao.dart';
import 'package:v3_climatica_app/data/db/dao/technology_level_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_achievement_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_achievement_event_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_crop_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_disease_crop_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_disease_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_parasite_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pest_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/achievement_entity.dart';
import 'package:v3_climatica_app/data/db/entities/achievement_event_entity.dart';
import 'package:v3_climatica_app/data/db/dao/producer_experience_dao.dart';
import 'package:v3_climatica_app/data/db/dao/seed_category_dao.dart';
import 'package:v3_climatica_app/data/db/dao/irrigation_water_source_dao.dart';
import 'package:v3_climatica_app/data/db/entities/crop_disease_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_practice_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_variety_entity.dart';
import 'package:v3_climatica_app/data/db/entities/event_entity.dart';
import 'package:v3_climatica_app/data/db/entities/sowing_calendar_entity.dart';
import 'package:v3_climatica_app/data/db/entities/department_entity.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';
import 'package:v3_climatica_app/data/db/entities/assessment_entity.dart';
import 'package:v3_climatica_app/data/db/entities/question_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/question_entity.dart';
import 'package:v3_climatica_app/data/db/entities/resilience_level_entity.dart';
import 'package:v3_climatica_app/data/db/entities/submission_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/cultivation_frequency_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_classification_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_prevention_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_symptom_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_transmission_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_treatment_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_highlight_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/entities/gender_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_birth_weight_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_characteristic_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_characteristic_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_management_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_productivity_entity.dart';
import 'package:v3_climatica_app/data/db/entities/measurement_unit_entity.dart';
import 'package:v3_climatica_app/data/db/entities/onboarding_entity.dart';
import 'package:v3_climatica_app/data/db/entities/management_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_classification_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_control_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_control_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_damage_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_classification_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_cycle_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_manage_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_manage_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_nutrition_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_pasture_use_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_use_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pest_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pest_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pest_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/country_service_entity.dart';
import 'package:v3_climatica_app/data/db/entities/purpose_entity.dart';
import 'package:v3_climatica_app/data/db/entities/stage_entity.dart';
import 'package:v3_climatica_app/data/db/entities/technology_level_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_event_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_crop_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_parasite_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_pest_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';
import 'package:v3_climatica_app/data/db/queries/achievement_event_query.dart';
import 'package:v3_climatica_app/data/db/entities/producer_experience_entity.dart';
import 'package:v3_climatica_app/data/db/entities/seed_category_entity.dart';
import 'package:v3_climatica_app/data/db/entities/irrigation_water_source_entity.dart';
import 'package:v3_climatica_app/data/db/queries/farm_livestock_health_disease_query.dart';
import 'package:v3_climatica_app/data/db/queries/farm_livestock_health_parasite_query.dart';
import 'package:v3_climatica_app/data/db/entities/location_entity.dart';
import 'package:v3_climatica_app/data/db/entities/map_classification_entity.dart';

import 'entities/farm_entity.dart';
import 'queries/farm_livestock_productivity_query.dart';
import 'queries/farm_pasture_performance_query.dart';
import 'queries/farm_selector_query.dart';
import 'queries/location_selector_query.dart';

// Import the generated part (without the .dart extension)
part 'app_database.g.dart'; // It's not an import, it's a 'part'

@Database(
  version: 1,
  entities: [
    CountryEntity,
    OnboardingEntity,
    CultivationFrequencyEntity,
    SowingCalendarEntity,
    CropEntity,
    LivestockEntity,
    PastureEntity,
    PastureClassificationEntity,
    PastureCycleEntity,
    PastureFileEntity,
    PastureManageEntity,
    PastureManageTypeEntity,
    PastureNutritionEntity,
    PasturePastureUseEntity,
    PastureUseEntity,
    AssessmentEntity,
    QuestionTypeEntity,
    QuestionEntity,
    ResilienceLevelEntity,
    SubmissionEntity,
    UserEntity,
    UserTypeEntity,
    UserCropEntity,
    UserLivestockEntity,
    UserPastureEntity,
    CountryServiceEntity,
    DepartmentEntity,
    FarmEntity,
    LocationEntity,
    MapClassificationEntity,
    MeasurementUnitEntity,
    FarmHighlightEntity,
    PurposeEntity,
    UserLivestockFavoriteEntity,
    UserCropFavoriteEntity,
    FarmCropEntity,
    FarmLivestockEntity,
    FarmPastureEntity,
    PestEntity,
    PestCropEntity,
    DiseaseCropEntity,
    CropDiseaseCropEntity,
    UserPestFavoriteEntity,
    UserDiseaseCropFavoriteEntity,
    UserPastureFavoriteEntity,
    PestFileEntity,
    DiseaseCropFileEntity,
    GenderEntity,
    LivestockBirthWeightEntity,
    LivestockCharacteristicEntity,
    LivestockCharacteristicTypeEntity,
    LivestockManagementEntity,
    LivestockProductivityEntity,
    ManagementTypeEntity,
    TechnologyLevelEntity,
    LivestockFileEntity,
    ParasiteFileEntity,
    ParasiteLivestockEntity,
    ParasiteLivestockClassificationEntity,
    ParasiteLivestockControlEntity,
    ParasiteLivestockControlTypeEntity,
    ParasiteLivestockDamageEntity,
    DiseaseLivestockEntity,
    DiseaseLivestockClassificationEntity,
    DiseaseLivestockFileEntity,
    DiseaseLivestockPreventionEntity,
    DiseaseLivestockSymptomEntity,
    DiseaseLivestockTransmissionEntity,
    DiseaseLivestockTreatmentEntity,
    UserParasiteLivestockFavoriteEntity,
    UserDiseaseLivestockFavoriteEntity,
    CropFileEntity,
    CropPracticeEntity,
    CropVarietyEntity,
    StageEntity,
    ProducerExperienceEntity,
    SeedCategoryEntity,
    IrrigationWaterSourceEntity,
    FarmLivestockProductivityQuery,
    FarmPasturePerformanceQuery,
    FarmLivestockHealthDiseaseQuery,
    FarmLivestockHealthParasiteQuery,
    AchievementEntity,
    UserAchievementEntity,
    EventEntity,
    AchievementEventEntity,
    UserAchievementEventEntity,
    AchievementEventQuery,
    FarmSelectorQuery,
    LocationSelectorQuery,
  ],
  views: [],
)
abstract class AppDatabase extends FloorDatabase {
  CountryDao get countryDao;
  OnboardingDao get onboardingDao;
  CultivationFrequencyDao get cultivationFrequencyDao;
  SowingCalendarDao get sowingCalendarDao;
  CropDao get cropDao;
  LivestockDao get livestockDao;
  PastureDao get pastureDao;
  PastureClassificationDao get pastureClassificationDao;
  PastureCycleDao get pastureCycleDao;
  PastureFileDao get pastureFileDao;
  PastureManageDao get pastureManageDao;
  PastureManageTypeDao get pastureManageTypeDao;
  PastureNutritionDao get pastureNutritionDao;
  PasturePastureUseDao get pasturePastureUseDao;
  PastureUseDao get pastureUseDao;
  AssessmentDao get assessmentDao;
  QuestionTypeDao get questionTypeDao;
  QuestionDao get questionDao;
  ResilienceLevelDao get resilienceLevelDao;
  SubmissionDao get submissionDao;
  UserTypeDao get userTypeDao;
  UserDao get userDao;
  DepartmentDao get departmentDao;
  UserCropDao get userCropDao;
  UserLivestockDao get userLivestockDao;
  UserPastureDao get userPastureDao;
  CountryServiceDao get countryServiceDao;
  FarmDao get farmDao;
  MeasurementUnitDao get measurementUnitDao;
  FarmHighlightDao get farmHighlightDao;
  PurposeDao get purposeDao;
  UserLivestockFavoriteDao get userLivestockFavoriteDao;
  UserCropFavoriteDao get userCropFavoriteDao;
  FarmCropDao get farmCropDao;
  FarmLivestockDao get farmLivestockDao;
  FarmPastureDao get farmPastureDao;
  PestDao get pestDao;
  PestCropDao get pestCropDao;
  DiseaseCropDao get diseaseCropDao;
  CropDiseaseCropDao get cropDiseaseCropDao;
  UserPestFavoriteDao get userPestFavoriteDao;
  UserDiseaseCropFavoriteDao get userDiseaseCropFavoriteDao;
  PestFileDao get pestFileDao;
  DiseaseCropFileDao get diseaseCropFileDao;
  GenderDao get genderDao;
  LivestockBirthWeightDao get livestockBirthWeightDao;
  LivestockCharacteristicDao get livestockCharacteristicDao;
  LivestockCharacteristicTypeDao get livestockCharacteristicTypeDao;
  LivestockManagementDao get livestockManagementDao;
  LivestockProductivityDao get livestockProductivityDao;
  ManagementTypeDao get managementTypeDao;
  TechnologyLevelDao get technologyLevelDao;
  LivestockFileDao get livestockFileDao;
  ParasiteFileDao get parasiteFileDao;
  ParasiteLivestockDao get parasiteLivestockDao;
  ParasiteLivestockClassificationDao get parasiteLivestockClassificationDao;
  ParasiteLivestockControlDao get parasiteLivestockControlDao;
  ParasiteLivestockControlTypeDao get parasiteLivestockControlTypeDao;
  ParasiteLivestockDamageDao get parasiteLivestockDamageDao;
  DiseaseLivestockDao get diseaseLivestockDao;
  DiseaseLivestockClassificationDao get diseaseLivestockClassificationDao;
  DiseaseLivestockFileDao get diseaseLivestockFileDao;
  DiseaseLivestockPreventionDao get diseaseLivestockPreventionDao;
  DiseaseLivestockSymptomDao get diseaseLivestockSymptomDao;
  DiseaseLivestockTransmissionDao get diseaseLivestockTransmissionDao;
  DiseaseLivestockTreatmentDao get diseaseLivestockTreatmentDao;
  UserParasiteLivestockFavoriteDao get userParasiteLivestockFavoriteDao;
  UserPastureFavoriteDao get userPastureFavoriteDao;
  UserDiseaseLivestockFavoriteDao get userDiseaseLivestockFavoriteDao;
  CropFileDao get cropFileDao;
  CropPracticeDao get cropPracticeDao;
  CropVarietyDao get cropVarietyDao;
  StageDao get stageDao;
  AchievementDao get achievementDao;
  UserAchievementDao get userAchievementDao;
  EventDao get eventDao;
  AchievementEventDao get achievementEventDao;
  UserAchievementEventDao get userAchievementEventDao;
  ProducerExperienceDao get producerExperienceDao;
  SeedCategoryDao get seedCategoryDao;
  IrrigationWaterSourceDao get irrigationWaterSourceDao;
  LocationDao get locationDao;
  MapClassificationDao get mapClassificationDao;
}
