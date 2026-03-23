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

class AchievementProgressTypeWidget extends StatelessWidget {
  const AchievementProgressTypeWidget({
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
        return AchievementBaseContent(
          achievement: achievement,
          child: Column(
            children: provider.events.map((event) {
              final isCompleted = provider.isEventCompleted(event);
              final isRepeatable = provider.isRepeatableEvent(event);
              final progressLabel = provider.getEventProgressLabel(event);

              final eventEnum = EventEnum.fromValue(event.eventId);
              final hasAction = eventEnum != null;

              final textColor = isCompleted
                  ? AppColors.lightGray
                  : AppColors.text;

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
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: hasAction
                            ? () {
                                if (!isCompleted) {
                                  RegisterEventHelper.execute(
                                    context: context,
                                    event: eventEnum,
                                    source: source,
                                  );
                                }
                              }
                            : null,
                        child: Text(
                          event.name,
                          style: AppTextStyles.bodyMedium().copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                            decoration: hasAction && !isCompleted
                                ? TextDecoration.underline
                                : TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                    if (isRepeatable)
                      Text(
                        progressLabel,
                        style: AppTextStyles.bodySmall(color: textColor),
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
