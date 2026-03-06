import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/domain/services/achievement_service.dart';
import 'package:v3_climatica_app/locator.dart';

class AchievementProvider extends ChangeNotifier {
  final authPreferences = locator<AuthPreferences>();
  final achievementService = locator<AchievementService>();

  List<AchievementModel> userAchievements = [];
  List<AchievementModel> achievements = [];
  bool _loading = false;
  bool get isLoading => _loading;

  Future<void> loadAchievement({required int userId}) async {
    _loading = true;
    notifyListeners();

    try {
      userAchievements = await achievementService.loadUserAchievement(userId);
      achievements = await achievementService.loadAchievement();
    } catch (e) {
      _loading = false;
    } finally {
      notifyListeners();
    }
  }

  Future<void> reloadFarms() async {
    final userId = authPreferences.getUserId();
    if (userId == null) return;
    await loadAchievement(userId: userId);
  }

  void reset() {
    userAchievements = [];
    achievements = [];
    _loading = false;
    notifyListeners();
  }
}
