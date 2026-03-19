import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/enum/event_enum.dart';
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

  bool _autoModalWasShown = false;

  bool get hasUserAchievements => userAchievements.isNotEmpty;

  AchievementModel? get firstAchievementToShow {
    try {
      return achievements.firstWhere((a) => a.firstAchievement);
    } catch (_) {
      if (achievements.isNotEmpty) {
        return achievements.first;
      }
      return null;
    }
  }

  bool get shouldShowAutomaticFirstAchievementModal {
    if (_autoModalWasShown) return false;
    if (hasUserAchievements) return false;
    if (firstAchievementToShow == null) return false;
    return true;
  }

  int? get automaticFirstAchievementId {
    if (!shouldShowAutomaticFirstAchievementModal) return null;
    return firstAchievementToShow?.achievementId;
  }

  void markAutomaticModalAsShown() {
    _autoModalWasShown = true;
  }

  void resetAutomaticModalFlag() {
    _autoModalWasShown = false;
  }

  Future<void> loadAchievement({required int userId}) async {
    _loading = true;
    notifyListeners();

    try {
      userAchievements = await achievementService.loadUserAchievement(userId);
      achievements = await achievementService.loadAchievement();
    } catch (e) {
      userAchievements = [];
      achievements = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> reloadAchievements() async {
    final userId = authPreferences.getUserId();
    if (userId == null) return;
    await loadAchievement(userId: userId);
  }

  void reset() {
    userAchievements = [];
    achievements = [];
    _loading = false;
    _autoModalWasShown = false;
    notifyListeners();
  }

  Future<bool> registerEvent(EventEnum eventEnum) async {
    try {
      await achievementService.registerEvent(eventEnum);
      await reloadAchievements();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
