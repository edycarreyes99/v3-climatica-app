import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_flow_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class AchievementModalContainer extends StatelessWidget {
  const AchievementModalContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 310,
        constraints: const BoxConstraints(
          maxWidth: 310,
          maxHeight: 540,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primary,
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: const AchievementFlowScreen(),
      ),
    );
  }
}
