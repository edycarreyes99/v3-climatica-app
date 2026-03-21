import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/enum/achievement_type_enum.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_action_type_widget.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_progress_type_widget.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_streak_type_widget.dart';

class AchievementTypeRenderer extends StatelessWidget {
  const AchievementTypeRenderer({super.key, required this.achievement});

  final AchievementModel achievement;

  @override
  Widget build(BuildContext context) {
    final achievementType = AchievementTypeEnum.fromValue(
      achievement.achievementTypeId,
    );

    switch (achievementType) {
      case AchievementTypeEnum.progress:
        return AchievementProgressTypeWidget(achievement: achievement);
      case AchievementTypeEnum.streak:
        return AchievementStreakTypeWidget(achievement: achievement);
      case AchievementTypeEnum.action:
        return AchievementActionTypeWidget(achievement: achievement);
    }
  }
}
