import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/domain/enum/achievement_source_enum.dart';
import 'package:v3_climatica_app/domain/enum/event_enum.dart';
import 'package:v3_climatica_app/domain/helpers/register_event_helper.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_event_provider.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_base_content.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementActionTypeWidget extends StatelessWidget {
  const AchievementActionTypeWidget({
    super.key,
    required this.achievement,
    required this.source,
  });

  final AchievementModel achievement;
  final AchievementSourceEnum source;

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

        final rawEvent = provider.events.first;
        final eventEnum = EventEnum.fromValue(rawEvent.eventId);
        final buttonText = RegisterEventHelper.actionText(context, eventEnum);

        final showButton = buttonText != null && buttonText.isNotEmpty;

        return AchievementBaseContent(
          achievement: achievement,
          child: Column(
            children: [
              Text(
                rawEvent.description,
                style: AppTextStyles.bodyMedium(),
              ),
              if (showButton) ...[
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      RegisterEventHelper.execute(
                        context: context,
                        event: eventEnum,
                        source: source,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      buttonText,
                      style: AppTextStyles.bodyMedium(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
