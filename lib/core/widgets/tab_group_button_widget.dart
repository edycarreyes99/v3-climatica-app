import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class TabGroupButtonWidget<T> extends StatelessWidget {
  final ValueChanged<T>? onSelect;
  final T value;
  final bool? active;
  final String label;
  final Widget? icon;
  final double verticalPadding;
  final double horizontalPadding;
  final bool allowEllipsis;

  const TabGroupButtonWidget({
    super.key,
    required this.label,
    this.onSelect,
    required this.value,
    this.active,
    this.icon,
    this.verticalPadding = AppSpacing.buttonGroupVerticalPadding,
    this.horizontalPadding = AppSpacing.buttonGroupHorizontalPadding,
    this.allowEllipsis = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isActive = active ?? false;

    final radius = BorderRadius.circular(AppSpacing.buttonGroupBorderRadius);

    return GestureDetector(
      onTap: () => onSelect?.call(value),
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: verticalPadding,
            horizontal: horizontalPadding,
          ),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : theme.colorScheme.surface,
            borderRadius: radius,
            border: Border.all(color: theme.primaryColor, width: 1),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                IconTheme(
                  data: theme.iconTheme.copyWith(
                    color: isActive ? Colors.white : theme.primaryColor,
                    size: 20,
                  ),
                  child: icon!,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: AppTextStyles.bodyMedium(
                      color: isActive ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
