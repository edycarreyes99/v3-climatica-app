import 'package:v3_climatica_app/core/enums/table_info_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/sync_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/country/country_sync_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/catalog_sync_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/measurement_unit_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/onboarding_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_information_sync_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_types_data_response.dart';
import 'package:v3_climatica_app/data/db/entities/achievement_entity.dart';
import 'package:v3_climatica_app/data/db/entities/achievement_event_entity.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';

import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_disease_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_practice_entity.dart';
import 'package:v3_climatica_app/data/db/entities/crop_variety_entity.dart';
import 'package:v3_climatica_app/data/db/entities/department_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_classification_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_prevention_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_symptom_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_transmission_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_treatment_entity.dart';
import 'package:v3_climatica_app/data/db/entities/event_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/gender_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_birth_weight_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_characteristic_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_characteristic_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_management_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_productivity_entity.dart';
import 'package:v3_climatica_app/data/db/entities/measurement_unit_entity.dart';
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
import 'package:v3_climatica_app/data/db/entities/pest_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pest_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pest_file_entity.dart';
import 'package:v3_climatica_app/data/db/entities/onboarding_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';
import 'package:v3_climatica_app/data/db/entities/location_entity.dart';
import 'package:v3_climatica_app/data/db/entities/purpose_entity.dart';
import 'package:v3_climatica_app/data/db/entities/stage_entity.dart';
import 'package:v3_climatica_app/data/db/entities/technology_level_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_event_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_crop_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_parasite_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_pest_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/cultivation_frequency_entity.dart';
import 'package:v3_climatica_app/data/db/entities/sowing_calendar_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/achievement_event_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/achievement_repository.dart';
import 'package:v3_climatica_app/data/db/entities/producer_experience_entity.dart';
import 'package:v3_climatica_app/data/db/entities/seed_category_entity.dart';
import 'package:v3_climatica_app/data/db/entities/irrigation_water_source_entity.dart';
import 'package:v3_climatica_app/data/db/entities/assessment_entity.dart';
import 'package:v3_climatica_app/data/db/entities/question_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/question_entity.dart';
import 'package:v3_climatica_app/data/db/entities/resilience_level_entity.dart';
import 'package:v3_climatica_app/data/db/entities/submission_entity.dart';
import 'package:v3_climatica_app/data/db/entities/map_classification_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_practice_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_disease_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_variety_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/department_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_crop_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_prevention_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_symptom_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_transmission_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_treatment_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/event_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/gender_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_birth_weight_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_characteristic_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_characteristic_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_management_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_productivity_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/measurement_unit_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/location_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/management_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_control_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_control_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_damage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_classification_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_cycle_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_manage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_manage_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_nutrition_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_pasture_use_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_use_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pest_file_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pest_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pest_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/purpose_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/stage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/technology_level_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_achievement_event_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_achievement_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_disease_crop_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_disease_livestock_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_parasite_livestock_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pest_favorite_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/cultivation_frequency_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/sowing_calendar_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/producer_experience_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/seed_category_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/irrigation_water_source_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/assessment_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/question_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/question_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/resilience_level_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/submission_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/map_classification_repository.dart';
import 'package:v3_climatica_app/domain/helpers/translation_helper.dart';

class SyncService {
  final SyncController syncController;
  final CountryController countryController;
  final CountryRepository countryRepository;

  // Local repositories
  final CropRepository cropRepository;
  final LivestockRepository livestockRepository;
  final PastureRepository pastureRepository;
  final PastureClassificationRepository pastureClassificationRepository;
  final PastureCycleRepository pastureCycleRepository;
  final PastureFileRepository pastureFileRepository;
  final PastureManageRepository pastureManageRepository;
  final PastureManageTypeRepository pastureManageTypeRepository;
  final PastureNutritionRepository pastureNutritionRepository;
  final PasturePastureUseRepository pasturePastureUseRepository;
  final PastureUseRepository pastureUseRepository;
  final OnboardingRepository onboardingRepository;
  final CultivationFrequencyRepository cultivationFrequencyRepository;
  final SowingCalendarRepository sowingCalendarRepository;
  final UserTypeRepository userTypeRepository;
  final ProducerExperienceRepository producerExperienceRepository;
  final SeedCategoryRepository seedCategoryRepository;
  final IrrigationWaterSourceRepository irrigationWaterSourceRepository;

  final UserCropRepository userCropRepository;
  final UserLivestockRepository userLivestockRepository;
  final UserPastureRepository userPastureRepository;

  final DepartmentRepository departmentRepository;

  final FarmRepository farmRepository;
  final LocationRepository locationRepository;

  final MeasurementUnitRepository measurementUnitRepository;

  final PurposeRepository purposeRepository;

  final UserLivestockFavoriteRepository userLivestockFavoriteRepository;

  final FarmCropRepository farmCropRepository;
  final FarmLivestockRepository farmLivestockRepository;
  final FarmPastureRepository farmPastureRepository;

  final PestRepository pestRepository;
  final PestCropRepository pestCropRepository;
  final DiseaseCropRepository diseaseCropRepository;
  final CropDiseaseCropRepository cropDiseaseCropRepository;
  final UserPestFavoriteRepository userPestFavoriteRepository;
  final UserDiseaseCropFavoriteRepository userDiseaseCropFavoriteRepository;
  final PestFileRepository pestFileRepository;
  final DiseaseCropFileRepository diseaseCropFileRepository;

  final GenderRepository genderRepository;
  final LivestockBirthWeightRepository livestockBirthWeightRepository;
  final LivestockCharacteristicRepository livestockCharacteristicRepository;
  final LivestockCharacteristicTypeRepository
  livestockCharacteristicTypeRepository;
  final LivestockManagementRepository livestockManagementRepository;
  final LivestockProductivityRepository livestockProductivityRepository;
  final ManagementTypeRepository managementTypeRepository;
  final TechnologyLevelRepository technologyLevelRepository;
  final LivestockFileRepository livestockFileRepository;

  final ParasiteFileRepository parasiteFileRepository;
  final ParasiteLivestockRepository parasiteLivestockRepository;
  final ParasiteLivestockClassificationRepository
  parasiteLivestockClassificationRepository;
  final ParasiteLivestockControlRepository parasiteLivestockControlRepository;
  final ParasiteLivestockControlTypeRepository
  parasiteLivestockControlTypeRepository;
  final ParasiteLivestockDamageRepository parasiteLivestockDamageRepository;

