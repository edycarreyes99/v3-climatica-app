import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/dropdown_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_provider.dart';
import 'package:v3_climatica_app/presentation/risk_score/sowing_questions/sowing_questions_screen.dart';
import 'package:v3_climatica_app/presentation/risk_score/widgets/selected_crop_info_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ChooseCropTechnologyLevelScreen extends StatefulWidget {
  const ChooseCropTechnologyLevelScreen({
    super.key,
  });

  @override
  State<ChooseCropTechnologyLevelScreen> createState() =>
      _ChooseCropTechnologyLevelScreenState();
}

class _ChooseCropTechnologyLevelScreenState
    extends State<ChooseCropTechnologyLevelScreen> {
  late final RiskScoreProvider riskProvider;
  late final FarmProvider farmProvider;
  final _formKey = GlobalKey<FormState>();
  bool _showError = false;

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

    if (riskProvider.status == RiskScoreStateEnum.error) {
      final l10n = AppLocalizations.of(context)!;
      locator<NotificationService>().showSystemError(
        l10n.unexpectedErrorOccurredTryAgainLater,
      );
    }

    setState(() {});
  }

  void _onNextPressed() {
    final isFormValid = _formKey.currentState?.validate() ?? false;

    setState(() {
      _showError = riskProvider.technologyLevelId == null;
    });

    if (_showError || !isFormValid) {
      return;
    }

    riskProvider.resetQuestions();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SowingQuestionsScreen(),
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
          onPressed: _onNextPressed,
          child: Text(l10n.btnContinue),
        ),
      ),
      child: AnimatedBuilder(
        animation: riskProvider,
        builder: (context, _) {
          if (riskProvider.status == RiskScoreStateEnum.loadingInitialData) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final selectedTechnologyLevel = riskProvider.technologyLevels
              .where(
                (e) => e.technologyLevelId == riskProvider.technologyLevelId,
              )
              .firstOrNull;

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.sm),
                SelectedCropInfoWidget(
                  cropName: selectedCrop.name,
                  varietyName: selectedVariety.name,
                  cropIconUrl: selectedCrop.iconUrl,
                  technologyLevelName: selectedTechnologyLevel?.name,
                  showTechnologyLevelName: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownFieldWidget<int>(
                  labelText: l10n.riskScoreSelectTechnologyLevelLabel,
                  hintText: l10n.selectAnOption,
                  validator: (value) {
                    if (value == null) {
                      return l10n.requiredField;
                    }
                    return null;
                  },
                  items: riskProvider.technologyLevels
                      .map(
                        (level) => DropdownMenuItem<int>(
                          value: level.technologyLevelId,
                          child: Text(level.name),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    riskProvider.setTechnologyLevelId(val);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          );
        },
      ),
    );
  }
}
