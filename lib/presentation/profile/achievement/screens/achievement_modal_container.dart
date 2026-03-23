import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/enum/achievement_source_enum.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_event_screen.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class AchievementModalContainer extends StatelessWidget {
  const AchievementModalContainer({super.key, required this.source});

  final AchievementSourceEnum source;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: AppSpacing.modalWidth,
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.modalMaxWidth,
            maxHeight: AppSpacing.modalMaxHeight,
          ),
          margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.modalHorizontalPadding,
            vertical: AppSpacing.modalVerticalPadding,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
          child: AchievementEventScreen(source: source),
        ),
      ),
    );
  }
}
