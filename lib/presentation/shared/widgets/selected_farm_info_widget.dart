import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SelectedFarmInfoWidget extends StatelessWidget {
  final String farmName;
  final String farmLocation;

  const SelectedFarmInfoWidget({
    super.key,
    required this.farmName,
    required this.farmLocation,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: DefaultTextStyle(
        style: AppTextStyles.bodyMedium(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow(
              label: '${l10n.forecastScreenNameFarm}:',
              value: farmName,
            ),
            const SizedBox(height: AppSpacing.xxs),
            _infoRow(
              label: '${l10n.forecastScreenLocation}:',
              value: farmLocation,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label ', style: AppTextStyles.bodyMediumBold()),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodyMedium(),
          ),
        ),
      ],
    );
  }
}
