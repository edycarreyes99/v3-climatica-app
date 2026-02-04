import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class WorkInProgressWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;

  const WorkInProgressWidget({
    super.key,
    this.icon = Icons.construction_rounded,
    required this.title,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.primary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: color),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLargeBold(),
            ),
            if (description != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium()
              ),
            ],
          ],
        ),
      ),
    );
  }
}
