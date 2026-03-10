import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_action_type_widget.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_progress_type_widget.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_streak_type_widget.dart';

class AchievementTypeRenderer extends StatelessWidget {
  const AchievementTypeRenderer({super.key, required this.achievement});

  final AchievementModel achievement;

  @override
  Widget build(BuildContext context) {
    switch (achievement.achievementTypeId) {
      case 1:
        return AchievementProgressTypeWidget(achievement: achievement);
      case 2:
        return AchievementStreakTypeWidget(achievement: achievement);
      case 3:
        return AchievementActionTypeWidget(achievement: achievement);
      default:
        return AchievementProgressTypeWidget(achievement: achievement);
    }
  }
}
