class AchievementEventModel {
  final int eventId;
  final String name;
  final String description;
  final int ruleTypeId;
  final int targetCount;

  AchievementEventModel({
    required this.eventId,
    required this.name, 
    required this.description, 
    required this.ruleTypeId, 
    required this.targetCount
  });

}
