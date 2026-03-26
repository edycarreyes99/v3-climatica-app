import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/domain/enum/risk_score_risk_levels_enum.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/utils/date_util.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/data/api/dtos/risk_score/get_risk_score_item_response.dart';
import 'package:v3_climatica_app/domain/enum/risk_socre_co2_classification_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_provider.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_result/risk_score_result_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class RiskScoreResultScreen extends StatefulWidget {
  const RiskScoreResultScreen({super.key});

  @override
  State<RiskScoreResultScreen> createState() => _RiskScoreResultScreenState();
}

class _RiskScoreResultScreenState extends State<RiskScoreResultScreen> {
  late final RiskScoreResultProvider provider;
  late final RiskScoreProvider riskProvider;
  late final FarmProvider farmProvider;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    provider = locator<RiskScoreResultProvider>();
    riskProvider = locator<RiskScoreProvider>();
    farmProvider = locator<FarmProvider>();

    provider.reset();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.calculateRiskScore();
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    if (provider.status == RiskScoreResultStatusEnum.error) {
      locator<NotificationService>().showSystemError(
        AppLocalizations.of(context)!.unexpectedErrorOccurredTryAgainLater,
      );
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedFarm = farmProvider.selectedFarm;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: selectedFarm?.name ?? '',
      padding: EdgeInsets.zero,
      scroll: false,
      child: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          if (provider.status == RiskScoreResultStatusEnum.loading) {
            return _LoadingWidget(
              onCancel: () {
                provider.cancel();
                Navigator.of(context).pop();
              },
            );
          }

          if (provider.status == RiskScoreResultStatusEnum.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.unexpectedErrorOccurredTryAgainLater,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyLarge(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton(
                    onPressed: () {
                      provider.calculateRiskScore();
                    },
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          if (provider.status == RiskScoreResultStatusEnum.idle) {
            return const SizedBox.shrink();
          }

          return SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingBody,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            style: AppTextStyles.bodyMedium(),
                            '${l10n.riskScoreCropLabel}: ${riskProvider.selectedCropModel?.name ?? ''}',
                          ),
                          Text(
                            style: AppTextStyles.bodyMedium(),
                            '${l10n.riskScoreVarietyLabel}: ${riskProvider.selectedCropVarietyModel?.name ?? ''}',
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: AppSpacing.xxl,
                      height: AppSpacing.xxl,
                      child: CachedImageWidget(
                        path: riskProvider.selectedCropModel?.iconUrl ?? '',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.sm),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        style: AppTextStyles.bodyMedium(),
                        textAlign: TextAlign.start,
                        '${l10n.riskScoreResultBaseDateLabel}:\n${DateUtil.formatDate(DateTime.now())}',
                      ),
                    ),
                    Expanded(
                      child: Text(
                        style: AppTextStyles.bodyMedium(),
                        textAlign: TextAlign.start,
                        '${l10n.riskScoreResultCycleEndDateLabel}:\n${DateUtil.formatDate(DateTime.now().add(Duration(days: 365)))}',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.sm),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        style: AppTextStyles.bodyMedium(),
                        textAlign: TextAlign.start,
                        '${l10n.riskScoreResultManagementLabel}: ${riskProvider.selectedTechnologyLevel?.name ?? ''}',
                      ),
                    ),
                    Expanded(
                      child: Text(
                        style: AppTextStyles.bodyMedium(),
                        textAlign: TextAlign.start,
                        '${l10n.riskScoreResultIrrigationLabel}: ${riskProvider.selectedIrrigationWaterSource?.name ?? ''}',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.sm),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        style: AppTextStyles.bodyMedium(),
                        textAlign: TextAlign.start,
                        '${l10n.riskScoreResultSeedLabel}:\n${riskProvider.selectedSeedCategory?.name ?? ''}',
                      ),
                    ),
                    Expanded(
                      child: Text(
                        style: AppTextStyles.bodyMedium(),
                        textAlign: TextAlign.start,
                        '${l10n.riskScoreResultControlMeasuresLabel}: ${riskProvider.hasPestControlManagementPlan == true ? l10n.riskScoreYes : l10n.riskScoreNo}',
                      ),
                    ),
                  ],
                ),

                TabGroupWidget(
                  labelSpacing: 0,
                  onSelectionChange: (value) {},
                  children: [
                    TabGroupButtonWidget(
                      label: l10n.riskScoreResultAgroclimaticRiskTitle,
                      value: 'value1',
                    ),
                    TabGroupButtonWidget(
                      label: l10n.riskScoreResultHarvestProjectionTitle,
                      value: 'value2',
                    ),
                    TabGroupButtonWidget(
                      label: l10n.riskScoreResultCarbonFootprintTitle,
                      value: 'valu3',
                    ),
                    TabGroupButtonWidget(
                      label: l10n.riskScoreResultResilientCropTitle,
                      value: 'value4',
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.sm),

                Text(
                  textAlign: TextAlign.center,
                  _getAgroclimaticRiskInfoMessage(provider.riskLevel, l10n),
                  style: AppTextStyles.bodyMedium(),
                ),

                SizedBox(height: AppSpacing.sm),

                FilledCardWidget(
                  child: Column(
                    children: [
                      Text(
                        textAlign: TextAlign.center,
                        _getAgroclimaticRiskTitle(provider.riskLevel, l10n),
                        style: AppTextStyles.bodyMediumBold(),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        textAlign: TextAlign.center,
                        _getAgroclimaticRiskMessage(provider.riskLevel, l10n),
                        style: AppTextStyles.bodyMedium(),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: AppSpacing.sm),

                if (_getHasHarvestProjection(
                  provider.riskScoreResult?.data,
                )) ...[
                  Text(
                    l10n.riskScoreHarvestMessage(
                      riskProvider.selectedCropModel?.name ?? '',
                      riskProvider.selectedCropVarietyModel?.name ?? '',
                    ),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium(),
                  ),

                  SizedBox(height: AppSpacing.sm),

                  FilledCardWidget(
                    child: Text(
                      textAlign: TextAlign.center,
                      _getHarvestProjectionValue(
                        provider.riskScoreResult?.data,
                      ),
                      style: AppTextStyles.bodyMediumBold(),
                    ),
                  ),
                ] else ...[
                  Text(
                    l10n.riskScoreNoHarvestMessage,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium(),
                  ),
                ],

                SizedBox(height: AppSpacing.sm),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    SvgPicture.asset(
                      _getCo2ClassificationImage(
                        provider.riskScoreResult?.data,
                      ),
                      width: AppSpacing.xxl,
                    ),
                    Text(
                      textAlign: TextAlign.center,
                      _getCo2ClassificationTitle(
                        provider.riskScoreResult?.data,
                        l10n,
                      ),
                      style: AppTextStyles.bodyMediumBold(),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.sm),

                FilledCardWidget(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.xxs,
                          children: [
                            Text(l10n.riskScoreCO2OrganicEmissionLabel),
                            Text(
                              '${provider.riskScoreResult?.data?.dataCO2.cosRangeValueText ?? ''}\n(Ton/ha)',
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: SvgPicture.asset(
                          AppSvg.co2Plant,
                          width: AppSpacing.xxl + AppSpacing.md,
                        ),
                      ),

                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.xxs,
                          children: [
                            Text(
                              textAlign: TextAlign.start,
                              l10n.riskScoreEmissionRate,
                            ),
                            Text(
                              textAlign: TextAlign.start,
                              '${provider.riskScoreResult?.data?.dataCO2.cO2RangeValueText ?? ''}\n(Ton/ha)',
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: SvgPicture.asset(
                          AppSvg.co2Crawler,
                          width: AppSpacing.xxl + AppSpacing.md,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: AppSpacing.sm),

                if (_getHasAlternativeCrops(
                  provider.riskScoreResult?.data,
                )) ...[
                  Text(
                    l10n.riskScoreHarvestAlternativeMessage(
                      provider
                              .riskScoreResult
                              ?.data
                              ?.riskAnalysisSmartCropAlternatives
                              .first
                              .cropName ??
                          '',
                      provider
                              .riskScoreResult
                              ?.data
                              ?.riskAnalysisSmartCropAlternatives
                              .first
                              .cropVarietyName ??
                          '',
                    ),
                  ),

                  SizedBox(height: AppSpacing.sm),

                  FilledCardWidget(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          l10n.riskScoreHarvestAlternativeCardTitle,
                          style: AppTextStyles.bodyMediumBold(),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CachedImageWidget(
                              path:
                                  riskProvider.selectedCropModel?.iconUrl ?? '',
                              width: AppSpacing.xxl,
                              height: AppSpacing.xxl,
                            ),
                            Column(
                              children: [
                              Text(
                                style: AppTextStyles.bodyMedium(),
                              '${provider.riskScoreResult?.data?.riskAnalysisSmartCropAlternatives.first.cropName ?? ''}, ${provider.riskScoreResult?.data?.riskAnalysisSmartCropAlternatives.first.cropVarietyName ?? ''}',
                            ),
                            Text(l10n.riskScoreMediumRiskLabel, style: AppTextStyles.bodyMedium(),),
                            ],)
                          ],
                        ),
                      ],
                    ),
                  ),
                ]else ...[
                  Text(l10n.riskScoreNoAlternativeCropsMessage),
                ],

                SizedBox(height: AppSpacing.xxl),
              ],
            ),
          );
        },
      ),
    );
  }
}

