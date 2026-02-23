import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class TabGroupButtonWidget<T> extends StatelessWidget {
  final ValueChanged<T>? onSelect;
  final T value;
  final bool? active;
  final String label;
  final dynamic icon;
  final double? iconSize;

  final double verticalPadding;
  final double horizontalPadding;

  const TabGroupButtonWidget({
    super.key,
    required this.label,
    this.onSelect,
    required this.value,
    this.active,
    this.icon,
    this.iconSize = 25,
    this.verticalPadding = AppSpacing.buttonGroupVerticalPadding,
    this.horizontalPadding = AppSpacing.buttonGroupHorizontalPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isActive = active ?? false;

    final radius = BorderRadius.circular(AppSpacing.buttonGroupBorderRadius);
    final iconColor = isActive ? Colors.white : AppColors.primary;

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
            border: Border.all(color: AppColors.primary, width: 1),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                if (icon is String)
                  SvgPicture.asset(
                    icon,
                    width: iconSize,
                    height: iconSize,
                    colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                  )
                else if (icon is Widget)
                  IconTheme(
                    data: IconThemeData(
                      color: iconColor,
                      size: iconSize,
                    ),
                    child: icon,
                  ),
                const SizedBox(width: AppSpacing.xxs),
              ],
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium(
                  color: isActive ? Colors.white : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
