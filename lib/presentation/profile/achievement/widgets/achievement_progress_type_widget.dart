import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_flow_provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_base_content.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementProgressTypeWidget extends StatelessWidget {
  const AchievementProgressTypeWidget({super.key, required this.achievement});

  final AchievementModel achievement;

  @override
  Widget build(BuildContext context) {
    return Consumer<AchievementFlowProvider>(
      builder: (context, provider, child) {
        return AchievementBaseContent(
          achievement: achievement,
          child: Column(
            children: provider.events.map((event) {
              final isCompleted = provider.isEventCompleted(event);
              final isRepeatable = provider.isRepeatableEvent(event);
              final progressLabel = provider.getEventProgressLabel(event);

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      isCompleted
                          ? Icons.check_circle_outline
                          : Icons.radio_button_unchecked,
                      size: 22,
                      color: isCompleted ? AppColors.primary : AppColors.text,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        event.name,
                        style: AppTextStyles.bodyMedium().copyWith(
                          color: isCompleted
                              ? AppColors.lightGray
                              : AppColors.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isRepeatable)
                      Text(
                        progressLabel,
                        style: AppTextStyles.bodySmall(
                          color: isCompleted
                              ? AppColors.lightGray
                              : AppColors.text,
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