bool _getHasAlternativeCrops(RiskScoreData? riskScoreData) {
  return riskScoreData?.riskAnalysisSmartCropAlternatives != null &&
      riskScoreData!.riskAnalysisSmartCropAlternatives.isNotEmpty;
}

String _getAgroclimaticRiskInfoMessage(
  RiskScoreRiskLevelsEnum riskLevel,
  AppLocalizations l10n,
) {
  switch (riskLevel) {
    case RiskScoreRiskLevelsEnum.low:
      return l10n.riskScoreLowRisk;
    case RiskScoreRiskLevelsEnum.medium:
      return l10n.riskScoreMiddleRisk;
    case RiskScoreRiskLevelsEnum.high:
      return l10n.riskScoreHighRisk;
  }
}

String _getAgroclimaticRiskTitle(
  RiskScoreRiskLevelsEnum riskLevel,
  AppLocalizations l10n,
) {
  switch (riskLevel) {
    case RiskScoreRiskLevelsEnum.low:
      return l10n.riskScoreResultLowRiskTitle;
    case RiskScoreRiskLevelsEnum.medium:
      return l10n.riskScoreResultMiddleRiskTitle;
    case RiskScoreRiskLevelsEnum.high:
      return l10n.riskScoreResultHighRiskTitle;
  }
}

