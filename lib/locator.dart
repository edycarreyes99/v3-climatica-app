import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/farm_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/meteoblue_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/openweather_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/sync_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/api/dio_client.dart';
import 'package:v3_climatica_app/data/db/app_database.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/db/dao/country_service_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/department_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_highlight_dao.dart';
import 'package:v3_climatica_app/data/db/dao/land_tenure_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/measurement_unit_dao.dart';
import 'package:v3_climatica_app/data/db/dao/onboarding_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/farm_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/repositories/department_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_highlight_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/land_tenure_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/measurement_unit_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/country_service_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/domain/services/auth_service.dart';
import 'package:v3_climatica_app/domain/services/country_service.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/farm_highlight_service.dart';
import 'package:v3_climatica_app/domain/services/meteoblue_service.dart';
import 'package:v3_climatica_app/domain/services/openweather_service.dart';
import 'package:v3_climatica_app/domain/services/land_tenure_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/onboarding_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/service_service.dart';
import 'package:v3_climatica_app/domain/services/sync_service.dart';
import 'package:v3_climatica_app/domain/services/user_crop_service.dart';
import 'package:v3_climatica_app/domain/services/user_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/user_pasture_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/domain/services/user_type_service.dart';
import 'package:v3_climatica_app/locale_provider.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_provider.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_provider.dart';
import 'package:v3_climatica_app/presentation/farm/choose_farm_location_provider.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/presentation/interest/interest_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/meteoblue/meteoblue_provider.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_provider.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_provider.dart';
import 'package:v3_climatica_app/presentation/profile/profile_provider.dart';
import 'package:v3_climatica_app/presentation/splash/splash_provider.dart';
import 'package:v3_climatica_app/presentation/start/start_provider.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/sycn/sync_provider.dart';
import 'package:v3_climatica_app/presentation/user/update_user_info_provider.dart';

