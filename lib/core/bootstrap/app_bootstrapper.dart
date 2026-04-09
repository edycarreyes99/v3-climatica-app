import 'package:v3_climatica_app/core/enums/app_service_key_enum.dart';
import 'package:v3_climatica_app/core/providers/achievement_provider.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/core/providers/location_provider.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';

class AppBootstrapper {
  final UserProvider userProvider;
  final MainProvider mainProvider;
  final FarmProvider farmProvider;
  final LocationProvider locationProvider;
  final FavoriteProvider favoriteProvider;
  final AchievementProvider achievementProvider;

  AppBootstrapper({
    required this.userProvider,
    required this.mainProvider,
    required this.farmProvider,
    required this.locationProvider,
    required this.favoriteProvider,
    required this.achievementProvider,
  });

  Future<void> init() async {
    await userProvider.init();

    final uid = userProvider.userId;
    if (uid != null) {
      await Future.wait([
        mainProvider.loadInitialData(userId: uid),
        farmProvider.loadFarms(userId: uid),
        locationProvider.loadLocations(userId: uid),
        achievementProvider.loadAchievement(userId: uid),
        favoriteProvider.loadAllFavorites(),
      ]);

      if (mainProvider.hasService(AppServiceKey.forecast)) {
        await farmProvider.loadWeatherForFarms();
      }
    } else {
      mainProvider.reset();
      farmProvider.reset();
      locationProvider.reset();
      favoriteProvider.clear();
    }
  }

  Future<void> logout() async {
    mainProvider.reset();
    farmProvider.reset();
    locationProvider.reset();
    favoriteProvider.clear();
    userProvider.clear();
  }

  Future<void> refreshMainData() async {
    final uid = userProvider.userId;
    if (uid == null) {
      mainProvider.reset();
      farmProvider.reset();
      return;
    }

    await Future.wait([
      mainProvider.loadInitialData(userId: uid),
      farmProvider.loadFarms(userId: uid),
      locationProvider.loadLocations(userId: uid),
      achievementProvider.loadAchievement(userId: uid),
    ]);

    if (mainProvider.hasService(AppServiceKey.forecast)) {
      await farmProvider.loadWeatherForFarms();
    }
  }

  Future<void> refreshAchievement() async {

    final uid = userProvider.userId;
    if (uid == null) {
      return;
    }

    await Future.wait([achievementProvider.loadAchievement(userId: uid)]);
  }
}
