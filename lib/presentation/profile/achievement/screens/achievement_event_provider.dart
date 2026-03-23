import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/domain/models/achievement_event_model.dart';
import 'package:v3_climatica_app/domain/models/user_achievement_event_model.dart';
import 'package:v3_climatica_app/domain/services/achievement_service.dart';
import 'package:v3_climatica_app/domain/services/event_service.dart';
import 'package:v3_climatica_app/domain/services/user_achievement_event_service.dart';
import 'package:v3_climatica_app/locator.dart';

class AchievementEventProvider extends ChangeNotifier {
  AchievementEventProvider({required this.achievementId});

  final int achievementId;

  AchievementModel? _achievement;
  List<AchievementEventModel> _events = [];
  List<UserAchievementEventModel> _userAchievementEvents = [];
  bool _isLoading = false;

  AchievementModel? get achievement => _achievement;
  List<AchievementEventModel> get events => _events;
  List<UserAchievementEventModel> get userAchievementEvents =>
      _userAchievementEvents;
  bool get isLoading => _isLoading;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    final achievementService = locator<AchievementService>();
    final eventService = locator<EventService>();
    final userAchievementEventService = locator<UserAchievementEventService>();

    _achievement = await achievementService.loadAchievementById(achievementId);
    _events = await eventService.loadEventByAchievementId(achievementId);
    _userAchievementEvents = await userAchievementEventService
        .loadUserAchievementEvent(achievementId);

    _isLoading = false;
    notifyListeners();
  }

  UserAchievementEventModel? getUserEventByEventId(int eventId) {
    try {
      return _userAchievementEvents.firstWhere(
        (item) => item.eventId == eventId,
      );
    } catch (_) {
      return null;
    }
  }

  int getEventQuantity(int eventId) {
    final userEvent = getUserEventByEventId(eventId);
    return userEvent?.quantity ?? 0;
  }

  int getClampedEventQuantity(AchievementEventModel event) {
    final quantity = getEventQuantity(event.eventId);

    if (event.targetCount <= 0) {
      return quantity;
    }

    if (quantity > event.targetCount) {
      return event.targetCount;
    }

    return quantity;
  }

  bool isSingleEvent(AchievementEventModel event) {
    return event.targetCount == 1;
  }

  bool isRepeatableEvent(AchievementEventModel event) {
    return !isSingleEvent(event);
  }

  bool isEventCompleted(AchievementEventModel event) {
    final userEvent = getUserEventByEventId(event.eventId);

    if (userEvent == null) return false;

    if (isSingleEvent(event)) {
      return userEvent.status;
    }

    return userEvent.status || userEvent.quantity >= event.targetCount;
  }

  double getEventProgressValue(AchievementEventModel event) {
    if (isSingleEvent(event)) {
      return isEventCompleted(event) ? 1 : 0;
    }

    if (event.targetCount <= 0) {
      return 0;
    }

    final clampedQuantity = getClampedEventQuantity(event);
    return clampedQuantity / event.targetCount;
  }

  String getEventProgressLabel(AchievementEventModel event) {
    if (isSingleEvent(event)) {
      return '';
    }

    final current = getClampedEventQuantity(event);
    return '$current/${event.targetCount}';
  }
}
