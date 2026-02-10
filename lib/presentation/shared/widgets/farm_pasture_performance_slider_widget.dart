import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class FarmPasturePerformanceSliderWidget extends StatefulWidget {
  final double itemSize;
  final int rows;
  final double padding;
  final double spacing;
  final double runSpacing;
  final Function(int)? onTap;

  const FarmPasturePerformanceSliderWidget({
    super.key,
    this.itemSize = AppDimens.iconCircleHeight,
    this.rows = 1,
    this.padding = 16,
    this.spacing = 10,
    this.runSpacing = 14,
    this.onTap,
  });

  @override
  State<FarmPasturePerformanceSliderWidget> createState() => _FarmPasturePerformanceSliderWidgetState();
}

class _FarmPasturePerformanceSliderWidgetState extends State<FarmPasturePerformanceSliderWidget> {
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
        final farmPasturePerformances = mainProvider.farmPasturePerformances;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.startScreenPasturePerformanceSliderLabel,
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
                  children: List.generate(farmPasturePerformances.length, (index) {
                    final pasture = farmPasturePerformances[index];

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
                              ? () => widget.onTap!(pasture.pastureId)
                              : null,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: pasture.thumbnail.isEmpty
                                    ? Container(color: AppColors.cardColor)
                                    : CachedImageWidget(path: pasture.thumbnail, fit: BoxFit.cover),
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
                                      pasture.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodyMediumBold(color: Colors.white),
                                    ),
                                    Text(
                                      '${pasture.minYield.toStringAsFixed(0)}-${pasture.maxYield.toStringAsFixed(0)} ${l10n.libraryPasturePerformanceMeasurementUnitLabel}',
                                      style: AppTextStyles.bodyMedium(color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: IconButton(
                                  onPressed: widget.onTap != null
                                      ? () => widget.onTap!(pasture.pastureId)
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
}
