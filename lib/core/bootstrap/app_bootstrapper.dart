import 'package:v3_climatica_app/core/providers/user_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';

class AppBootstrapper {
  final UserProvider userProvider;
  final MainProvider mainProvider;

  AppBootstrapper({required this.userProvider, required this.mainProvider});

  Future<void> init() async {
    await userProvider.init();

    final uid = userProvider.userId;
    if (uid != null) {
      await mainProvider.loadInitialData(userId: uid);
    } else {
      mainProvider.reset();
    }
  }

  Future<void> logout() async {
    mainProvider.reset();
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
