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


    final bgColor = AppColors.cardColor;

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
              ),
            ),

          if (item.iconPath != null)
            SizedBox(
              height: 40,
              width: 40,
              child: SvgPicture.asset(
                item.iconPath!,
                fit: BoxFit.contain,
              ),
            ),

          if (item.subTitle != null)
            Text(
              item.subTitle!,
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
        ],
      ),
    );
  }
}
