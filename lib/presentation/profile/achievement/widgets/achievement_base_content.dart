import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementBaseContent extends StatelessWidget {
  const AchievementBaseContent({
    super.key,
    required this.achievement,
    required this.child,
  });

  final AchievementModel achievement;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (achievement.iconUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.network(
              achievement.iconUrl,
              height: 120,
              width: 120,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.emoji_events_outlined,
                  size: 46,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        if (achievement.firstAchievement)
          Text(
            'Completa tu primer logro',
            style: AppTextStyles.bodySmall(color: AppColors.text),
            textAlign: TextAlign.center,
          ),
        if (achievement.firstAchievement) const SizedBox(height: AppSpacing.xxs),
        Text(
          achievement.name,
          style: AppTextStyles.titleLargeBold(),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          achievement.description,
          style: AppTextStyles.bodyMedium(),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        child,
      ],
    );
  }
}
