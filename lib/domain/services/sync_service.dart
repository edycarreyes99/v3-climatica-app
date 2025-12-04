import 'package:v3_climatica_app/core/enums/table_info_enum.dart';
import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/sync_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/country/country_sync_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/catalog_sync_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/land_tenure_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/measurement_unit_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/onboarding_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_information_sync_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_types_data_response.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';

import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/department_entity.dart';
import 'package:v3_climatica_app/data/db/entities/land_tenure_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/measurement_unit_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_entity.dart';
import 'package:v3_climatica_app/data/db/entities/onboarding_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/department_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/land_tenure_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/measurement_unit_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/domain/helpers/translation_helper.dart';

class SyncService {
  final SyncController syncController;
  final CountryController countryController;
  final CountryRepository countryRepository;

  // Local repositories
  final CropRepository cropRepository;
  final LivestockRepository livestockRepository;
  final PastureRepository pastureRepository;
  final OnboardingRepository onboardingRepository;
  final UserTypeRepository userTypeRepository;

  final UserCropRepository userCropRepository;
  final UserLivestockRepository userLivestockRepository;
  final UserPastureRepository userPastureRepository;

  final DepartmentRepository departmentRepository;

  final FarmRepository farmRepository;

  final LandTenureRepository landTenureRepository;

  final MeasurementUnitRepository measurementUnitRepository;

  SyncService({
    required this.syncController,
    required this.countryController,
    required this.countryRepository,
    required this.cropRepository,
    required this.livestockRepository,
    required this.pastureRepository,
    required this.onboardingRepository,
    required this.userTypeRepository,
    required this.userCropRepository,
    required this.userLivestockRepository,
    required this.userPastureRepository,
    required this.departmentRepository,
    required this.farmRepository,
    required this.landTenureRepository,
    required this.measurementUnitRepository,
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
        imageUrl: dto.imageUrl,
        status: dto.status,
      );
    }).toList();
    await cropRepository.syncCrop(cropEntities);

    // ---------------- LIVESTOCK ----------------
    final livestockEntities = response.data.livestockList.map((dto) {
      return LivestockEntity(
        livestockId: dto.livestockId,
        name: dto.name,
        imageUrl: dto.imageUrl,
        status: dto.status,
      );
    }).toList();
    await livestockRepository.syncLivestock(livestockEntities);

    // ---------------- PASTURE ----------------
    final pastureEntities = response.data.pastureList.map((dto) {
      return PastureEntity(
        pastureId: dto.pastureId,
        name: dto.name,
        imageUrl: dto.imageUrl,
        status: dto.status,
      );
    }).toList();
    await pastureRepository.syncPasture(pastureEntities);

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
    final departmentsEntities = response.data.departmentList
        .map(
          (e) => DepartmentEntity(
            countryId: e.countryId,
            name: e.name,
            latitude: e.latitude,
            longitude: e.longitude,
            countryEntryNumber: e.countryEntryNumber,
            code: e.code,
          ),
        )
        .toList();

    // Persist
    await departmentRepository.syncDepartment(departmentsEntities);

    // -------------------- LAND TENURE --------------------
    final landTenures = response.data.landTenure.landTenures;
    final landTenuresTranslations = response.data.landTenure.translations;

    // Convert to JSON
    final landTenuresRawJson = landTenures.map((e) => e.toJson()).toList();

    // Apply translation
    final landTenuresTranslatedJson = applyTranslationToData(
      tableId: TableInfoEnum.landTenure.value,
      primaryKey: 'landTenureId',
      data: landTenuresRawJson,
      translations: landTenuresTranslations,
    );

    // Back to DTO
    final landTenureTranslatedDto = landTenuresTranslatedJson
        .map((e) => LandTenureItemResponse.fromJson(e))
        .toList();

    // DTO → Entity
    final landTenuresEntities = landTenureTranslatedDto.map((dto) {
      return LandTenureEntity(
        landTenureId: dto.landTenureId,
        name: dto.name,
        description: dto.description,
      );
    }).toList();

    // Persist
    await landTenureRepository.syncLandTenure(landTenuresEntities);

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

    // -------------------- PLOTS --------------------
    final farmsEntities = response.data.farmList
        .map(
          (e) => FarmEntity(
            farmId: e.farmId,
            uuid: e.uuid,
            latitude: e.latitude,
            longitude: e.longitude,
            name: e.name,
            plantingArea: e.plantingArea,
            measurementUnit: e.measurementUnit,
            landTenure: e.landTenure,
            departmentId: e.departmentId,
            countryId: e.countryId,
            userId: e.userId,
          ),
        )
        .toList();

    // Persist
    await farmRepository.syncFarm(farmsEntities);
  }
}
