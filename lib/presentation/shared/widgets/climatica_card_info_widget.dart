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
            style: AppTextStyles.bodyMediumBold(color: AppColors.orange),
          ),

          if (item.value != null)
            Text(item.value!, style: AppTextStyles.bodyMedium()),

          if (item.iconPath != null)
            SizedBox(
              height: 25,
              width: 25,
              child: SvgPicture.asset(item.iconPath!, fit: BoxFit.contain),
            ),

          if (item.subTitle != null)
            Text(
              item.subTitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(),
            ),
        ],
      ),
    );
  }
}
