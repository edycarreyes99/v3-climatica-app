import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_flow_provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_type_renderer.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementFlowScreen extends StatelessWidget {
  const AchievementFlowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AchievementFlowProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final achievement = provider.achievement;
        if (achievement == null) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(30),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close,
                      size: 18,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Expanded(
                child: AchievementTypeRenderer(
                  achievement: achievement,
                  events: provider.events,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Text(
                  'Cerrar',
                  style: AppTextStyles.bodySmall(
                    color: AppColors.orange,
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
