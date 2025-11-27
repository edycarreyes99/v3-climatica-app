import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/department_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/crop_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/livestock_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/onboarding_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/pasture_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/sync_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/api/dio_client.dart';
import 'package:v3_climatica_app/data/api/services/auth_service.dart';
import 'package:v3_climatica_app/data/api/services/department_service.dart';
import 'package:v3_climatica_app/data/api/services/country_service.dart';
import 'package:v3_climatica_app/data/api/services/crop_service.dart';
import 'package:v3_climatica_app/data/api/services/livestock_service.dart';
import 'package:v3_climatica_app/data/api/services/onboarding_service.dart';
import 'package:v3_climatica_app/data/api/services/pasture_service.dart';
import 'package:v3_climatica_app/data/api/services/user_service.dart';
import 'package:v3_climatica_app/data/api/services/user_type_service.dart';
import 'package:v3_climatica_app/data/db/app_database.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/db/dao/country_department_dao.dart';
import 'package:v3_climatica_app/data/db/dao/crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/onboarding_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/country_service_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/plot_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/repositories/department_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/country_service_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/plot_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/domain/providers/auth_provider.dart';
import 'package:v3_climatica_app/domain/providers/department_provider.dart';
import 'package:v3_climatica_app/domain/providers/plot_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_provider.dart';
import 'package:v3_climatica_app/domain/providers/country_provider.dart';
import 'package:v3_climatica_app/domain/providers/crop_provider.dart';
import 'package:v3_climatica_app/domain/providers/livestock_provider.dart';
import 'package:v3_climatica_app/domain/providers/onboarding_provider.dart';
import 'package:v3_climatica_app/domain/providers/pasture_provider.dart';
import 'package:v3_climatica_app/domain/providers/sync_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_type_provider.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen_provider.dart';
import 'package:v3_climatica_app/domain/services/auth_service.dart';
import 'package:v3_climatica_app/domain/services/country_service.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/onboarding_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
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
import 'package:v3_climatica_app/presentation/interest/interest_screen_provider.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_screen_provider.dart';
import 'package:v3_climatica_app/presentation/plot/choose_plot_location_screen_provider.dart';
import 'package:v3_climatica_app/shared_preferences.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/presentation/interest/interest_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/meteoblue/meteoblue_provider.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_provider.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_provider.dart';
import 'package:v3_climatica_app/presentation/splash/splash_provider.dart';
import 'package:v3_climatica_app/presentation/sycn/sync_provider.dart';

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
  locator.registerLazySingleton<CountryServiceDao>(
    () => database.countryServiceDao,
  );
  locator.registerLazySingleton<DepartmentDao>(() =>
  database.departmentDao);
  locator.registerLazySingleton<PlotDao>(() =>
  database.plotDao);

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
  locator.registerLazySingleton(() => PlotRepository(locator()));

  // ******************************************************************
  // ************************* CONTROLLERS ****************************
  // ******************************************************************
  locator.registerLazySingleton(() => CountryController(dio: locator()));
  locator.registerLazySingleton(() => AuthController(dio: locator()));
  locator.registerLazySingleton(() => UserController(dio: locator()));
  locator.registerLazySingleton(() => SyncController(dio: locator()));
  locator.registerLazySingleton(() => OnboardingController(dio: locator()));
  locator.registerLazySingleton(() => UserController(dio: locator()));
  locator.registerLazySingleton(() => UserTypeController(dio: locator()));
  locator.registerLazySingleton(() => CropController(dio: locator()));
  locator.registerLazySingleton(() => LivestockController(dio: locator()));
  locator.registerLazySingleton(() => PastureController(dio: locator()));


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
    () => CountryServiceService(countryServiceRepository: locator()),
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

  locator.registerLazySingleton<DepartmentProvider>(() =>
      DepartmentProvider(repository: locator(), controller: locator()),);

  locator.registerLazySingleton<ChoosePlotLocationScreenProvider>(() =>
      ChoosePlotLocationScreenProvider(),);

  locator.registerLazySingleton<PlotProvider>(() =>
      PlotProvider(plotRepository: locator()),);

  // Wait for all async singletons to be ready
  await locator.allReady();
}