  final DiseaseLivestockRepository diseaseLivestockRepository;
  final DiseaseLivestockClassificationRepository
  diseaseLivestockClassificationRepository;
  final DiseaseLivestockFileRepository diseaseLivestockFileRepository;
  final DiseaseLivestockPreventionRepository
  diseaseLivestockPreventionRepository;
  final DiseaseLivestockSymptomRepository diseaseLivestockSymptomRepository;
  final DiseaseLivestockTransmissionRepository
  diseaseLivestockTransmissionRepository;
  final DiseaseLivestockTreatmentRepository diseaseLivestockTreatmentRepository;

  final UserParasiteLivestockFavoriteRepository
  userParasiteLivestockFavoriteRepository;
  final UserDiseaseLivestockFavoriteRepository
  userDiseaseLivestockFavoriteRepository;
  final UserPastureFavoriteRepository userPastureFavoriteRepository;
  final UserCropFavoriteRepository userCropFavoriteRepository;

  final StageRepository stageRepository;

  final CropFileRepository cropFileRepository;
  final CropPracticeRepository cropPracticeRepository;
  final CropVarietyRepository cropVarietyRepository;
  final AchievementRepository achievementRepository;
  final UserAchievementRepository userAchievementRepository;
  final EventRepository eventRepository;
  final AchievementEventRepository achievementEventRepository;
  final UserAchievementEventRepository userAchievementEventRepository;
  

  final AssessmentRepository assessmentRepository;
  final QuestionTypeRepository questionTypeRepository;
  final QuestionRepository questionRepository;
  final ResilienceLevelRepository resilienceLevelRepository;
  final SubmissionRepository submissionRepository;
  final MapClassificationRepository mapClassificationRepository;

  SyncService({
    required this.syncController,
    required this.countryController,
    required this.countryRepository,
    required this.cropRepository,
    required this.livestockRepository,
    required this.pastureRepository,
    required this.pastureClassificationRepository,
    required this.pastureCycleRepository,
    required this.pastureFileRepository,
    required this.pastureManageRepository,
    required this.pastureManageTypeRepository,
    required this.pastureNutritionRepository,
    required this.pasturePastureUseRepository,
    required this.pastureUseRepository,
    required this.onboardingRepository,
    required this.cultivationFrequencyRepository,
    required this.sowingCalendarRepository,
    required this.userTypeRepository,
    required this.producerExperienceRepository,
    required this.seedCategoryRepository,
    required this.irrigationWaterSourceRepository,
    required this.userCropRepository,
    required this.userLivestockRepository,
    required this.userPastureRepository,
    required this.departmentRepository,
    required this.farmRepository,
    required this.locationRepository,
    required this.measurementUnitRepository,
    required this.purposeRepository,
    required this.userLivestockFavoriteRepository,
    required this.farmCropRepository,
    required this.farmLivestockRepository,
    required this.farmPastureRepository,
    required this.pestRepository,
    required this.pestCropRepository,
    required this.diseaseCropRepository,
    required this.cropDiseaseCropRepository,
    required this.userPestFavoriteRepository,
    required this.userDiseaseCropFavoriteRepository,
    required this.pestFileRepository,
    required this.diseaseCropFileRepository,
    required this.genderRepository,
    required this.livestockBirthWeightRepository,
    required this.livestockCharacteristicRepository,
    required this.livestockCharacteristicTypeRepository,
    required this.livestockManagementRepository,
    required this.livestockProductivityRepository,
    required this.managementTypeRepository,
    required this.technologyLevelRepository,
    required this.livestockFileRepository,
    required this.parasiteFileRepository,
    required this.parasiteLivestockRepository,
    required this.parasiteLivestockClassificationRepository,
    required this.parasiteLivestockControlRepository,
    required this.parasiteLivestockControlTypeRepository,
    required this.parasiteLivestockDamageRepository,
    required this.diseaseLivestockRepository,
    required this.diseaseLivestockClassificationRepository,
    required this.diseaseLivestockFileRepository,
    required this.diseaseLivestockPreventionRepository,
    required this.diseaseLivestockSymptomRepository,
    required this.diseaseLivestockTransmissionRepository,
    required this.diseaseLivestockTreatmentRepository,
    required this.userParasiteLivestockFavoriteRepository,
    required this.userDiseaseLivestockFavoriteRepository,
    required this.stageRepository,
    required this.cropFileRepository,
    required this.cropPracticeRepository,
    required this.cropVarietyRepository,
    required this.assessmentRepository,
    required this.questionTypeRepository,
    required this.questionRepository,
    required this.resilienceLevelRepository,
    required this.submissionRepository,
    required this.userPastureFavoriteRepository,
    required this.userCropFavoriteRepository,
    required this.userAchievementRepository,
    required this.achievementRepository,
    required this.eventRepository,
    required this.achievementEventRepository,
    required this.userAchievementEventRepository,
    required this.mapClassificationRepository,
  });

