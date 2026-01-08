import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ClimateInfoCardWidget extends StatelessWidget {
  final ClimateCardModel item;

  const ClimateInfoCardWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    final hasTitle = item.title.trim().isNotEmpty;

    final bgColor = hasTitle ? colors.surfaceContainerHighest : colors.surface;

    return Container(
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: text.labelMedium?.copyWith(
              color: AppColors.orange,
              fontWeight: FontWeight.w700,
            ),
          ),

          if (item.value != null)
            Text(
              item.value!,
              style: text.bodyMedium?.copyWith(
                color: colors.onSurface,
                height: 1.2,
              ),
            ),

          if (item.iconPath != null)
            SizedBox(
              height: AppSpacing.xl, // ~24
              width: AppSpacing.xl,
              child: SvgPicture.asset(
                item.iconPath!,
                fit: BoxFit.contain,
                // Si quieres que el SVG herede color del tema:
                // colorFilter: ColorFilter.mode(colors.primary, BlendMode.srcIn),
              ),
            ),

          if (item.subTitle != null)
            Text(
              item.subTitle!,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
