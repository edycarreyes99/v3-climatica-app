import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/livestock_gender_enum.dart';
import 'package:v3_climatica_app/core/enums/purpose_enum.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class FarmLivestockProductivitySliderWidget extends StatefulWidget {
  final double itemSize;
  final int rows;
  final double padding;
  final double spacing;
  final double runSpacing;
  final Function(int)? onTap;

  const FarmLivestockProductivitySliderWidget({
    super.key,
    this.itemSize = AppDimens.iconCircleHeight,
    this.rows = 1,
    this.padding = 16,
    this.spacing = 10,
    this.runSpacing = 14,
    this.onTap,
  });

  @override
  State<FarmLivestockProductivitySliderWidget> createState() =>
      _FarmLivestockProductivitySliderWidgetState();
}

class _FarmLivestockProductivitySliderWidgetState extends State<FarmLivestockProductivitySliderWidget> {
  late final MainProvider mainProvider;

  @override
  void initState() {
    mainProvider = locator<MainProvider>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: mainProvider,
      builder: (_, _) {
        final farmLivestockProductivity = mainProvider.farmLivestockProductivity;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.startScreenLivestockProductivitySliderLabel,
              style: AppTextStyles.bodyMedium(),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 180,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Wrap(
                  direction: Axis.vertical,
                  spacing: widget.spacing,
                  runSpacing: widget.runSpacing,
                  children: List.generate(farmLivestockProductivity.length, (index) {
                    final livestock = farmLivestockProductivity[index];

                    final female = livestock.productivity.firstWhereOrNull(
                      (e) =>
                          e.genderId == LivestockGenderEnum.female.value &&
                          e.purposeId == PurposeEnum.meat.value,
                    );

                    final male = livestock.productivity.firstWhereOrNull(
                      (e) =>
                          e.genderId == LivestockGenderEnum.male.value &&
                          e.purposeId == PurposeEnum.meat.value,
                    );

                    final milk = livestock.productivity.firstWhereOrNull(
                      (e) =>
                          e.genderId == LivestockGenderEnum.female.value &&
                          e.purposeId == PurposeEnum.milk.value,
                    );

                    return SizedBox(
                      width: 200,
                      height: 180,
                      child: Card(
                        margin: EdgeInsets.zero,
                        elevation: 0,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimens.radius),
                        ),
                        child: InkWell(
                          onTap: widget.onTap != null
                              ? () => widget.onTap!(livestock.livestockId)
                              : null,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: livestock.thumbnail.isEmpty
                                    ? Container(color: AppColors.cardColor)
                                    : CachedImageWidget(
                                        path: livestock.thumbnail,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.9),
                                      ],
                                      stops: const [0.4, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: AppSpacing.xs,
                                left: AppSpacing.xs,
                                right: AppSpacing.xs,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      livestock.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodyMediumBold(color: Colors.white),
                                    ),
                                    if (male != null)
                                      _buildRangeRow(
                                        '${male.genderName}:',
                                        '${male.min.toStringAsFixed(0)}-${male.max.toStringAsFixed(0)} ${male.measurementUnitAbbreviation}',
                                      ),

                                    if (female != null)
                                      _buildRangeRow(
                                        '${female.genderName}:',
                                        '${female.min.toStringAsFixed(0)}-${female.max.toStringAsFixed(0)} ${female.measurementUnitAbbreviation}',
                                      ),

                                    if (milk != null) ...[
                                      if (milk.purposeId == PurposeEnum.milk.value)
                                        _buildRangeRow(
                                          '${milk.purposeName}:',
                                          '${milk.min.toStringAsFixed(0)}-${milk.max.toStringAsFixed(0)} ${milk.measurementUnitAbbreviation}',
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: IconButton(
                                  onPressed: widget.onTap != null
                                      ? () => widget.onTap!(livestock.livestockId)
                                      : null,
                                  icon: const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRangeRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodyMedium(color: Colors.white)),
        const SizedBox(width: AppSpacing.xxs),
        Text(value, style: AppTextStyles.bodyMedium(color: Colors.white)),
      ],
    );
  }
}
