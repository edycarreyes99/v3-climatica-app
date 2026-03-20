import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_result/risk_score_result_provider.dart';
import 'package:v3_climatica_app/presentation/risk_score/widgets/selected_crop_info_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class RiskScoreResultScreen extends StatefulWidget {
  final String farmName;
  final String cropName;
  final String varietyName;
  final String? technologyLevelName;
  final String? cropIconUrl;
  final int? years;
  final int? months;
  final bool? cultivatedBefore;
  final String? previousExperienceName;
  final String? seedOriginName;
  final bool? hasIrrigationSystem;
  final String? irrigationSourceName;
  final bool? appliesPestControl;

  const RiskScoreResultScreen({
    super.key,
    required this.farmName,
    required this.cropName,
    required this.varietyName,
    this.technologyLevelName,
    this.cropIconUrl,
    this.years,
    this.months,
    this.cultivatedBefore,
    this.previousExperienceName,
    this.seedOriginName,
    this.hasIrrigationSystem,
    this.irrigationSourceName,
    this.appliesPestControl,
  });

  @override
  State<RiskScoreResultScreen> createState() => _RiskScoreResultScreenState();
}

class _RiskScoreResultScreenState extends State<RiskScoreResultScreen> {
  late final RiskScoreResultProvider provider;
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _agroclimaticRiskKey = GlobalKey();
  final GlobalKey _harvestProjectionKey = GlobalKey();
  final GlobalKey _carbonFootprintKey = GlobalKey();
  final GlobalKey _resilientCropKey = GlobalKey();

  bool _isAutoScrolling = false;