// Service Locator
final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  await dotenv.load(fileName: ".env");
  final baseUrl = dotenv.env['BASE_URL'] ?? 'http://localhost:3000';

  // database instance async
  final database = await $FloorAppDatabase
      .databaseBuilder('app_database.db')
      .build();

  locator.registerSingletonAsync<AuthPreferences>(() async {
    return await AuthPreferences.getInstance();
  });

  // wait until AuthPreferences is ready
  await locator.isReady<AuthPreferences>();
  final authPrefs = locator<AuthPreferences>();

  //Provider language
  locator.registerLazySingleton<LocaleProvider>(() => LocaleProvider());

  // ==============================
  // DIO CLIENT CONFIGURATION
  // ==============================
  final dioClient = DioClient(authPrefs, baseUrl);
  locator.registerLazySingleton<Dio>(() => dioClient.dio);

  locator.registerLazySingleton<NotificationService>(
    () => NotificationService(),
  );

  // ******************************************************************
  // ***************************** DAO ********************************
  // ******************************************************************
  locator.registerLazySingleton<CountryDao>(() => database.countryDao);
  locator.registerLazySingleton<OnboardingDao>(() => database.onboardingDao);
  locator.registerLazySingleton<UserTypeDao>(() => database.userTypeDao);
  locator.registerLazySingleton<UserDao>(() => database.userDao);
  locator.registerLazySingleton<CropDao>(() => database.cropDao);
  locator.registerLazySingleton<LivestockDao>(() => database.livestockDao);
  locator.registerLazySingleton<PastureDao>(() => database.pastureDao);
  locator.registerLazySingleton<UserCropDao>(() => database.userCropDao);
  locator.registerLazySingleton<UserLivestockDao>(
    () => database.userLivestockDao,
  );
  locator.registerLazySingleton<UserPastureDao>(() => database.userPastureDao);
  locator.registerLazySingleton<DepartmentDao>(() => database.departmentDao);
  locator.registerLazySingleton<FarmDao>(() => database.farmDao);
  locator.registerLazySingleton<CountryServiceDao>(
    () => database.countryServiceDao,
  );
  locator.registerLazySingleton<LandTenureDao>(() => database.landTenureDao);
  locator.registerLazySingleton<MeasurementUnitDao>(
    () => database.measurementUnitDao,
  );
  locator.registerLazySingleton<FarmHighlightDao>(
    () => database.farmHighlightDao,
  );

  // ******************************************************************
  // ************************** REPOSITORY ****************************
  // ******************************************************************
  locator.registerLazySingleton(() => CountryRepository(locator()));
  locator.registerLazySingleton(() => OnboardingRepository(locator()));
  locator.registerLazySingleton(() => UserRepository(locator()));
  locator.registerLazySingleton(() => UserTypeRepository(locator()));
  locator.registerLazySingleton(() => CropRepository(locator()));
  locator.registerLazySingleton(() => PastureRepository(locator()));
  locator.registerLazySingleton(() => LivestockRepository(locator()));
  locator.registerLazySingleton(() => UserCropRepository(locator()));
  locator.registerLazySingleton(() => UserLivestockRepository(locator()));
  locator.registerLazySingleton(() => UserPastureRepository(locator()));
  locator.registerLazySingleton(() => CountryServiceRepository(locator()));
  locator.registerLazySingleton(() => DepartmentRepository(locator()));
  locator.registerLazySingleton(() => FarmRepository(locator()));
  locator.registerLazySingleton(() => LandTenureRepository(locator()));
  locator.registerLazySingleton(() => MeasurementUnitRepository(locator()));
  locator.registerLazySingleton(() => FarmHighlightRepository(locator()));

  // ******************************************************************
  // ************************* CONTROLLERS ****************************
  // ******************************************************************
  locator.registerLazySingleton(() => CountryController(dio: locator()));
  locator.registerLazySingleton(() => UserController(dio: locator()));
  locator.registerLazySingleton(() => SyncController(dio: locator()));
  locator.registerLazySingleton(() => AuthController(dio: locator()));
  locator.registerLazySingleton(() => FarmController(dio: locator()));
  locator.registerLazySingleton(() => OpenWeatherController(dio: locator()));
  locator.registerLazySingleton(() => MeteoblueController(dio: locator()));

  // ******************************************************************
  // *************************** SERVICE ******************************
  // ******************************************************************
  locator.registerLazySingleton(
    () => SyncService(
      syncController: locator(),
      cropRepository: locator(),
      livestockRepository: locator(),
      pastureRepository: locator(),
      onboardingRepository: locator(),
      userTypeRepository: locator(),
      userCropRepository: locator(),
      userLivestockRepository: locator(),
      userPastureRepository: locator(),
      countryController: locator(),
      countryRepository: locator(),
      departmentRepository: locator(),
      farmRepository: locator(),
      landTenureRepository: locator(),
      measurementUnitRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => CountryService(
      countryController: locator(),
      countryRepository: locator(),
    ),
  );
  locator.registerLazySingleton(
    () => AuthService(
      controller: locator(),
      userRepository: locator(),
      countryServiceRepository: locator(),
    ),
  );

  locator.registerLazySingleton(
    () => OnboardingService(onboardingRepository: locator()),
  );
  locator.registerLazySingleton(() => UserTypeService(repository: locator()));
  locator.registerLazySingleton(
    () => UserService(
      userRepository: locator(),
      userController: locator(),
      userCropRepository: locator(),
      userLivestockRepository: locator(),
      userPastureRepository: locator(),
      authPreferences: authPrefs,
    ),
  );
  locator.registerLazySingleton(() => CropService(cropRepository: locator()));
  locator.registerLazySingleton(
    () => LivestockService(livestockRepository: locator()),
  );
  locator.registerLazySingleton(
    () => PastureService(pastureRepository: locator()),
  );
  locator.registerLazySingleton(
    () => UserCropService(
      userCropRepository: locator(),
      authPreferences: authPrefs,
    ),
  );
  locator.registerLazySingleton(
    () => UserLivestockService(
      userLivestockRepository: locator(),
      authPreferences: authPrefs,
    ),
  );
  locator.registerLazySingleton(
    () => UserPastureService(repository: locator(), authPreferences: authPrefs),
  );
  locator.registerLazySingleton(
    () => FarmService(
      farmRepository: locator(),
      authPreferences: locator(),
      farmController: locator(),
    ),
  );
  locator.registerLazySingleton(() => DepartmentService(repository: locator()));

  locator.registerLazySingleton(
    () => CountryServiceService(countryServiceRepository: locator()),
  );
  locator.registerLazySingleton<MeasurementUnitService>(
    () => MeasurementUnitService(measurementUnitRepository: locator()),
  );
  locator.registerLazySingleton<LandTenureService>(
    () => LandTenureService(landTenureRepository: locator()),
  );

  locator.registerLazySingleton<FarmHighlightService>(
    () => FarmHighlightService(
      farmHighlightRepository: locator(),
      farmController: locator(),
    ),
  );

  locator.registerLazySingleton<OpenweatherService>(
    () => OpenweatherService(openWeatherController: locator()),
  );

  locator.registerLazySingleton<MeteoblueService>(
    () => MeteoblueService(meteoblueController: locator()),
  );

  // ******************************************************************
  // ************************** PROVIDERS *****************************
  // ******************************************************************

  locator.registerLazySingleton<SyncProvider>(() => SyncProvider());
  locator.registerLazySingleton<SplashProvider>(() => SplashProvider());
  locator.registerLazySingleton<PhoneRegistrationProvider>(
    () => PhoneRegistrationProvider(),
  );
  locator.registerLazySingleton<CodeVerificationProvider>(
    () => CodeVerificationProvider(),
  );
  locator.registerLazySingleton<OnboardingProvider>(() => OnboardingProvider());
  locator.registerLazySingleton<ChooseUserTypeProvider>(
    () => ChooseUserTypeProvider(),
  );
  locator.registerLazySingleton<InterestProvider>(() => InterestProvider());
  locator.registerLazySingleton<MainProvider>(() => MainProvider());
  locator.registerLazySingleton<MeteoblueProvider>(() => MeteoblueProvider());

  locator.registerLazySingleton<ChooseFarmLocationProvider>(
    () => ChooseFarmLocationProvider(),
  );
  locator.registerLazySingleton<StartProvider>(() => StartProvider());
  locator.registerLazySingleton<ForecastProvider>(() => ForecastProvider());

  locator.registerLazySingleton<UpdateUserInfoProvider>(
    () => UpdateUserInfoProvider(),
  );

  locator.registerLazySingleton<ProfileProvider>(() => ProfileProvider());

  // Wait for all async singletons to be ready
  await locator.allReady();
}