  Future<bool> syncInitCatalogs() async {
    try {
      final CountrySyncResponse response = await countryController
          .syncCountry();

      // ---------------- Country ----------------
      final countryEntities = response.data.map((dto) {
        return CountryEntity(
          countryId: dto.countryId,
          name: dto.name,
          entryNumber: dto.entryNumber,
          isoAlpha2Code: dto.isoAlpha2Code,
          phoneDigits: dto.phoneDigits,
          status: dto.status,
        );
      }).toList();
      await countryRepository.syncCountry(countryEntities);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> syncCatalogs() async {
    final CatalogSyncResponse response = await syncController.syncCatalogs();

    // ---------------- CROPS ----------------
    final cropEntities = response.data.cropList.map((dto) {
      return CropEntity(
        cropId: dto.cropId,
        name: dto.name,
        homologation: dto.homologation,
        iconUrl: dto.iconUrl,
        status: dto.status,
        scientificallyName: dto.scientificallyName,
        minTemp: dto.minTemp,
        maxTemp: dto.maxTemp,
        minRh: dto.minRh,
        maxRh: dto.maxRh,
        minPrecipitation: dto.minPrecip,
        maxPrecipitation: dto.maxPrecip,
        minElevation: dto.minElev,
        maxElevation: dto.maxElev,
        minSlope: dto.minSlope,
        maxSlope: dto.maxSlope,
        minSoilDepth: dto.minSoilDepth,
        cultivationFrequencyId: dto.cultivationFrequencyId,
        thumbnail: dto.thumbnail,
      );
    }).toList();
    await cropRepository.syncCrop(cropEntities);

    // ---------------- LIVESTOCK ----------------
    final livestockEntities = response.data.livestockList.map((dto) {
      return LivestockEntity(
        livestockId: dto.livestockId,
        name: dto.name,
        iconUrl: dto.iconUrl,
        status: dto.status,
        purposeId: dto.purposeId,
        climateDescription: dto.climateDescription,
        code: dto.code,
        thumbnail: dto.thumbnail,
      );
    }).toList();
    await livestockRepository.syncLivestock(livestockEntities);

    // ---------------- PASTURE ----------------
    final pastureEntities = response.data.pastureList.map((dto) {
      return PastureEntity(
        pastureId: dto.pastureId,
        name: dto.name,
        iconUrl: dto.iconUrl,
        status: dto.status,
        thumbnail: dto.thumbnail,
        scientificallyName: dto.scientificallyName,
        code: dto.code,
        minHarvestDay: dto.minHarvestDay,
        maxHarvestDay: dto.maxHarvestDay,
        minCarryingCapacity: dto.minCarryingCapacity,
        maxCarryingCapacity: dto.maxCarryingCapacity,
        minYield: dto.minYield,
        maxYield: dto.maxYield,
        minTemp: dto.minTemp,
        maxTemp: dto.maxTemp,
        minRh: dto.minRh,
        maxRh: dto.maxRh,
        minPrecip: dto.minPrecip,
        maxPrecip: dto.maxPrecip,
        minElev: dto.minElev,
        maxElev: dto.maxElev,
        pastureClassificationId: dto.pastureClassificationId,
        pastureCycleId: dto.pastureCycleId,
      );
    }).toList();
    await pastureRepository.syncPasture(pastureEntities);

    // ---------------- PASTURE CLASSIFICATIONS ----------------
    final pastureClassificationEntities = response.data.pastureClassifications
        .map((dto) {
          return PastureClassificationEntity(
            pastureClassificationId: dto.pastureClassificationId,
            name: dto.name,
            status: dto.status,
          );
        })
        .toList();
    await pastureClassificationRepository.syncPastureClassification(
      pastureClassificationEntities,
    );

    // ---------------- PASTURE CYCLES ----------------
    final pastureCycleEntities = response.data.pastureCycles.map((dto) {
      return PastureCycleEntity(
        pastureCycleId: dto.pastureCycleId,
        name: dto.name,
        status: dto.status,
      );
    }).toList();
    await pastureCycleRepository.syncPastureCycle(pastureCycleEntities);

    // ---------------- PASTURE FILES ----------------
    final pastureFileEntities = response.data.pastureFiles.map((dto) {
      return PastureFileEntity(
        pastureId: dto.pastureId,
        fileId: dto.fileId,
        imageUrl: dto.imageUrl,
      );
    }).toList();
    await pastureFileRepository.syncPastureFile(pastureFileEntities);

    // ---------------- PASTURE MANAGES ----------------
    final pastureManageEntities = response.data.pastureManages.map((dto) {
      return PastureManageEntity(
        pastureManageId: dto.pastureManageId,
        pastureId: dto.pastureId,
        pastureTypeManageId: dto.pastureTypeManageId,
        description: dto.description,
        position: dto.position,
      );
    }).toList();
    await pastureManageRepository.syncPastureManage(pastureManageEntities);

    // ---------------- PASTURE MANAGE TYPES ----------------
    final pastureManageTypeEntities = response.data.pastureManageTypes.map((
      dto,
    ) {
      return PastureManageTypeEntity(
        pastureTypeManageId: dto.pastureTypeManageId,
        name: dto.name,
        status: dto.status,
      );
    }).toList();
    await pastureManageTypeRepository.syncPastureManageType(
      pastureManageTypeEntities,
    );

    // ---------------- PASTURE NUTRITION ----------------
    final pastureNutritionEntities = response.data.pastureNutritions.map((dto) {
      return PastureNutritionEntity(
        pastureNutritionId: dto.pastureNutritionId,
        pastureId: dto.pastureId,
        description: dto.description,
        min: dto.min,
        max: dto.max,
        position: dto.position,
      );
    }).toList();
    await pastureNutritionRepository.syncPastureNutrition(
      pastureNutritionEntities,
    );

    // ---------------- PASTURE PASTURE USES ----------------
    final pasturePastureUseEntities = response.data.pasturePastureUses.map((
      dto,
    ) {
      return PasturePastureUseEntity(
        pastureId: dto.pastureId,
        pastureUseId: dto.pastureUseId,
      );
    }).toList();
    await pasturePastureUseRepository.syncPasturePastureUse(
      pasturePastureUseEntities,
    );

    // ---------------- PASTURE USES ----------------
    final pastureUseEntities = response.data.pastureUses.map((dto) {
      return PastureUseEntity(
        pastureUseId: dto.pastureUseId,
        name: dto.name,
        status: dto.status,
      );
    }).toList();
    await pastureUseRepository.syncPastureUse(pastureUseEntities);

    // ---------------- CULTIVATION FREQUENCIES ----------------
    final cultivationFrequencyEntities = response.data.cultivationFrequencies
        .map((dto) {
          return CultivationFrequencyEntity(
            cultivationFrequencyId: dto.cultivationFrequencyId,
            name: dto.name,
            description: dto.description,
            status: dto.status,
          );
        })
        .toList();
    await cultivationFrequencyRepository.syncCultivationFrequency(
      cultivationFrequencyEntities,
    );

    // ---------------- SOWING CALENDAR ----------------
    final sowingCalendarEntities = response.data.sowingCalendar.map((dto) {
      return SowingCalendarEntity(
        sowingCalendarId: dto.sowingCalendarId,
        farmId: dto.farmId,
        cropId: dto.cropId,
        sowingDate: dto.sowingDate,
        registrationDate: dto.registrationDate.toIso8601String(),
      );
    }).toList();
    await sowingCalendarRepository.syncSowingCalendar(sowingCalendarEntities);

    // ---------------- ONBOARDING ----------------
    final onboardingList = response.data.onboarding.onboardingList;
    final translationsOnboarding = response.data.onboarding.translationList;

    // To JSON
    final rawJsonOnboarding = onboardingList.map((e) => e.toJson()).toList();

    // Apply translations
    final translatedonboardingJson = applyTranslationToData(
      tableId: TableInfoEnum.onboarding.value,
      primaryKey: 'onboardingId',
      data: rawJsonOnboarding,
      translations: translationsOnboarding,
    );

    // Back to DTO
    final translatedonboardingDto = translatedonboardingJson
        .map((e) => OnboardingItemResponse.fromJson(e))
        .toList();

    // DTO → Entity
    final onboardingEntities = translatedonboardingDto.map((dto) {
      return OnboardingEntity(
        onboardingId: dto.onboardingId,
        title: dto.title,
        description: dto.description,
        image: dto.image,
      );
    }).toList();

    // Persist
    await onboardingRepository.syncOnboarding(onboardingEntities);

    // -------------------- USER TYPE --------------------
    final userTypeList = response.data.userType.userTypeList;
    final translationsUserType = response.data.userType.translationList;

    // Convert to JSON
    final rawJson = userTypeList.map((e) => e.toJson()).toList();

    // Apply translation
    final translatedJson = applyTranslationToData(
      tableId: TableInfoEnum.userType.value,
      primaryKey: 'userTypeId',
      data: rawJson,
      translations: translationsUserType,
    );

    // Back to DTO
    final translatedDto = translatedJson
        .map((e) => UserTypeItemResponse.fromJson(e))
        .toList();

    // DTO → Entity
    final userTypeEntities = translatedDto.map((dto) {
      return UserTypeEntity(
        userTypeId: dto.userTypeId,
        name: dto.name,
        description: dto.description,
        imageUrl: dto.imageUrl,
        status: dto.status,
      );
    }).toList();

    // Persist
    await userTypeRepository.syncUserType(userTypeEntities);

    // -------------------- DEPARTMENT --------------------
    final departmentsEntities = response.data.departments
        .map(
          (e) => DepartmentEntity(
            departmentId: e.departmentId,
            countryId: e.countryId,
            name: e.name,
            latitude: e.latitude,
            longitude: e.longitude,
            code: e.code,
          ),
        )
        .toList();

    // Persist
    await departmentRepository.syncDepartment(departmentsEntities);

    // -------------------- MEASUREMENT UNIT --------------------
    final measurementUnits = response.data.measurementUnit.measurementUnits;
    final measurementUnitsTranslations =
        response.data.measurementUnit.translations;

    // Convert to JSON
    final measurementUnitsRawJson = measurementUnits
        .map((e) => e.toJson())
        .toList();

    // Apply translation
    final measurementUnitsTranslatedJson = applyTranslationToData(
      tableId: TableInfoEnum.measurementUnit.value,
      primaryKey: 'measurementUnitId',
      data: measurementUnitsRawJson,
      translations: measurementUnitsTranslations,
    );

    // Back to DTO
    final measurementUnitsTranslatedDto = measurementUnitsTranslatedJson
        .map((e) => MeasurementUnitItemResponse.fromJson(e))
        .toList();

    // DTO → Entity
    final measurementUnitEntities = measurementUnitsTranslatedDto.map((dto) {
      return MeasurementUnitEntity(
        measurementUnitId: dto.measurementUnitId,
        name: dto.name,
        description: dto.description,
        abbreviation: dto.abbreviation,
        area: dto.area,
        weight: dto.weight,
        weather: dto.weather,
      );
    }).toList();

    // Persist
    await measurementUnitRepository.syncMeasurementUnit(
      measurementUnitEntities,
    );

    // ---------------- Purposes ----------------
    final purposeEntities = response.data.purposes.map((dto) {
      return PurposeEntity(
        purposeId: dto.purposeId,
        name: dto.name,
        status: dto.status,
      );
    }).toList();
    await purposeRepository.syncPurpose(purposeEntities);

    // ---------------- PESTS ----------------
    final pestEntities = response.data.pests.map((dto) {
      return PestEntity(
        pestId: dto.pestId,
        name: dto.name,
        description: dto.description,
        scientificallyName: dto.scientificallyName,
        damageCause: dto.damageCause,
        controlMeasures: dto.controlMeasures,
        status: dto.status,
        thumbnail: dto.thumbnail,
      );
    }).toList();
    await pestRepository.syncPest(pestEntities);

    // ---------------- PEST CROP ----------------
    final pestCropEntities = response.data.pestCrops.map((dto) {
      return PestCropEntity(pestId: dto.pestId, cropId: dto.cropId);
    }).toList();
    await pestCropRepository.syncPestCrop(pestCropEntities);

    // ---------------- DISEASE CROP ----------------
    final diseaseCropEntities = response.data.diseaseCrops.map((dto) {
      return DiseaseCropEntity(
        diseaseCropId: dto.diseaseCropId,
        name: dto.name,
        scientificallyName: dto.scientificallyName,
        description: dto.description,
        symptom: dto.symptom,
        controlMeasure: dto.controlMeasure,
        status: dto.status,
        thumbnail: dto.thumbnail,
      );
    }).toList();
    await diseaseCropRepository.syncDiseaseCrop(diseaseCropEntities);

    // ---------------- CROP DISEASE CROP ----------------
    final cropDiseaseCropEntities = response.data.cropDiseaseCrops.map((dto) {
      return CropDiseaseCropEntity(
        cropId: dto.cropId,
        diseaseCropId: dto.diseaseCropId,
      );
    }).toList();
    await cropDiseaseCropRepository.syncCropDiseaseCrop(
      cropDiseaseCropEntities,
    );

    // ---------------- PEST FILES ----------------
    final pestFileEntities = response.data.pestFiles.map((dto) {
      return PestFileEntity(
        pestId: dto.pestId,
        fileId: dto.fileId,
        imageUrl: dto.imageUrl,
      );
    }).toList();
    await pestFileRepository.syncPestFile(pestFileEntities);

    // ---------------- DISEASE CROP FILES ----------------
    final diseaseCropFileEntities = response.data.diseaseCropFiles.map((dto) {
      return DiseaseCropFileEntity(
        diseaseCropId: dto.diseaseCropId,
        fileId: dto.fileId,
        imageUrl: dto.imageUrl,
      );
    }).toList();
    await diseaseCropFileRepository.syncDiseaseCropFile(
      diseaseCropFileEntities,
    );

    // ---------------- GENDERS ----------------
    final genderEntities = response.data.genders.map((dto) {
      return GenderEntity(
        genderId: dto.genderId,
        name: dto.name,
        status: dto.status,
      );
    }).toList();
    await genderRepository.syncGender(genderEntities);

    // ---------------- LIVESTOCK BIRTH WEIGHTS ----------------
    final livestockBirthWeightEntities = response.data.livestockBirthWeights
        .map((dto) {
          return LivestockBirthWeightEntity(
            livestockId: dto.livestockId,
            genderId: dto.genderId,
            min: dto.min,
            max: dto.max,
          );
        })
        .toList();
    await livestockBirthWeightRepository.syncLivestockBirthWeight(
      livestockBirthWeightEntities,
    );

    // ---------------- LIVESTOCK CHARACTERISTICS ----------------
    final livestockCharacteristicEntities = response
        .data
        .livestockCharacteristics
        .map((dto) {
          return LivestockCharacteristicEntity(
            livestockCharacteristicId: dto.livestockCharacteristicId,
            livestockId: dto.livestockId,
            livestockCharacteristicTypeId: dto.livestockCharacteristicTypeId,
            description: dto.description,
            status: dto.status,
          );
        })
        .toList();
    await livestockCharacteristicRepository.syncLivestockCharacteristic(
      livestockCharacteristicEntities,
    );

    // ---------------- LIVESTOCK CHARACTERISTIC TYPES ----------------
    final livestockCharacteristicTypeEntities = response
        .data
        .livestockCharacteristicTypes
        .map((dto) {
          return LivestockCharacteristicTypeEntity(
            livestockCharacteristicTypeId: dto.livestockCharacteristicTypeId,
            name: dto.name,
            status: dto.status,
          );
        })
        .toList();
    await livestockCharacteristicTypeRepository.syncLivestockCharacteristicType(
      livestockCharacteristicTypeEntities,
    );

    // ---------------- LIVESTOCK MANAGEMENTS ----------------
    final livestockManagementEntities = response.data.livestockManagements.map((
      dto,
    ) {
      return LivestockManagementEntity(
        livestockManagementId: dto.livestockManagementId,
        livestockId: dto.livestockId,
        technologyLevelId: dto.technologyLevelId,
        managementTypeId: dto.managementTypeId,
        position: dto.position,
        description: dto.description,
      );
    }).toList();
    await livestockManagementRepository.syncLivestockManagement(
      livestockManagementEntities,
    );

    // ---------------- LIVESTOCK PRODUCTIVITY ----------------
    final livestockProductivityEntities = response.data.livestockProductivity
        .map((dto) {
          return LivestockProductivityEntity(
            livestockId: dto.livestockId,
            purposeId: dto.purposeId,
            measurementUnitId: dto.measurementUnitId,
            genderId: dto.genderId,
            min: dto.min,
            max: dto.max,
          );
        })
        .toList();
    await livestockProductivityRepository.syncLivestockProductivity(
      livestockProductivityEntities,
    );

    // ---------------- MANAGEMENT TYPES ----------------
    final managementTypeEntities = response.data.managementTypes.map((dto) {
      return ManagementTypeEntity(
        managementTypeId: dto.managementTypeId,
        name: dto.name,
        status: dto.status,
      );
    }).toList();
    await managementTypeRepository.syncManagementType(managementTypeEntities);

    // ---------------- TECHNOLOGY LEVELS ----------------
    final technologyLevelEntities = response.data.technologyLevels.map((dto) {
      return TechnologyLevelEntity(
        technologyLevelId: dto.technologyLevelId,
        name: dto.name,
        status: dto.status,
      );
    }).toList();
    await technologyLevelRepository.syncTechnologyLevel(
      technologyLevelEntities,
    );

    // ---------------- LIVESTOCK FILES ----------------
    final livestockFileEntities = response.data.livestockFiles.map((dto) {
      return LivestockFileEntity(
        livestockId: dto.livestockId,
        fileId: dto.fileId,
        imageUrl: dto.imageUrl,
      );
    }).toList();
    await livestockFileRepository.syncLivestockFile(livestockFileEntities);

    // ---------------- PARASITE FILES ----------------
    final parasiteFileEntities = response.data.parasiteFiles.map((dto) {
      return ParasiteFileEntity(
        parasiteId: dto.parasiteId,
        fileId: dto.fileId,
        imageUrl: dto.imageUrl,
      );
    }).toList();
    await parasiteFileRepository.syncParasiteFile(parasiteFileEntities);

    // ---------------- PARASITE LIVESTOCK ----------------
    final parasiteLivestockEntities = response.data.parasiteLivestock.map((
      dto,
    ) {
      return ParasiteLivestockEntity(
        parasiteLivestockId: dto.parasiteLivestockId,
        name: dto.name,
        parasiteLivestockClassificationId:
            dto.parasiteLivestockClassificationId,
        scientificallyName: dto.scientificallyName,
        status: dto.status,
        thumbnail: dto.thumbnail,
      );
    }).toList();
    await parasiteLivestockRepository.syncParasiteLivestock(
      parasiteLivestockEntities,
    );

    // ---------------- PARASITE LIVESTOCK CLASSIFICATIONS ----------------
    final parasiteLivestockClassificationEntities = response
        .data
        .parasiteLivestockClassifications
        .map((dto) {
          return ParasiteLivestockClassificationEntity(
            parasiteLivestockClassificationId:
                dto.parasiteLivestockClassificationId,
            name: dto.name,
            status: dto.status,
          );
        })
        .toList();
    await parasiteLivestockClassificationRepository
        .syncParasiteLivestockClassification(
          parasiteLivestockClassificationEntities,
        );

    // ---------------- PARASITE LIVESTOCK CONTROLS ----------------
    final parasiteLivestockControlEntities = response
        .data
        .parasiteLivestockControls
        .map((dto) {
          return ParasiteLivestockControlEntity(
            parasiteLivestockControlId: dto.parasiteLivestockControlId,
            parasiteLivestockId: dto.parasiteLivestockId,
            parasiteLivestockControlTypeId: dto.parasiteLivestockControlTypeId,
            description: dto.description,
            position: dto.position,
          );
        })
        .toList();
    await parasiteLivestockControlRepository.syncParasiteLivestockControl(
      parasiteLivestockControlEntities,
    );

    // ---------------- PARASITE LIVESTOCK CONTROL TYPES ----------------
    final parasiteLivestockControlTypeEntities = response
        .data
        .parasiteLivestockControlTypes
        .map((dto) {
          return ParasiteLivestockControlTypeEntity(
            parasiteLivestockControlTypeId: dto.parasiteLivestockControlTypeId,
            name: dto.name,
            status: dto.status,
          );
        })
        .toList();
    await parasiteLivestockControlTypeRepository
        .syncParasiteLivestockControlType(parasiteLivestockControlTypeEntities);

    // ---------------- PARASITE LIVESTOCK DAMAGES ----------------
    final parasiteLivestockDamageEntities = response
        .data
        .parasiteLivestockDamages
        .map((dto) {
          return ParasiteLivestockDamageEntity(
            parasiteLivestockDamageId: dto.parasiteLivestockDamageId,
            parasiteLivestockId: dto.parasiteLivestockId,
            description: dto.description,
            position: dto.position,
          );
        })
        .toList();
    await parasiteLivestockDamageRepository.syncParasiteLivestockDamage(
      parasiteLivestockDamageEntities,
    );

    // ---------------- DISEASE LIVESTOCK ----------------
    final diseaseLivestockEntities = response.data.diseaseLivestock.map((dto) {
      return DiseaseLivestockEntity(
        diseaseLivestockId: dto.diseaseLivestockId,
        diseaseLivestockClassificationId: dto.diseaseLivestockClassificationId,
        name: dto.name,
        causalAgent: dto.causalAgent,
        status: dto.status,
        thumbnail: dto.thumbnail,
      );
    }).toList();
    await diseaseLivestockRepository.syncDiseaseLivestock(
      diseaseLivestockEntities,
    );

    // ---------------- DISEASE LIVESTOCK CLASSIFICATIONS ----------------
    final diseaseLivestockClassificationEntities = response
        .data
        .diseaseLivestockClassifications
        .map((dto) {
          return DiseaseLivestockClassificationEntity(
            diseaseLivestockClassificationId:
                dto.diseaseLivestockClassificationId,
            name: dto.name,
            status: dto.status,
          );
        })
        .toList();
    await diseaseLivestockClassificationRepository
        .syncDiseaseLivestockClassification(
          diseaseLivestockClassificationEntities,
        );

    // ---------------- DISEASE LIVESTOCK FILES ----------------
    final diseaseLivestockFileEntities = response.data.diseaseLivestockFiles
        .map((dto) {
          return DiseaseLivestockFileEntity(
            diseaseLivestockId: dto.diseaseLivestockId,
            fileId: dto.fileId,
            imageUrl: dto.imageUrl,
          );
        })
        .toList();
    await diseaseLivestockFileRepository.syncDiseaseLivestockFile(
      diseaseLivestockFileEntities,
    );

    // ---------------- DISEASE LIVESTOCK PREVENTIONS ----------------
    final diseaseLivestockPreventionEntities = response
        .data
        .diseaseLivestockPreventions
        .map((dto) {
          return DiseaseLivestockPreventionEntity(
            diseaseLivestockPreventionId: dto.diseaseLivestockPreventionId,
            diseaseLivestockId: dto.diseaseLivestockId,
            description: dto.description,
            position: dto.position,
          );
        })
        .toList();
    await diseaseLivestockPreventionRepository.syncDiseaseLivestockPrevention(
      diseaseLivestockPreventionEntities,
    );

    // ---------------- DISEASE LIVESTOCK SYMPTOMS ----------------
    final diseaseLivestockSymptomEntities = response
        .data
        .diseaseLivestockSymptoms
        .map((dto) {
          return DiseaseLivestockSymptomEntity(
            diseaseLivestockSymptomId: dto.diseaseLivestockSymptomId,
            diseaseLivestockId: dto.diseaseLivestockId,
            description: dto.description,
            position: dto.position,
          );
        })
        .toList();
    await diseaseLivestockSymptomRepository.syncDiseaseLivestockSymptom(
      diseaseLivestockSymptomEntities,
    );

    // ---------------- DISEASE LIVESTOCK TRANSMISSIONS ----------------
    final diseaseLivestockTransmissionEntities = response
        .data
        .diseaseLivestockTransmissions
        .map((dto) {
          return DiseaseLivestockTransmissionEntity(
            diseaseLivestockTransmissionId: dto.diseaseLivestockTransmissionId,
            diseaseLivestockId: dto.diseaseLivestockId,
            description: dto.description,
            position: dto.position,
          );
        })
        .toList();
    await diseaseLivestockTransmissionRepository
        .syncDiseaseLivestockTransmission(diseaseLivestockTransmissionEntities);

    // ---------------- DISEASE LIVESTOCK TREATMENTS ----------------
    final diseaseLivestockTreatmentEntities = response
        .data
        .diseaseLivestockTreatments
        .map((dto) {
          return DiseaseLivestockTreatmentEntity(
            diseaseLivestockTreatmentId: dto.diseaseLivestockTreatmentId,
            diseaseLivestockId: dto.diseaseLivestockId,
            description: dto.description,
            position: dto.position,
          );
        })
        .toList();
    await diseaseLivestockTreatmentRepository.syncDiseaseLivestockTreatment(
      diseaseLivestockTreatmentEntities,
    );

    // ---------------- CROP FILES ----------------
    final cropFileEntities = response.data.cropFiles.map((dto) {
      return CropFileEntity(
        cropId: dto.cropId,
        fileId: dto.fileId,
        imageUrl: dto.imageUrl,
      );
    }).toList();
    await cropFileRepository.syncCropFile(cropFileEntities);

    // ---------------- CROP PRACTICES ----------------
    final cropPracticeEntities = response.data.cropPractices.map((dto) {
      return CropPracticeEntity(
        cropPracticeId: dto.cropPracticeId,
        cropId: dto.cropId,
        stageId: dto.stageId,
        position: dto.position,
        description: dto.description,
      );
    }).toList();
    await cropPracticeRepository.syncCropPractice(cropPracticeEntities);

    // ---------------- CROP VARIETIES ----------------
    final cropVarietyEntities = response.data.cropVarieties.map((dto) {
      return CropVarietyEntity(
        cropVarietyId: dto.cropVarietyId,
        cropId: dto.cropId,
        name: dto.name,
        status: dto.status,
      );
    }).toList();
    await cropVarietyRepository.syncCropVariety(cropVarietyEntities);

    // ---------------- STAGES ----------------
    final stageEntities = response.data.stages.map((dto) {
      return StageEntity(
        stageId: dto.stageId,
        name: dto.name,
        status: dto.status,
      );
    }).toList();
    await stageRepository.syncStage(stageEntities);

    // -------------------- ACHIEVEMENT--------------------
    final achievements = response.data.achievements
        .map(
          (e) => AchievementEntity(
            achievementId: e.achievementId,
            name: e.name,
            description: e.description,
            imagenUrl: e.imagenUrl,
            iconUrl: e.iconUrl,
            firstAchievement: e.firstAchievement,
            achievementTypeId: e.achievementTypeId,
          ),
        )
        .toList();

    // Persist
    await achievementRepository.syncAchievement(achievements);

    // -------------------- ACHIEVEMENT EVENT --------------------
    final achievementEvents = response.data.achievementEvents
        .map(
          (e) => AchievementEventEntity(
            achievementId: e.achievementId,
            eventId: e.eventId,
            ruleTypeId: e.ruleTypeId,
            targetCount: e.targetCount,
          ),
        )
        .toList();

    // Persist
    await achievementEventRepository.syncAchievementEvent(achievementEvents);

    // -------------------- EVENT --------------------
    final events = response.data.events
        .map(
          (e) => EventEntity(
            eventId: e.eventId,
            name: e.name,
            description: e.description,
          ),
        )
        .toList();

    // Persist
    await eventRepository.syncEvent(events);

    // ---------------- PRODUCER EXPERIENCES ----------------
    final producerExperienceEntities = response.data.producerExperiences.map((
      dto,
    ) {
      return ProducerExperienceEntity(
        producerExperienceId: dto.producerExperienceId,
        name: dto.name,
        description: dto.description,
        status: dto.status,
        sortOrder: dto.sortOrder,
      );
    }).toList();
    await producerExperienceRepository.syncProducerExperience(
      producerExperienceEntities,
    );

    // ---------------- SEED CATEGORIES ----------------
    final seedCategoryEntities = response.data.seedCategories.map((dto) {
      return SeedCategoryEntity(
        seedCategoryId: dto.seedCategoryId,
        name: dto.name,
        description: dto.description,
        status: dto.status,
        sortOrder: dto.sortOrder,
      );
    }).toList();
    await seedCategoryRepository.syncSeedCategory(seedCategoryEntities);

    // ---------------- IRRIGATION WATER SOURCES ----------------
    final irrigationWaterSourceEntities = response.data.irrigationWaterSources
        .map((dto) {
          return IrrigationWaterSourceEntity(
            irrigationWaterSourceId: dto.irrigationWaterSourceId,
            name: dto.name,
            description: dto.description,
            status: dto.status,
          );
        })
        .toList();
    await irrigationWaterSourceRepository.syncIrrigationWaterSource(
      irrigationWaterSourceEntities,
    );

    // ---------------- ASSESSMENT ----------------
    final assessmentList = response.data.assessments;
    
    final assessmentEntities = assessmentList.map((dto) {
      return AssessmentEntity(
        assessmentId: dto.assessmentId,
        name: dto.name,
        description: dto.description,
        imageUrl: dto.imageUrl,
      );
    }).toList();
    await assessmentRepository.syncAssessment(assessmentEntities);

    // ---------------- QUESTION TYPE ----------------
    final questionTypeEntities = response.data.questionTypes.map((dto) {
      return QuestionTypeEntity(
        questionTypeId: dto.questionTypeId,
        name: dto.name,
      );
    }).toList();
    await questionTypeRepository.syncQuestionType(questionTypeEntities);

    // ---------------- QUESTION ----------------
    final questionEntities = response.data.questions.map((dto) {
      return QuestionEntity(
        questionId: dto.questionId,
        assessmentId: dto.assessmentId,
        questionTypeId: dto.questionTypeId,
        name: dto.name,
        positiveMessage: dto.positiveMessage,
        negativeMessage: dto.negativeMessage,
        positiveScore: dto.positiveScore,
        negativeScore: dto.negativeScore,
        imageUrl: dto.imageUrl,
        positiveImageUrl: dto.positiveImageUrl,
        negativeImageUrl: dto.negativeImageUrl,
        positiveTitle: dto.positiveTitle,
        negativeTitle: dto.negativeTitle,
        dependencyQuestionId: dto.dependencyQuestionId,
        dependencyAnswer: dto.dependencyAnswer,
        autoAnswer: dto.autoAnswer,
      );
    }).toList();
    await questionRepository.syncQuestion(questionEntities);

    // ---------------- RESILIENCE LEVEL ----------------
    final resilienceLevelEntities = response.data.resilienceLevels.map((dto) {
      return ResilienceLevelEntity(
        resilienceLevelId: dto.resilienceLevelId,
        name: dto.name,
        message: dto.message,
        criteria: dto.criteria,
        scoreMin: dto.scoreMin,
        scoreMax: dto.scoreMax,
        imageUrl: dto.imageUrl,
      );
    }).toList();
    await resilienceLevelRepository.syncResilienceLevel(resilienceLevelEntities);

    // -------------------- MAP CLASSIFICATION --------------------
    // DTO → Entity
    final mapClassificationEntities = response.data.mapClassifications.map((dto) {
      return MapClassificationEntity(
        mapClassificationId: dto.mapClassificationId,
        mapTypeId: dto.mapTypeId,
        name: dto.name,
        description: dto.description,
        homologation: dto.homologation,
        status: dto.status,
      );
    }).toList();

    // Persist
    await mapClassificationRepository.syncMapClassifications(mapClassificationEntities);

  }

  Future<void> syncUserInformation() async {
    final UserInformationSyncResponse response = await syncController
        .syncUserInformation();

    // ---------------- USER CROPS ----------------
    final userCropEntities = response.data.userCropList.map((dto) {
      return UserCropEntity(
        userId: dto.userId,
        cropId: dto.cropId,
        status: dto.status,
      );
    }).toList();
    await userCropRepository.syncUserCrop(userCropEntities);

    // ---------------- USER LIVESTOCK ----------------
    final userLivestockEntities = response.data.userLivestockList.map((dto) {
      return UserLivestockEntity(
        userId: dto.userId,
        livestockId: dto.livestockId,
        status: dto.status,
      );
    }).toList();
    await userLivestockRepository.syncUserLivestock(userLivestockEntities);

    // ---------------- USER PASTURE ----------------
    final userPastureEntities = response.data.userPastureList.map((dto) {
      return UserPastureEntity(
        userId: dto.userId,
        pastureId: dto.pastureId,
        status: dto.status,
      );
    }).toList();
    await userPastureRepository.syncUserPasture(userPastureEntities);

    // -------------------- FARMS --------------------
    final farmsEntities = response.data.farms
        .map(
          (e) => FarmEntity(
            farmId: e.farmId,
            uuid: e.uuid,
            latitude: e.latitude,
            longitude: e.longitude,
            name: e.name,
            plantingArea: e.plantingArea,
            measurementUnitId: e.measurementUnitId,
            departmentId: e.departmentId,
            departmentName: e.departamentName,
            userId: e.userId,
          ),
        )
        .toList();

    // Persist
    await farmRepository.syncFarm(farmsEntities);

    // -------------------- LOCATIONS --------------------
    final locationsEntities = response.data.locations
        .map(
          (e) => LocationEntity(
            locationId: e.locationId,
            name: e.name,
            latitude: e.latitude,
            longitude: e.longitude,
            plantingArea: e.plantingArea,
            measurementUnitId: e.measurementUnitId,
            departmentId: e.departmentId,
            countryId: e.countryId,
            userId: e.userId,
            uuid: e.uuid,
            status: e.status,
          ),
        )
        .toList();

    // Persist
    await locationRepository.syncLocation(locationsEntities);

    // -------------------- Farm Crops --------------------
    final farmCrops = response.data.farmCrops
        .map((e) => FarmCropEntity(farmId: e.farmId, cropId: e.cropId))
        .toList();

    // Persist
    await farmCropRepository.syncFarmCrop(farmCrops);

    // -------------------- Farm Livestock --------------------
    final farmlivestock = response.data.farmLivestock
        .map(
          (e) =>
              FarmLivestockEntity(farmId: e.farmId, livestockId: e.livestockId),
        )
        .toList();

    // Persist
    await farmLivestockRepository.syncFarmLivestock(farmlivestock);

    // -------------------- Farm Livestock --------------------
    final farmPastures = response.data.farmPastures
        .map((e) => FarmPastureEntity(farmId: e.farmId, pastureId: e.pastureId))
        .toList();

    // Persist
    await farmPastureRepository.syncFarmPasture(farmPastures);

    // -------------------- User crop Favorites --------------------
    final userCropFavorites = response.data.userCropFavorites
        .map((e) => UserCropFavoriteEntity(userId: e.userId, cropId: e.cropId))
        .toList();

    // Persist
    await userCropFavoriteRepository.syncUserCropFavorite(userCropFavorites);

    // -------------------- User Livestock Favorites --------------------
    final userLivestockFavorites = response.data.userLivestockFavorites
        .map(
          (e) => UserLivestockFavoriteEntity(
            userId: e.userId,
            livestockId: e.livestockId,
          ),
        )
        .toList();

    // Persist
    await userLivestockFavoriteRepository.syncUserLivestockFavorite(
      userLivestockFavorites,
    );

    // -------------------- User Pasture Favorites --------------------
    final userPastureFavorites = response.data.userPastureFavorites
        .map(
          (e) => UserPastureFavoriteEntity(
            userId: e.userId,
            pastureId: e.pastureId,
          ),
        )
        .toList();

    // Persist
    await userPastureFavoriteRepository.syncUserPastureFavorite(
      userPastureFavorites,
    );

    // -------------------- User Pest Favorites --------------------
    final userPestFavorites = response.data.userPestFavorites
        .map((e) => UserPestFavoriteEntity(userId: e.userId, pestId: e.pestId))
        .toList();

    // Persist
    await userPestFavoriteRepository.syncUserPestFavorite(userPestFavorites);

    // -------------------- User Disease Crop Favorites --------------------
    final userDiseaseCropFavorites = response.data.userDiseaseCropFavorites
        .map(
          (e) => UserDiseaseCropFavoriteEntity(
            userId: e.userId,
            diseaseCropId: e.diseaseCropId,
          ),
        )
        .toList();

    // Persist
    await userDiseaseCropFavoriteRepository.syncUserDiseaseCropFavorite(
      userDiseaseCropFavorites,
    );

    // -------------------- User Parasite Livestock Favorites --------------------
    final userParasiteLivestockFavorites = response
        .data
        .userParasiteLivestockFavorites
        .map(
          (e) => UserParasiteLivestockFavoriteEntity(
            userId: e.userId,
            parasiteLivestockId: e.parasiteLivestockId,
          ),
        )
        .toList();

    // Persist
    await userParasiteLivestockFavoriteRepository
        .syncUserParasiteLivestockFavorite(userParasiteLivestockFavorites);

    // -------------------- User Disease Livestock Favorites --------------------
    final userDiseaseLivestockFavorites = response
        .data
        .userDiseaseLivestockFavorites
        .map(
          (e) => UserDiseaseLivestockFavoriteEntity(
            userId: e.userId,
            diseaseLivestockId: e.diseaseLivestockId,
          ),
        )
        .toList();

    // Persist
    await userDiseaseLivestockFavoriteRepository
        .syncUserDiseaseLivestockFavorite(userDiseaseLivestockFavorites);

    // -------------------- User Achievement --------------------
    final userAchievements = response.data.userAchievements
        .map(
          (e) => UserAchievementEntity(
            userId: e.userId,
            achievementId: e.achievementId,
            earnedAt: e.earnedAt.toIso8601String(),
          ),
        )
        .toList();

    // Persist
    await userAchievementRepository.syncUserAchievement(userAchievements);

    // -------------------- User Achievement Event --------------------
    final userAchievementEvents = response.data.userAchievementEvents
        .map(
          (e) => UserAchievementEventEntity(
            userId: e.userId,
            achievementId: e.achievementId,
            eventId: e.eventId,
            quantity: e.quantity,
            status: e.status,
          ),
        )
        .toList();

    // Persist
    await userAchievementEventRepository.syncUserAchievementEvent(userAchievementEvents);

    // -------------------- SUBMISSIONS --------------------
    final submissionEntities = response.data.submissions.map((dto) {
      return SubmissionEntity(
        submissionId: dto.submissionId,
        assessmentId: dto.assessmentId,
        userId: dto.userId,
        submittedAt: dto.submittedAt.toIso8601String(),
        totalScore: dto.totalScore,
      );
    }).toList();
    await submissionRepository.syncSubmissions(submissionEntities);

  }
}
