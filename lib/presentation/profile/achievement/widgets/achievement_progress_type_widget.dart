import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/domain/models/event_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_base_content.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementProgressTypeWidget extends StatelessWidget {
  const AchievementProgressTypeWidget({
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
        children: events.map((event) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              children: [
                const Icon(
                  Icons.radio_button_unchecked,
                  size: 22,
                  color: AppColors.text,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    event.name,
                    style: AppTextStyles.bodyMediumBold(),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
