import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:v3_climatica_app/data/api/controllers/country_controller.dart';
import 'package:v3_climatica_app/data/api/dio_client.dart';
import 'package:v3_climatica_app/data/api/services/auth_service.dart';
import 'package:v3_climatica_app/data/api/services/country_service.dart';
import 'package:v3_climatica_app/data/db/app_database.dart';
import 'package:v3_climatica_app/data/db/dao/country_dao.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/db/repositories/country_repository.dart';
import 'package:v3_climatica_app/domain/providers/auth_provider.dart';
import 'package:v3_climatica_app/domain/providers/country_provider.dart';
import 'package:v3_climatica_app/domain/providers/sync_provider.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_provider.dart';
import 'package:v3_climatica_app/presentation/code_verification/code_verification_provider.dart';
import 'package:v3_climatica_app/presentation/phone_registration/phone_registration_provider.dart';
import 'package:v3_climatica_app/shared_preferences.dart';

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

  // ******************************************************************
  // ***************************** DAO ********************************
  // ******************************************************************
  locator.registerLazySingleton<CountryDao>(() => database.countryDao);

  // ******************************************************************
  // *************************** SERVICE ******************************
  // ******************************************************************

  locator.registerLazySingleton(() => CountryService(dio: locator()));
  locator.registerLazySingleton(() => AuthService(dio: locator()));

  // ******************************************************************
  // ************************** REPOSITORY ****************************
  // ******************************************************************
  locator.registerLazySingleton(() => CountryRepository(locator()));

  // ******************************************************************
  // ************************* CONTROLLERS ****************************
  // ******************************************************************
  locator.registerLazySingleton(() => CountryController(api: locator()));
  locator.registerLazySingleton(() => AuthController(api: locator()));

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
    () => AuthProvider(controller: locator()),
  );

  locator.registerSingletonAsync<CodeVerificationProvider>(() async {
    final provider = CodeVerificationProvider();
    return provider;
  });

  locator.registerSingletonAsync<ChooseUserTypeProvider>(() async {
    final provider = ChooseUserTypeProvider();
    return provider;
  });


  // Wait for all async singletons to be ready
  await locator.allReady();
}
