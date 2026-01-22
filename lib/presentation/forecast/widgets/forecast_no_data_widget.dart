import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ForecastNoDataWidget extends StatelessWidget {
  final String title;
  final String message;
  final String messageRetry;
  final VoidCallback? onRetry;

  const ForecastNoDataWidget({
    super.key,
    required this.title,
    required this.message,
    required this.messageRetry,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 56, color: AppColors.orange),
            const SizedBox(height: AppSpacing.xs),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              style: theme.textTheme.bodyMedium,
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
