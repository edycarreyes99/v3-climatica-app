import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/domain/models/event_model.dart';
import 'package:v3_climatica_app/domain/services/achievement_service.dart';
import 'package:v3_climatica_app/domain/services/event_service.dart';
import 'package:v3_climatica_app/locator.dart';

class AchievementFlowProvider extends ChangeNotifier {
  AchievementFlowProvider({
    required this.achievementId,
  });

  final int achievementId;

  AchievementModel? _achievement;
  List<EventModel> _events = [];
  bool _isLoading = false;

  AchievementModel? get achievement => _achievement;
  List<EventModel> get events => _events;
  bool get isLoading => _isLoading;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    final achievementService = locator<AchievementService>();
    final eventService = locator<EventService>();

    _achievement = await achievementService.loadAchievementById(achievementId);
    _events = await eventService.loadEventByAchievementId(achievementId);

    _isLoading = false;
    notifyListeners();
  }
}
