import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/cultivation_frecuency_enum.dart';
import 'package:v3_climatica_app/core/widgets/dropdown_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/risk_score/sowing_questions/sowing_questions_provider.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_result/risk_score_result_screen.dart';
import 'package:v3_climatica_app/presentation/risk_score/widgets/selected_crop_info_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SowingQuestionsScreen extends StatefulWidget {
  final String farmName;
  final String cropName;
  final String varietyName;
  final String? technologyLevelName;
  final String? cropIconUrl;
  final int cultivationFrequencyId;

  const SowingQuestionsScreen({
    super.key,
    required this.farmName,
    required this.cropName,
    required this.varietyName,
    this.technologyLevelName,
    this.cropIconUrl,
    required this.cultivationFrequencyId,
  });

  @override
  State<SowingQuestionsScreen> createState() => _SowingQuestionsScreenState();
}

class _SowingQuestionsScreenState extends State<SowingQuestionsScreen> {
  late final SowingQuestionsProvider provider;
  final _formKey = GlobalKey<FormState>();
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    provider = locator<SowingQuestionsProvider>();
    provider.reset();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.loadInitialData();
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == SowingQuestionsStatusEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }

    setState(() {});
  }

  bool get isPerennial =>
      widget.cultivationFrequencyId == CultivationFrequencyEnum.perennial.value;

  void _onNextPressed() {
    setState(() {
      _showErrors = true;
    });

    final isFormValid = _formKey.currentState?.validate() ?? false;

    if (!isFormValid || !provider.isValid(isPerennial)) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RiskScoreResultScreen(
          farmName: widget.farmName,
          cropName: widget.cropName,
          varietyName: widget.varietyName,
          cropIconUrl: widget.cropIconUrl,
          technologyLevelName: widget.technologyLevelName,
          years: provider.selectedYears,
          months: provider.selectedMonths,
          cultivatedBefore: provider.cultivatedBefore,
          previousExperienceName: provider.previousExperienceName,
          seedOriginName: provider.seedOriginName,
          hasIrrigationSystem: provider.hasIrrigationSystem,
          irrigationSourceName: provider.irrigationSourceName,
          appliesPestControl: provider.appliesPestControl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: widget.farmName,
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
          onPressed: _onNextPressed,
          child: Text(l10n.riskScoreCalculateResultBtn),
        ),
      ),
      child: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          if (provider.status == SowingQuestionsStatusEnum.loadingInitialData) {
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
                  cropName: widget.cropName,
                  varietyName: widget.varietyName,
                  cropIconUrl: widget.cropIconUrl,
                  technologyLevelName: widget.technologyLevelName,
                  showTechnologyLevelName: widget.technologyLevelName != null,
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
                          initialValue: provider.selectedYears,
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
                            provider.selectYears(val);
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: DropdownFieldWidget<int>(
                          labelText: l10n.riskScoreMonthsLabel,
                          hintText: l10n.selectAnOption,
                          initialValue: provider.selectedMonths,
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
                            provider.selectMonths(val);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                TabGroupWidget<bool>(
                  label: l10n.riskScoreCultivatedBeforeQuestion,
                  initialSelectedValue: provider.cultivatedBefore,
                  onSelectionChange: provider.selectCultivatedBefore,
                  children: [
                    TabGroupButtonWidget(label: l10n.riskScoreYes, value: true),
                    TabGroupButtonWidget(label: l10n.riskScoreNo, value: false),
                  ],
                ),
                if (_showErrors && provider.cultivatedBefore == null)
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
                  initialValue: provider.previousExperience,
                  isExpanded: true,
                  autovalidateMode: _showErrors
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
                  validator: (value) =>
                      value == null ? l10n.requiredField : null,
                  items: provider.producerExperiences
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.producerExperienceId,
                          child: Text(e.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => provider.selectPreviousExperience(val),
                ),

                const SizedBox(height: AppSpacing.md),
                DropdownFieldWidget<int>(
                  labelText: l10n.riskScoreSeedOriginLabel,
                  hintText: l10n.selectAnOption,
                  initialValue: provider.seedOrigin,
                  isExpanded: true,
                  autovalidateMode: _showErrors
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
                  validator: (value) =>
                      value == null ? l10n.requiredField : null,
                  items: provider.seedCategories
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.seedCategoryId,
                          child: Text(e.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => provider.selectSeedOrigin(val),
                ),

                const SizedBox(height: AppSpacing.md),
                TabGroupWidget<bool>(
                  label: l10n.riskScoreHasIrrigationSystemQuestion,
                  initialSelectedValue: provider.hasIrrigationSystem,
                  onSelectionChange: provider.selectHasIrrigationSystem,
                  children: [
                    TabGroupButtonWidget(label: l10n.riskScoreYes, value: true),
                    TabGroupButtonWidget(label: l10n.riskScoreNo, value: false),
                  ],
                ),
                if (_showErrors && provider.hasIrrigationSystem == null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      l10n.requiredField,
                      style: AppTextStyles.bodySmall().copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),

                if (provider.hasIrrigationSystem == true) ...[
                  const SizedBox(height: AppSpacing.md),
                  DropdownFieldWidget<int>(
                    labelText: l10n.riskScoreIrrigationSourceLabel,
                    hintText: l10n.selectAnOption,
                    initialValue: provider.irrigationSource,
                    isExpanded: true,
                    autovalidateMode: _showErrors
                        ? AutovalidateMode.always
                        : AutovalidateMode.onUserInteraction,
                    validator: (value) =>
                        value == null ? l10n.requiredField : null,
                    items: provider.irrigationWaterSources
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
                    onChanged: (val) => provider.selectIrrigationSource(val),
                  ),
                ],

                const SizedBox(height: AppSpacing.md),
                TabGroupWidget<bool>(
                  label: l10n.riskScoreAppliesPestControlQuestion,
                  initialSelectedValue: provider.appliesPestControl,
                  onSelectionChange: provider.selectAppliesPestControl,
                  children: [
                    TabGroupButtonWidget(label: l10n.riskScoreYes, value: true),
                    TabGroupButtonWidget(label: l10n.riskScoreNo, value: false),
                  ],
                ),
                if (_showErrors && provider.appliesPestControl == null)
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
