import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/achievement_model.dart';
import 'package:v3_climatica_app/domain/models/event_model.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_base_content.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AchievementActionTypeWidget extends StatelessWidget {
  const AchievementActionTypeWidget({
    super.key,
    required this.achievement,
    required this.events,
  });

  final AchievementModel achievement;
  final List<EventModel> events;

  @override
  Widget build(BuildContext context) {
    final buttonLabel = events.isNotEmpty ? events.first.name : 'Continuar';

    return AchievementBaseContent(
      achievement: achievement,
      child: SizedBox(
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
            buttonLabel,
            style: AppTextStyles.bodyMedium(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
