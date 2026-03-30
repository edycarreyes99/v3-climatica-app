import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/utils/date_util.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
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
  final GlobalKey _agroclimaticKey = GlobalKey();
  final GlobalKey _harvestKey = GlobalKey();
  final GlobalKey _carbonKey = GlobalKey();
  final GlobalKey _resilientKey = GlobalKey();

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
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingBody,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.unexpectedErrorOccurredTryAgainLater,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyLarge(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          provider.calculateRiskScore();
                        },
                        child: Text(l10n.retry),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.status == RiskScoreResultStatusEnum.idle) {
            return const SizedBox.shrink();
          }

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    text: '${l10n.riskScoreCropLabel}: ',
                                    style: AppTextStyles.bodyMediumBold(),
                                    children: [
                                      TextSpan(
                                        text: riskProvider.selectedCropModel?.name ?? '',
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                RichText(
                                  text: TextSpan(
                                    text: '${l10n.riskScoreVarietyLabel}: ',
                                    style: AppTextStyles.bodyMediumBold(),
                                    children: [
                                      TextSpan(
                                        text: riskProvider.selectedCropVarietyModel?.name ?? '',
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: AppSpacing.xxl,
                            height: AppSpacing.xxl,
                            child: CachedImageWidget(
                              path:
                                  riskProvider.selectedCropModel?.iconUrl ?? '',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: '${l10n.riskScoreResultBaseDateLabel}: ',
                                style: AppTextStyles.bodyMediumBold(),
                                children: [
                                  TextSpan(
                                    text: '\n${DateUtil.formatDate(DateTime.now())}',
                                    style: AppTextStyles.bodyMedium(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: '${l10n.riskScoreResultCycleEndDateLabel}:',
                                style: AppTextStyles.bodyMediumBold(),
                                children: [
                                  TextSpan(
                                    text: '\n${DateUtil.formatDate(DateTime.now().add(const Duration(days: 365)))}',
                                    style: AppTextStyles.bodyMedium(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: '${l10n.riskScoreResultManagementLabel}: ',
                                style: AppTextStyles.bodyMediumBold(),
                                children: [
                                  TextSpan(
                                    text: riskProvider.selectedTechnologyLevel?.name ?? '',
                                    style: AppTextStyles.bodyMedium(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: '${l10n.riskScoreResultIrrigationLabel}: ',
                                style: AppTextStyles.bodyMediumBold(),
                                children: [
                                  TextSpan(
                                    text: riskProvider.selectedIrrigationWaterSource?.name ?? '',
                                    style: AppTextStyles.bodyMedium(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: '${l10n.riskScoreResultSeedLabel}: ',
                                style: AppTextStyles.bodyMediumBold(),
                                children: [
                                  TextSpan(
                                    text: '\n${riskProvider.selectedSeedCategory?.name ?? ''}',
                                    style: AppTextStyles.bodyMedium(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: '${l10n.riskScoreResultControlMeasuresLabel}: ',
                                style: AppTextStyles.bodyMediumBold(),
                                children: [
                                  TextSpan(
                                    text: riskProvider.hasPestControlManagementPlan == true ? l10n.riskScoreYes : l10n.riskScoreNo,
                                    style: AppTextStyles.bodyMedium(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverTabGroupDelegate(
                  height: 55,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingBody,
                    ),
                    child: TabGroupWidget<GlobalKey>(
                      showLabel: false,
                      labelSpacing: 0,
                      onSelectionChange: (value) {
                        _scrollToSection(value);
                      },
                      children: [
                        TabGroupButtonWidget<GlobalKey>(
                          label: l10n.riskScoreResultAgroclimaticRiskTitle,
                          value: _agroclimaticKey,
                        ),
                        TabGroupButtonWidget<GlobalKey>(
                          label: l10n.riskScoreResultHarvestProjectionTitle,
                          value: _harvestKey,
                        ),
                        TabGroupButtonWidget<GlobalKey>(
                          label: l10n.riskScoreResultCarbonFootprintTitle,
                          value: _carbonKey,
                        ),
                        TabGroupButtonWidget<GlobalKey>(
                          label: l10n.riskScoreResultResilientCropTitle,
                          value: _resilientKey,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        key: _agroclimaticKey,
                        child: Text(
                          textAlign: TextAlign.center,
                          provider.getAgroclimaticRiskInfoMessage(l10n),
                          style: AppTextStyles.bodyMedium(),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      FilledCardWidget(
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              provider.getAgroclimaticRiskImage(),
                              width: AppSpacing.xxl + AppSpacing.sm,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              textAlign: TextAlign.center,
                              provider.getAgroclimaticRiskLabel(l10n),
                              style: AppTextStyles.bodyMedium(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              textAlign: TextAlign.center,
                              provider.getAgroclimaticRiskTitle(l10n),
                              style: AppTextStyles.bodyMediumBold(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              textAlign: TextAlign.center,
                              provider.getAgroclimaticRiskMessage(l10n),
                              style: AppTextStyles.bodyMedium(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      if (provider.hasHarvestProjection) ...[
                        SizedBox(
                          key: _harvestKey,
                          child: Text(
                            l10n.riskScoreHarvestMessage(
                              riskProvider.selectedCropModel?.name ?? '',
                              riskProvider.selectedCropVarietyModel?.name ?? '',
                            ),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium(),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.sm),

                        FilledCardWidget(
                          child: Text(
                            textAlign: TextAlign.center,
                            provider.harvestProjectionValue,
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

                      const SizedBox(height: AppSpacing.sm),

                      SizedBox(
                        key: _carbonKey,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: AppSpacing.sm,
                          children: [
                            SvgPicture.asset(
                              provider.co2ClassificationImage,
                              width: AppSpacing.xxl,
                            ),
                            Text(
                              textAlign: TextAlign.center,
                              provider.getCo2ClassificationTitle(l10n),
                              style: AppTextStyles.bodyMediumBold(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      FilledCardWidget(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: AppSpacing.sm,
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
                                spacing: AppSpacing.sm,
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

                      const SizedBox(height: AppSpacing.sm),

                      if (provider.hasAlternativeCrops) ...[
                        SizedBox(
                          key: _resilientKey,
                          child: Text(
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
                        ),

                        const SizedBox(height: AppSpacing.sm),

                        FilledCardWidget(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                l10n.riskScoreHarvestAlternativeCardTitle,
                                style: AppTextStyles.bodyMediumBold(),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  CachedImageWidget(
                                    path: riskProvider
                                            .selectedCropModel?.iconUrl ??
                                        '',
                                    width: AppSpacing.xxl,
                                    height: AppSpacing.xxl,
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        style: AppTextStyles.bodyMedium(),
                                        '${provider.riskScoreResult?.data?.riskAnalysisSmartCropAlternatives.first.cropName ?? ''}, ${provider.riskScoreResult?.data?.riskAnalysisSmartCropAlternatives.first.cropVarietyName ?? ''}',
                                      ),
                                      Text(
                                        l10n.riskScoreMediumRiskLabel,
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Text(l10n.riskScoreNoAlternativeCropsMessage),
                      ],

                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

void _scrollToSection(GlobalKey key) {
  if (key.currentContext != null) {
    Scrollable.ensureVisible(
      key.currentContext!,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      alignment: 0.1,
    );
  }
}

class _SliverTabGroupDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _SliverTabGroupDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabGroupDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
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
  late Timer _timer;
  int _textIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);

    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        setState(() {
          _textIndex = (_textIndex + 1) % 2;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                _textIndex == 0
                    ? l10n.riskScoreLoadingResultText1
                    : l10n.riskScoreLoadingResultText2,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMediumBold(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimens.paddingBody * 2,
            ),
            child: LinearProgressIndicator(
              backgroundColor: AppColors.lightGray,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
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
