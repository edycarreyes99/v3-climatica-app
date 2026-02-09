import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';

class AppBootstrapper {
  final UserProvider userProvider;
  final MainProvider mainProvider;
  final FavoriteProvider favoriteProvider;

  AppBootstrapper({
    required this.userProvider,
    required this.mainProvider,
    required this.favoriteProvider,
  });

  Future<void> init() async {
    await userProvider.init();

    final uid = userProvider.userId;
    if (uid != null) {
      await mainProvider.loadInitialData(userId: uid);
      await favoriteProvider.loadAllFavorites();
    } else {
      mainProvider.reset();
    }
  }

  Future<void> logout() async {
    mainProvider.reset();
    favoriteProvider.clear();
    userProvider.clear();
  }

  Future<void> refreshMainData() async {
    final uid = userProvider.userId;
    if (uid == null) {
      mainProvider.reset();
      return;
    }
    await mainProvider.loadInitialData(userId: uid);
  }
}
