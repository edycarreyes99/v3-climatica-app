import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/domain/models/event_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_progress_type_widget.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_streak_type_widget.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_action_type_widget.dart';

class AchievementTypeRenderer extends StatelessWidget {
  const AchievementTypeRenderer({
    super.key,
    required this.achievement,
    required this.events,
  });

  final AchievementModel achievement;
  final List<EventModel> events;

  @override
  Widget build(BuildContext context) {
    switch (achievement.achievementTypeId) {
      case 1:
        return AchievementProgressTypeWidget(
          achievement: achievement,
          events: events,
        );
      case 2:
        return AchievementStreakTypeWidget(
          achievement: achievement,
          events: events,
        );
      case 3:
        return AchievementActionTypeWidget(
          achievement: achievement,
          events: events,
        );
      default:
        return AchievementProgressTypeWidget(
          achievement: achievement,
          events: events,
        );
    }
  }
}
