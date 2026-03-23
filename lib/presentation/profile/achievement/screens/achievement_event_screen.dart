import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/domain/enum/achievement_source_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_event_provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_type_renderer.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementEventScreen extends StatelessWidget {
  const AchievementEventScreen({super.key, required this.source});

  final AchievementSourceEnum source;

  @override
  Widget build(BuildContext context) {
    return Consumer<AchievementEventProvider>(
      builder: (context, provider, child) {

        final l10n = AppLocalizations.of(context)!;
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final achievement = provider.achievement;
        if (achievement == null) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                  child: const Padding(
                    padding: AppDimens.paddingPage,
                    child: Icon(Icons.close, size: 18, color: AppColors.text),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              AchievementTypeRenderer(achievement: achievement, source: source),
              const SizedBox(height: AppSpacing.xs),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Text(
                  l10n.close,
                  style: AppTextStyles.bodyMedium(color: AppColors.orange),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
