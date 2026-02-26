import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ClimateInfoCardWidget extends StatelessWidget {
  final ClimateCardModel item;

  const ClimateInfoCardWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final bgColor = AppColors.cardColor;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.title,
              textAlign: TextAlign.center,
              softWrap: true,
              style: AppTextStyles.bodyMediumBold(color: AppColors.orange),
            ),

            const SizedBox(height: AppSpacing.xs),
            Text(
              item.value!,
              textAlign: TextAlign.center,
              softWrap: true,
              style: AppTextStyles.bodyMedium(),
            ),
            if (item.iconPath != null) ...[
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                height: 25,
                width: 25,
                child: SvgPicture.asset(item.iconPath!, fit: BoxFit.contain),
              ),
            ],

            if (item.subTitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                item.subTitle!,
                textAlign: TextAlign.center,
                softWrap: true,
                style: AppTextStyles.bodyMedium(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
