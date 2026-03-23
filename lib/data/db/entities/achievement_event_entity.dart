import 'package:floor/floor.dart';

@Entity(
  tableName: 'AchievementEvent',
  primaryKeys: ['achievementId', 'eventId'],
)
class AchievementEventEntity {
  final int achievementId;
  final int eventId;
  final int ruleTypeId;
  final int? targetCount;

  AchievementEventEntity({
    required this.achievementId,
    required this.eventId,
    required this.ruleTypeId,
    this.targetCount,
  });
}
