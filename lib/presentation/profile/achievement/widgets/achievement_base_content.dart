import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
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
    
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        if (achievement.imagenUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            child: CachedImageWidget(
              path: achievement.imagenUrl,
              height: 120,
              width: 120,
              fit: BoxFit.contain,
              svgScale: 1,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        if (achievement.firstAchievement)
          Text(
            l10n.completeFirstAchievement,
            style: AppTextStyles.bodySmall(color: AppColors.text),
            textAlign: TextAlign.center,
          ),
        if (achievement.firstAchievement)
          const SizedBox(height: AppSpacing.xxs),
        Text(
          achievement.name,
          style: AppTextStyles.titleLargeBold(),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        child,
      ],
    );
  }
}
