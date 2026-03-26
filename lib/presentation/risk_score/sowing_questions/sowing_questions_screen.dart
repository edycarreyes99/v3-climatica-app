import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/cultivation_frecuency_enum.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/widgets/dropdown_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_provider.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_result/risk_score_result_screen.dart';
import 'package:v3_climatica_app/presentation/risk_score/widgets/selected_crop_info_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SowingQuestionsScreen extends StatefulWidget {
  const SowingQuestionsScreen({super.key});

  @override
  State<SowingQuestionsScreen> createState() => _SowingQuestionsScreenState();
}

class _SowingQuestionsScreenState extends State<SowingQuestionsScreen> {
  late final RiskScoreProvider riskProvider;
  late final FarmProvider farmProvider;
  final _formKey = GlobalKey<FormState>();
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    riskProvider = locator<RiskScoreProvider>();
    farmProvider = locator<FarmProvider>();
    riskProvider.addListener(_providerListener);
  }

  @override
  void dispose() {
    riskProvider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    if (riskProvider.status == RiskScoreStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }

    setState(() {});
  }

  bool get isPerennial {
    final selectedCrop = riskProvider.allCrops.firstWhere(
      (c) => c.cropId == riskProvider.selectedCropId,
    );
    return selectedCrop.cultivationFrequencyId ==
        CultivationFrequencyEnum.perennial.value;
  }

  void _getRiskScore() {
    setState(() {
      _showErrors = true;
    });

    final isFormValid = _formKey.currentState?.validate() ?? false;

    if (!isFormValid || !riskProvider.isValid(isPerennial)) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RiskScoreResultScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final selectedCropId = riskProvider.selectedCropId;
    final selectedVarietyId = riskProvider.selectedVarietyId;

    if (selectedCropId == null || selectedVarietyId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final selectedCrop = riskProvider.allCrops.firstWhere(
      (c) => c.cropId == selectedCropId,
    );
    final selectedVariety = riskProvider.cropVarieties.firstWhere(
      (v) => v.cropVarietyId == selectedVarietyId,
    );
    final selectedFarm = farmProvider.selectedFarm;
    final selectedTechnologyLevel = riskProvider.technologyLevels
        .where((e) => e.technologyLevelId == riskProvider.technologyLevelId)
        .firstOrNull;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: selectedFarm?.name ?? '',
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
      scroll: true,
      footerHeight: AppDimens.footerHeight,
      footerPadding: AppDimens.footerPadding,
      footer: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.white,
          ),
          onPressed: _getRiskScore,
          child: Text(l10n.riskScoreCalculateResultBtn),
        ),
      ),
      child: AnimatedBuilder(
        animation: riskProvider,
        builder: (context, _) {
          if (riskProvider.status == RiskScoreStateEnum.loadingInitialData) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppDimens.paddingBody),
                child: CircularProgressIndicator(),
              ),
            );
          }
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.md),
                SelectedCropInfoWidget(
                  cropName: selectedCrop.name,
                  varietyName: selectedVariety.name,
                  cropIconUrl: selectedCrop.iconUrl,
                  technologyLevelName: selectedTechnologyLevel?.name,
                  showTechnologyLevelName: selectedTechnologyLevel != null,
                ),
                if (isPerennial) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.riskScoreCropAgeLabel,
                    style: AppTextStyles.bodyMediumBold(),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DropdownFieldWidget<int>(
                          labelText: l10n.riskScoreYearsLabel,
                          hintText: l10n.selectAnOption,
                          initialValue: riskProvider.cropAgeYear,
                          isExpanded: true,
                          autovalidateMode: _showErrors
                              ? AutovalidateMode.always
                              : AutovalidateMode.onUserInteraction,
                          validator: (value) {
                            if (value == null) {
                              return l10n.requiredField;
                            }
                            return null;
                          },
                          items: List.generate(
                            5,
                            (index) => DropdownMenuItem(
                              value: index,
                              child: Text(index.toString()),
                            ),
                          ),
                          onChanged: (val) {
                            riskProvider.setCropAgeYear(val);
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: DropdownFieldWidget<int>(
                          labelText: l10n.riskScoreMonthsLabel,
                          hintText: l10n.selectAnOption,
                          initialValue: riskProvider.cropAgeMonth,
                          isExpanded: true,
                          autovalidateMode: _showErrors
                              ? AutovalidateMode.always
                              : AutovalidateMode.onUserInteraction,
                          validator: (value) {
                            if (value == null) {
                              return l10n.requiredField;
                            }
                            return null;
                          },
                          items: List.generate(
                            12,
                            (index) => DropdownMenuItem(
                              value: index,
                              child: Text(index.toString()),
                            ),
                          ),
                          onChanged: (val) {
                            riskProvider.setCropAgeMonth(val);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                TabGroupWidget<bool>(
                  label: l10n.riskScoreCultivatedBeforeQuestion,
                  initialSelectedValue: riskProvider.hasPreviousExperience,
                  onSelectionChange: riskProvider.setHasPreviousExperience,
                  children: [
                    TabGroupButtonWidget(label: l10n.riskScoreYes, value: true),
                    TabGroupButtonWidget(label: l10n.riskScoreNo, value: false),
                  ],
                ),
                if (_showErrors && riskProvider.hasPreviousExperience == null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      l10n.requiredField,
                      style: AppTextStyles.bodySmall().copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),

                const SizedBox(height: AppSpacing.md),
                DropdownFieldWidget<int>(
                  labelText: l10n.riskScorePreviousExperienceLabel,
                  hintText: l10n.selectAnOption,
                  initialValue: riskProvider.producerExperienceId,
                  isExpanded: true,
                  autovalidateMode: _showErrors
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
                  validator: (value) =>
                      value == null ? l10n.requiredField : null,
                  items: riskProvider.producerExperiences
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.producerExperienceId,
                          child: Text(e.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => riskProvider.setProducerExperienceId(val),
                ),

                const SizedBox(height: AppSpacing.md),
                DropdownFieldWidget<int>(
                  labelText: l10n.riskScoreSeedOriginLabel,
                  hintText: l10n.selectAnOption,
                  initialValue: riskProvider.seedCategoryId,
                  isExpanded: true,
                  autovalidateMode: _showErrors
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
                  validator: (value) =>
                      value == null ? l10n.requiredField : null,
                  items: riskProvider.seedCategories
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.seedCategoryId,
                          child: Text(e.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => riskProvider.setSeedCategoryId(val),
                ),

                const SizedBox(height: AppSpacing.md),
                TabGroupWidget<bool>(
                  label: l10n.riskScoreHasIrrigationSystemQuestion,
                  initialSelectedValue: riskProvider.hasIrrigationSystem,
                  onSelectionChange: riskProvider.setHasIrrigationSystem,
                  children: [
                    TabGroupButtonWidget(label: l10n.riskScoreYes, value: true),
                    TabGroupButtonWidget(label: l10n.riskScoreNo, value: false),
                  ],
                ),
                if (_showErrors && riskProvider.hasIrrigationSystem == null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      l10n.requiredField,
                      style: AppTextStyles.bodySmall().copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),

                if (riskProvider.hasIrrigationSystem == true) ...[
                  const SizedBox(height: AppSpacing.md),
                  DropdownFieldWidget<int>(
                    labelText: l10n.riskScoreIrrigationSourceLabel,
                    hintText: l10n.selectAnOption,
                    initialValue: riskProvider.irrigationWaterSourceId,
                    isExpanded: true,
                    autovalidateMode: _showErrors
                        ? AutovalidateMode.always
                        : AutovalidateMode.onUserInteraction,
                    validator: (value) =>
                        value == null ? l10n.requiredField : null,
                    items: riskProvider.irrigationWaterSources
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.irrigationWaterSourceId,
                            child: Text(
                              e.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => riskProvider.setIrrigationWaterSourceId(val),
                  ),
                ],

                const SizedBox(height: AppSpacing.md),
                TabGroupWidget<bool>(
                  label: l10n.riskScoreAppliesPestControlQuestion,
                  initialSelectedValue: riskProvider.hasPestControlManagementPlan,
                  onSelectionChange: riskProvider.setHasPestControlManagementPlan,
                  children: [
                    TabGroupButtonWidget(label: l10n.riskScoreYes, value: true),
                    TabGroupButtonWidget(label: l10n.riskScoreNo, value: false),
                  ],
                ),
                if (_showErrors && riskProvider.hasPestControlManagementPlan == null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      l10n.requiredField,
                      style: AppTextStyles.bodySmall().copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          );
        },
      ),
    );
  }
}
