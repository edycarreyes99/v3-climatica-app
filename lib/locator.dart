 
import 'package:get_it/get_it.dart';
import 'package:v3_climatica_app/data/api/controllers/category_controller.dart';
import 'package:v3_climatica_app/data/api/services/category_service.dart';
import 'package:v3_climatica_app/data/db/app_database.dart';
import 'package:v3_climatica_app/data/db/dao/category_dao.dart';
import 'package:v3_climatica_app/data/db/repositories/category_repository.dart';
import 'package:v3_climatica_app/providers/category_provider.dart';
import 'package:v3_climatica_app/shared_preferences.dart'; 

// IMPORTANTE
final GetIt locator = GetIt.instance;
const baseUrl = 'http://10.115.212.191:3000';
const s3Url = 'https://bucket-cempos.s3.us-east-2.amazonaws.com';

Future<void> setupLocator() async {
  // Base de datos Floor (async)
  final database = await $FloorAppDatabase
      .databaseBuilder('app_database.db')
      .build();
 
  locator.registerSingletonAsync<AuthPreferences>(() async {
    return await AuthPreferences.getInstance();
  });

  // Esperar que AuthPreferences esté listo antes de registrar el servicio
  await locator.isReady<AuthPreferences>();

  // ******************************************************************
  // ***************************** DAO ********************************
  // ****************************************************************** 
  locator.registerLazySingleton<CategoryDao>(() => database.categoryDao);
   
  // ******************************************************************
  // *************************** SERVICE ******************************
  // ****************************************************************** 
   
  locator.registerLazySingleton(
     () => CategoryService(dio: locator()),
  ); 

  // ******************************************************************
  // ************************** REPOSITORY ****************************
  // ****************************************************************** 
  locator.registerLazySingleton(() => CategoryRepository(locator())); 

  // ******************************************************************
  // ************************* CONTROLLERS ****************************
  // ****************************************************************** 
  locator.registerLazySingleton(() => CategoryController(api: locator()));

  // ******************************************************************
  // ************************** PROVIDERS *****************************
  // ******************************************************************
 
  locator.registerSingletonAsync<CategoryProvider>(() async {
    final provider = CategoryProvider(repository: locator());
    return provider;
  });
   
  // Esperar a que todos los singletons async estén listos
  await locator.allReady();
}
