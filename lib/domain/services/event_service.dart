import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/repositories/event_repository.dart';
import 'package:v3_climatica_app/domain/models/event_model.dart';

class EventService extends ChangeNotifier {
  final EventRepository eventRepository;

  EventService({required this.eventRepository});

  Future<List<EventModel>> loadEventByAchievementId(int userId) async {
    final eventEntities = await eventRepository.getAllByAchievementId(userId);

    return eventEntities
        .map((e) => EventModel(eventId: e.eventId, name: e.name))
        .toList();
  }
}