  @override
  void initState() {
    super.initState();
    provider = locator<RiskScoreResultProvider>();
    provider.reset();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.calculate();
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

  void _scrollToSection(int index) {
    if (_isAutoScrolling) return;

    GlobalKey? targetKey;
    switch (index) {
      case 0:
        targetKey = _agroclimaticRiskKey;
        break;
      case 1:
        targetKey = _harvestProjectionKey;
        break;
      case 2:
        targetKey = _carbonFootprintKey;
        break;
      case 3:
        targetKey = _resilientCropKey;
        break;
    }

    if (targetKey != null && targetKey.currentContext != null) {
      _isAutoScrolling = true;
      Scrollable.ensureVisible(
        targetKey.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      ).then((_) {
        _isAutoScrolling = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: widget.farmName,
      padding: EdgeInsets.zero,
      scroll: false,
      child: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          if (provider.status == RiskScoreResultStatusEnum.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                child: TabGroupWidget<int>(
                  showLabel: false,
                  labelSpacing: 0,
                  scrollable: true,
                  initialSelectedValue: provider.selectedTabIndex,
                  onSelectionChange: (value) {
                    provider.selectTab(value);
                    _scrollToSection(value);
                  },
                  children: [
                    TabGroupButtonWidget(
                      label: l10n.riskScoreResultAgroclimaticRiskTab,
                      value: 0,
                    ),
                    TabGroupButtonWidget(
                      label: l10n.riskScoreResultHarvestProjectionTab,
                      value: 1,
                    ),
                    TabGroupButtonWidget(
                      label: l10n.riskScoreResultCarbonFootprintTab,
                      value: 2,
                    ),
                    TabGroupButtonWidget(
                      label: l10n.riskScoreResultResilientCropTab,
                      value: 3,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (_isAutoScrolling) return false;

                    // Sync tab index based on scroll position
                    final agroclimaticRect = _getRect(_agroclimaticRiskKey);
                    final harvestRect = _getRect(_harvestProjectionKey);
                    final carbonRect = _getRect(_carbonFootprintKey);
                    final resilientRect = _getRect(_resilientCropKey);

                    // A simple way is to check which one is most visible or above a threshold
                    if (resilientRect != null && resilientRect.top < 200) {
                      provider.selectTab(3);
                    } else if (carbonRect != null && carbonRect.top < 200) {
                      provider.selectTab(2);
                    } else if (harvestRect != null && harvestRect.top < 200) {
                      provider.selectTab(1);
                    } else if (agroclimaticRect != null && agroclimaticRiskRectTop < 200) {
                      provider.selectTab(0);
                    }

                    return false;
                  },
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingBody,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.md),
                        _buildSummaryCard(l10n),
                        const SizedBox(height: AppSpacing.lg),

                        // Sections
                        _buildSectionTitle(
                          l10n.riskScoreResultAgroclimaticRiskTitle,
                          _agroclimaticRiskKey,
                        ),
                        const FilledCardWidget(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Text('Content for Agroclimatic Risk...'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        _buildSectionTitle(
                          l10n.riskScoreResultHarvestProjectionTitle,
                          _harvestProjectionKey,
                        ),
                        const FilledCardWidget(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Text('Content for Harvest Projection...'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        _buildSectionTitle(
                          l10n.riskScoreResultCarbonFootprintTitle,
                          _carbonFootprintKey,
                        ),
                        const FilledCardWidget(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Text('Content for Carbon Footprint...'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        _buildSectionTitle(
                          l10n.riskScoreResultResilientCropTitle,
                          _resilientCropKey,
                        ),
                        const FilledCardWidget(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Text('Content for Resilient Crop...'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Rect? _getRect(GlobalKey key) {
    final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return null;
    final position = renderBox.localToGlobal(Offset.zero);
    return position & renderBox.size;
  }

  double get agroclimaticRiskRectTop => _getRect(_agroclimaticRiskKey)?.top ?? double.infinity;

  Widget _buildSectionTitle(String title, GlobalKey key) {
    return Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        title,
        style: AppTextStyles.bodyLargeBold().copyWith(color: AppColors.orange),
      ),
    );
  }

  Widget _buildSummaryCard(AppLocalizations l10n) {
    return FilledCardWidget(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.riskScoreResultSummaryTitle,
              style: AppTextStyles.bodyLargeBold(),
            ),
            const SizedBox(height: AppSpacing.sm),
            SelectedCropInfoWidget(
              cropName: widget.cropName,
              varietyName: widget.varietyName,
              cropIconUrl: widget.cropIconUrl,
              technologyLevelName: widget.technologyLevelName,
              showTechnologyLevelName: widget.technologyLevelName != null,
            ),
            const Divider(height: AppSpacing.lg),
            _buildSummaryRow(
              l10n.riskScoreResultManagementLabel,
              widget.technologyLevelName ?? '-',
            ),
            if (widget.years != null || widget.months != null)
              _buildSummaryRow(
                l10n.riskScoreCropAgeLabel,
                '${widget.years ?? 0} ${l10n.riskScoreYearsLabel}, ${widget.months ?? 0} ${l10n.riskScoreMonthsLabel}',
              ),
            _buildSummaryRow(
              l10n.riskScoreCultivatedBeforeQuestion,
              widget.cultivatedBefore == true ? l10n.riskScoreYes : l10n.riskScoreNo,
            ),
            _buildSummaryRow(
              l10n.riskScorePreviousExperienceLabel,
              widget.previousExperienceName ?? '-',
            ),
            _buildSummaryRow(
              l10n.riskScoreSeedOriginLabel,
              widget.seedOriginName ?? '-',
            ),
            _buildSummaryRow(
              l10n.riskScoreResultIrrigationLabel,
              widget.hasIrrigationSystem == true
                  ? widget.irrigationSourceName ?? l10n.riskScoreYes
                  : l10n.riskScoreNo,
            ),
            _buildSummaryRow(
              l10n.riskScoreResultControlMeasuresLabel,
              widget.appliesPestControl == true ? l10n.riskScoreYes : l10n.riskScoreNo,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: AppTextStyles.bodySmallBold(),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyles.bodySmall(),
            ),
          ),
        ],
      ),
    );
  }
}
