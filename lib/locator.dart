import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/crop_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/livestock_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/onboarding_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/pasture_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/user_crop_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/user_livestock_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/user_pasture_controller.dart';
import 'package:v3_climatica_app/data/api/controllers/user_type_controller.dart';
import 'package:v3_climatica_app/data/api/dio_client.dart';
import 'package:v3_climatica_app/data/api/services/auth_service.dart';
import 'package:v3_climatica_app/data/api/services/country_service.dart';
import 'package:v3_climatica_app/data/api/services/crop_service.dart';
import 'package:v3_climatica_app/data/api/services/livestock_service.dart';
import 'package:v3_climatica_app/data/api/services/onboarding_service.dart';
import 'package:v3_climatica_app/data/api/services/pasture_service.dart';
import 'package:v3_climatica_app/data/api/services/user_crop_service.dart';
import 'package:v3_climatica_app/data/api/services/user_livestock_service.dart';
import 'package:v3_climatica_app/data/api/services/user_pasture_service.dart';
import 'package:v3_climatica_app/data/api/services/user_service.dart';
import 'package:v3_climatica_app/data/api/services/user_type_service.dart';
import 'package:v3_climatica_app/data/db/app_database.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/db/dao/crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/onboarding_dao.dart';
import 'package:v3_climatica_app/data/db/dao/pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_crop_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/onboarding_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/domain/providers/auth_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_crop_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_livestock_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_pasture_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_provider.dart';
import 'package:v3_climatica_app/domain/providers/country_provider.dart';
import 'package:v3_climatica_app/domain/providers/crop_provider.dart';
import 'package:v3_climatica_app/domain/providers/livestock_provider.dart';
import 'package:v3_climatica_app/domain/providers/onboarding_provider.dart';
import 'package:v3_climatica_app/domain/providers/pasture_provider.dart';
import 'package:v3_climatica_app/domain/providers/sync_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_type_provider.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_screen_provider.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_provider.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen_provider.dart';
import 'package:v3_climatica_app/presentation/onboarding/onboarding_screen_provider.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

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

  // ==============================
  // DIO CLIENT CONFIGURATION
  // ==============================
  final dioClient = DioClient(authPrefs, baseUrl);
  locator.registerLazySingleton<Dio>(() => dioClient.dio);

  locator.registerLazySingleton<NotificationService>(() => NotificationService());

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

  // ******************************************************************
  // *************************** SERVICE ******************************
  // ******************************************************************

  locator.registerLazySingleton(() => CountryService(dio: locator()));
  locator.registerLazySingleton(() => AuthService(dio: locator()));
  locator.registerLazySingleton(
    () => OnboardingService(dio: locator(), authPreferences: authPrefs),
  );
  locator.registerLazySingleton(() => UserTypeService(dio: locator()));
  locator.registerLazySingleton(() => UserService(dio: locator()));
  locator.registerLazySingleton(() => CropService(dio: locator()));
  locator.registerLazySingleton(() => LivestockService(dio: locator()));
  locator.registerLazySingleton(() => PastureService(dio: locator()));
  locator.registerLazySingleton(() => UserCropService(dio: locator()));
  locator.registerLazySingleton(() => UserLivestockService(dio: locator()));
  locator.registerLazySingleton(() => UserPastureService(dio: locator()));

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
  locator.registerLazySingleton(() => UserCropRepository(locator(), locator()));
  locator.registerLazySingleton(
    () => UserLivestockRepository(locator(), locator()),
  );
  locator.registerLazySingleton(
    () => UserPastureRepository(locator(), locator()),
  );

  // ******************************************************************
  // ************************* CONTROLLERS ****************************
  // ******************************************************************
  locator.registerLazySingleton(() => CountryController(api: locator()));
  locator.registerLazySingleton(() => AuthController(api: locator()));
  locator.registerLazySingleton(() => OnboardingController(api: locator()));
  locator.registerLazySingleton(() => UserController(api: locator()));
  locator.registerLazySingleton(() => UserTypeController(api: locator()));
  locator.registerLazySingleton(() => CropController(api: locator()));
  locator.registerLazySingleton(() => LivestockController(api: locator()));
  locator.registerLazySingleton(() => PastureController(api: locator()));
  locator.registerLazySingleton(() => UserCropController(api: locator()));
  locator.registerLazySingleton(() => UserLivestockController(api: locator()));
  locator.registerLazySingleton(() => UserPastureController(api: locator()));

  // ******************************************************************
  // ************************** PROVIDERS *****************************
  // ******************************************************************

  locator.registerSingletonAsync<CountryProvider>(() async {
    final provider = CountryProvider(
      repository: locator(),
      controller: locator(),
    );
    return provider;
  });

  locator.registerSingletonAsync<SyncProvider>(() async {
    final provider = SyncProvider();
    return provider;
  });

  locator.registerLazySingleton<AuthProvider>(
    () => AuthProvider(controller: locator(), userProvider: locator()),
  );

  locator.registerSingletonAsync<CodeVerificationProvider>(() async {
    final provider = CodeVerificationProvider();
    return provider;
  });

  locator.registerLazySingleton<OnboardingProvider>(
    () => OnboardingProvider(repository: locator(), controller: locator()),
  );

  locator.registerSingletonAsync<OnboardingScreenProvider>(() async {
    final provider = OnboardingScreenProvider();
    return provider;
  });

  locator.registerLazySingleton<UserProvider>(
    () => UserProvider(
      controller: locator(),
      repository: locator(),
      userCroprepository: locator(),
      userLivestockRepository: locator(),
      userPastureRepository: locator(),
    ),
  );

  locator.registerLazySingleton<UserTypeProvider>(
    () => UserTypeProvider(
      userTypeRepository: locator(),
      userTypeController: locator(),
    ),
  );

  locator.registerSingletonAsync<ChooseUserTypeScreenProvider>(() async {
    final provider = ChooseUserTypeScreenProvider();
    return provider;
  });

  locator.registerLazySingleton<CropProvider>(
    () => CropProvider(repository: locator(), controller: locator()),
  );

  locator.registerLazySingleton<LivestockProvider>(
    () => LivestockProvider(repository: locator(), controller: locator()),
  );

  locator.registerLazySingleton<PastureProvider>(
    () => PastureProvider(repository: locator(), controller: locator()),
  );

  locator.registerLazySingleton<InterestScreenProvider>(
    () => InterestScreenProvider(),
  );

  locator.registerLazySingleton<UserCropProvider>(
    () => UserCropProvider(repository: locator(), controller: locator()),
  );

  locator.registerLazySingleton<UserLivestockProvider>(
    () => UserLivestockProvider(repository: locator(), controller: locator()),
  );

  locator.registerLazySingleton<UserPastureProvider>(
    () => UserPastureProvider(repository: locator(), controller: locator()),
  );

  // Wait for all async singletons to be ready
  await locator.allReady();
}