bool _getHasHarvestProjection(RiskScoreData? riskScoreData) {
  return riskScoreData?.riskAnalysisHarvestProjectionMessages != null &&
      riskScoreData!.riskAnalysisHarvestProjectionMessages.isNotEmpty;
}

String _getAgroclimaticRiskMessage(
  RiskScoreRiskLevelsEnum riskLevel,
  AppLocalizations l10n,
) {
  switch (riskLevel) {
    case RiskScoreRiskLevelsEnum.low:
      return l10n.riskScoreResultLowRiskMessage;
    case RiskScoreRiskLevelsEnum.medium:
      return l10n.riskScoreResultMiddleRiskMessage;
    case RiskScoreRiskLevelsEnum.high:
      return l10n.riskScoreResultHighRiskMessage;
  }
}

String _getHarvestProjectionValue(RiskScoreData? riskScoreData) {
  final message =
      riskScoreData?.riskAnalysisHarvestProjectionMessages.first.message;
  if (message == null) return '';
  final parts = message.split(':');
  if (parts.length < 2) return '';
  return parts[1].trim().replaceAll('.', '');
}

String _getCo2ClassificationImage(RiskScoreData? riskScoreData) {
  if (riskScoreData == null) return AppSvg.co2Neutral;
  RiskScoreCo2ClassificationEnum cO2classification =
      RiskScoreCo2ClassificationEnum.fromValue(
        riskScoreData.dataCO2.classificationCO2,
      );

  switch (cO2classification) {
    case RiskScoreCo2ClassificationEnum.error:
      return AppSvg.co2Neutral;
    case RiskScoreCo2ClassificationEnum.neutral:
      return AppSvg.co2Neutral;
    case RiskScoreCo2ClassificationEnum.capture:
      return AppSvg.co2Capture;
    case RiskScoreCo2ClassificationEnum.emission:
      return AppSvg.co2Emission;
  }
}

String _getCo2ClassificationTitle(RiskScoreData? riskScoreData, l10n) {
  if (riskScoreData == null) return '';
  RiskScoreCo2ClassificationEnum cO2classification =
      RiskScoreCo2ClassificationEnum.fromValue(
        riskScoreData.dataCO2.classificationCO2,
      );

  switch (cO2classification) {
    case RiskScoreCo2ClassificationEnum.error:
      return l10n.riskScoreCO2Neutral;
    case RiskScoreCo2ClassificationEnum.neutral:
      return l10n.riskScoreCO2Neutral;
    case RiskScoreCo2ClassificationEnum.capture:
      return l10n.riskScoreCO2Capture;
    case RiskScoreCo2ClassificationEnum.emission:
      return l10n.riskScoreCO2Emission;
  }
}

class _LoadingWidget extends StatefulWidget {
  final VoidCallback onCancel;

  const _LoadingWidget({required this.onCancel});

  @override
  State<_LoadingWidget> createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<_LoadingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FadeTransition(
            opacity: _animation,
            child: Text(
              "Consultando el score de riesgo",
              style: AppTextStyles.bodyLargeBold().copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimens.paddingBody * 2,
            ),
            child: LinearProgressIndicator(
              backgroundColor: AppColors.lightGray,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextButton(
            onPressed: widget.onCancel,
            child: Text(
              l10n.btnCancel,
              style: AppTextStyles.bodyMediumBold(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
