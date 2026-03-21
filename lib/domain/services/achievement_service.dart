import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/achievement_controller.dart';
import 'package:v3_climatica_app/data/db/repositories/achievement_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/event_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/enum/event_enum.dart';
import 'package:v3_climatica_app/domain/helpers/register_event_helper.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/domain/models/register_event_model.dart';

class AchievementService extends ChangeNotifier {
  final AchievementRepository achievementRepository;
  final AchievementController achievementController;
  final AuthPreferences authPreferences;
  final EventRepository eventRepository;

  AchievementService({
    required this.achievementRepository,
    required this.achievementController,
    required this.authPreferences,
    required this.eventRepository,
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
            imagenUrl: e.imagenUrl,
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
            imagenUrl: e.imagenUrl,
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
      imagenUrl: achievementEntities.imagenUrl,
      iconUrl: achievementEntities.iconUrl,
      firstAchievement: achievementEntities.firstAchievement,
      achievementTypeId: achievementEntities.achievementTypeId,
    );
  }

  Future<bool> registerEvent(EventEnum event) async {
    try {
      int? userId = authPreferences.getUserId();
      if (userId == null) return false;
      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await achievementController.registerEvent(
          event.value,
        );
        if (!remoteSaveResponse.success) return false;
        if (remoteSaveResponse.data == null) return false;
        if (remoteSaveResponse.errorCode != null) return false;

        RegisterEventResult eventResult = RegisterEventHelper.mapToEntities(
          remoteSaveResponse.data,
          userId,
        );

        await eventRepository.registerEvent(
          eventResult.userAchievementEvents,
          eventResult.userAchievements,
        );

        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}
