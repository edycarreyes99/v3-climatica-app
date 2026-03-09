import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/domain/models/event_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_base_content.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementStreakTypeWidget extends StatelessWidget {
  const AchievementStreakTypeWidget({
    super.key,
    required this.achievement,
    required this.events,
  });

  final AchievementModel achievement;
  final List<EventModel> events;

  @override
  Widget build(BuildContext context) {
    return AchievementBaseContent(
      achievement: achievement,
      child: Column(
        children: [
          Text(
            '0/7',
            style: AppTextStyles.bodyMediumBold(),
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              value: 0,
              minHeight: 14,
              backgroundColor: AppColors.lightGray,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
