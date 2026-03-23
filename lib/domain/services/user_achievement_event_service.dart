import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/user_achievement_event_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_achievement_event_model.dart';

class UserAchievementEventService extends ChangeNotifier {
  final UserAchievementEventRepository userAchievementEventRepository;
  final AuthPreferences authPreferences;

  UserAchievementEventService({
    required this.userAchievementEventRepository,
    required this.authPreferences,
  });

  Future<List<UserAchievementEventModel>> loadUserAchievementEvent(
    int achievementId,
  ) async {
    final userId = authPreferences.getUserId();
    if (userId == null) return [];

    final userAchievementEvent = await userAchievementEventRepository
        .loadUserAchievementEvent(userId, achievementId);

    return userAchievementEvent
        .map(
          (e) => UserAchievementEventModel(
            eventId: e.eventId,
            quantity: e.quantity,
            status: e.status,
          ),
        )
        .toList();
  }
}
