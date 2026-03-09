import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/achievement_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';

class AchievementService extends ChangeNotifier {
  final AchievementRepository achievementRepository;
  final AuthPreferences authPreferences;

  AchievementService({
    required this.achievementRepository,
    required this.authPreferences,
  });

  Future<List<AchievementModel>> loadUserAchievement(int userId) async {
    final achievementEntities = await achievementRepository
        .getUserAchievementByUserId(userId);

    return achievementEntities
        .map(
          (e) => AchievementModel(
            achievementId: e.achievementId,
            name: e.name,
            description: e.description,
            iconUrl: e.iconUrl,
            firstAchievement: e.firstAchievement,
            achievementTypeId: e.achievementTypeId,
          ),
        )
        .toList();
  }

  Future<List<AchievementModel>> loadAchievement() async {
    final achievementEntities = await achievementRepository.getAll();

    return achievementEntities
        .map(
          (e) => AchievementModel(
            achievementId: e.achievementId,
            name: e.name,
            description: e.description,
            iconUrl: e.iconUrl,
            firstAchievement: e.firstAchievement,
            achievementTypeId: e.achievementTypeId,
          ),
        )
        .toList();
  }

  Future<AchievementModel> loadAchievementById(int id) async {
    final achievementEntities = await achievementRepository.getById(id);

    return AchievementModel(
      achievementId: achievementEntities!.achievementId,
      name: achievementEntities.name,
      description: achievementEntities.description,
      iconUrl: achievementEntities.iconUrl,
      firstAchievement: achievementEntities.firstAchievement,
      achievementTypeId: achievementEntities.achievementTypeId,
    );
  }

  
  
}
