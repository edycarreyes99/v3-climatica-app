import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/event_repository.dart';
import 'package:v3_climatica_app/domain/models/achievement_event_model.dart';

class EventService extends ChangeNotifier {
  final EventRepository eventRepository;

  EventService({required this.eventRepository});

  Future<List<AchievementEventModel>> loadEventByAchievementId(
    int achievementId,
  ) async {
    final eventEntities = await eventRepository.getAllByAchievementId(
      achievementId,
    );

    return eventEntities
        .map(
          (e) => AchievementEventModel(
            eventId: e.eventId,
            name: e.name,
            description: e.description,
            ruleTypeId: e.ruleTypeId,
            targetCount: e.targetCount ?? 0,
          ),
        )
        .toList();
  }
}
