import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class TabGroupButtonWidget<T> extends StatelessWidget {
  final ValueChanged<T>? onSelect;
  final T value;
  final bool? active;
  final String label;
  final Widget? icon;
  final double verticalPadding;
  final double horizontalPadding;

  const TabGroupButtonWidget({
    super.key,
    required this.label,
    this.onSelect,
    required this.value,
    this.active,
    this.icon,
    this.verticalPadding = AppSpacing.buttonGroupVerticalPadding,
    this.horizontalPadding = AppSpacing.buttonGroupHorizontalPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => onSelect?.call(value),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: verticalPadding, horizontal: horizontalPadding),
        decoration: BoxDecoration(
          color: active ?? false
              ? theme.colorScheme.primary.withAlpha(40)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSpacing.buttonGroupBorderRadius),
          border: Border.all(color: theme.primaryColor, width: 1),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              IconTheme(
                data: theme.iconTheme.copyWith(color: theme.primaryColor, size: 20),
                child: icon ?? Icon(Icons.eighteen_mp),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
