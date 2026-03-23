import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_event_provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_base_content.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementStreakTypeWidget extends StatelessWidget {
  const AchievementStreakTypeWidget({super.key, required this.achievement});

  final AchievementModel achievement;

  @override
  Widget build(BuildContext context) {
    return Consumer<AchievementEventProvider>(
      builder: (context, provider, child) {
        if (provider.events.isEmpty) {
          return AchievementBaseContent(
            achievement: achievement,
            child: const SizedBox.shrink(),
          );
        }

        final event = provider.events.first;
        final label = provider.isRepeatableEvent(event)
            ? provider.getEventProgressLabel(event)
            : '';
        final progressValue = provider.getEventProgressValue(event);

        return AchievementBaseContent(
          achievement: achievement,
          child: Column(
            children: [
              Text(event.description, style: AppTextStyles.bodyMedium()),
              const SizedBox(height: AppSpacing.sm),
              if (label.isNotEmpty)
                Text(
                  label,
                  style: AppTextStyles.bodyMedium()
                ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 14,
                  backgroundColor: AppColors.lightGray,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
