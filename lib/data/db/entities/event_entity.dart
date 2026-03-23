import 'package:floor/floor.dart';

@Entity(tableName: 'Event')
class EventEntity {
  @primaryKey
  final int eventId;
  final String name;
  final String description;

  EventEntity({
    required this.eventId,
    required this.name,
    required this.description,
  });
}
