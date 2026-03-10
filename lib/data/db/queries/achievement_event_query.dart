import 'package:floor/floor.dart';

@Entity(tableName: 'AchievementEventQuery')
class AchievementEventQuery {

  @primaryKey
  int eventId;
  String name;
  String description;
  int ruleTypeId;
  int? targetCount;

  AchievementEventQuery({
    required this.eventId,
    required this.name,
    required this.description,
    required this.ruleTypeId,
    required this.targetCount,
  });
}
