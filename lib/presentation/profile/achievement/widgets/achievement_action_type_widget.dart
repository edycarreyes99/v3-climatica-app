import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_flow_provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_base_content.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementActionTypeWidget extends StatelessWidget {
  const AchievementActionTypeWidget({super.key, required this.achievement});

  final AchievementModel achievement;

  @override
  Widget build(BuildContext context) {
    return Consumer<AchievementFlowProvider>(
      builder: (context, provider, child) {
        final hasAnyCompleted = provider.events.any(
          (event) => provider.isEventCompleted(event),
        );
        final event = provider.events.first;
        
        return AchievementBaseContent(
          achievement: achievement,
          child: Column(
            children: [
              if (hasAnyCompleted)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    'Evento completado',
                    style: AppTextStyles.bodySmall(color: AppColors.primary),
                  ),
                ),
              Text(event.description, style: AppTextStyles.bodyMedium()),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(
                    'Continuar',
                    style: AppTextStyles.bodyMedium(color: Colors.white),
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
