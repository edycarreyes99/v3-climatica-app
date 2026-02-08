import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class NoDataWidget extends StatelessWidget {
  final String title;
  final String message;
  final String messageRetry;
  final VoidCallback? onRetry;
  final bool showIcon;

  const NoDataWidget({
    super.key,
    required this.title,
    required this.message,
    required this.messageRetry,
    this.onRetry,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showIcon) ...[
              Icon(Icons.cloud_off, size: 56, color: AppColors.orange),
              const SizedBox(height: AppSpacing.xs),
            ],

            Text(
              title,
              style: AppTextStyles.bodyLargeBold(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              style: AppTextStyles.bodyMedium(),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              FilledButton(onPressed: onRetry, child: Text(messageRetry)),
            ],
          ],
        ),
      ),
    );
  }
}
