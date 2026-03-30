import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SelectedCropInfoWidget extends StatelessWidget {
  final String cropName;
  final String varietyName;
  final String? technologyLevelName;
  final String? cropIconUrl;
  final bool showTechnologyLevelName;

  const SelectedCropInfoWidget({
    super.key,
    required this.cropName,
    required this.varietyName,
    this.cropIconUrl,
    this.technologyLevelName,
    this.showTechnologyLevelName = false,
  });

  @override
  Widget build(BuildContext context) {
    return FilledCardWidget(
      fillColor: AppColors.cardColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  cropName,
                  style: AppTextStyles.bodyMediumBold(),
                ),
                Text(
                  varietyName,
                  style: AppTextStyles.bodyMedium(),
                ),
                if (showTechnologyLevelName && technologyLevelName != null) ...[
                  Text(
                    technologyLevelName!,
                    style: AppTextStyles.bodyMedium(),
                  ),
                ],
              ],
            ),
          ),
          if (cropIconUrl != null) ...[
            SizedBox(
              width: AppSpacing.xxl,
              height: AppSpacing.xxl,
              child: CachedImageWidget(
                path: cropIconUrl!,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
