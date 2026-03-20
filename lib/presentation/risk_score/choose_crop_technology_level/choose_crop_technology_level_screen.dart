import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/dropdown_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/risk_score/choose_crop_technology_level/choose_crop_technology_level_provider.dart';
import 'package:v3_climatica_app/presentation/risk_score/sowing_questions/sowing_questions_screen.dart';
import 'package:v3_climatica_app/presentation/risk_score/widgets/selected_crop_info_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ChooseCropTechnologyLevelScreen extends StatefulWidget {
  final String farmName;
  final String cropName;
  final String varietyName;
  final String? cropIconUrl;
  final int cultivationFrequencyId;

  const ChooseCropTechnologyLevelScreen({
    super.key,
    required this.farmName,
    required this.cropName,
    required this.varietyName,
    required this.cultivationFrequencyId,
    this.cropIconUrl,
  });

  @override
  State<ChooseCropTechnologyLevelScreen> createState() =>
      _ChooseCropTechnologyLevelScreenState();
}

class _ChooseCropTechnologyLevelScreenState
    extends State<ChooseCropTechnologyLevelScreen> {
  late final ChooseCropTechnologyLevelProvider provider;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    provider = locator<ChooseCropTechnologyLevelProvider>();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await provider.fetchInitialData();
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    if (provider.status == ChooseCropTechnologyLevelStateEnum.error) {
      final l10n = AppLocalizations.of(context)!;
      locator<NotificationService>().showSystemError(
        l10n.unexpectedErrorOccurredTryAgainLater,
      );
    }

    setState(() {});
  }

  void _onNextPressed() {
    final isFormValid = _formKey.currentState?.validate() ?? false;

    if (!isFormValid) {
      return;
    }

    final selectedLevel = provider.technologyLevels.firstWhere(
      (e) => e.technologyLevelId == provider.selectedTechnologyLevelId,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SowingQuestionsScreen(
          farmName: widget.farmName,
          cropName: widget.cropName,
          varietyName: widget.varietyName,
          cropIconUrl: widget.cropIconUrl,
          technologyLevelName: selectedLevel.name,
          cultivationFrequencyId: widget.cultivationFrequencyId,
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
          onPressed: _onNextPressed,
          child: Text(l10n.btnContinue),
        ),
      ),
      child: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          if (provider.status == ChooseCropTechnologyLevelStateEnum.loading) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.only(top: AppSpacing.xxl),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final selectedTechnologyLevel = provider.technologyLevels
              .where(
                (e) =>
                    e.technologyLevelId == provider.selectedTechnologyLevelId,
              )
              .firstOrNull;

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.sm),
                SelectedCropInfoWidget(
                  cropName: widget.cropName,
                  varietyName: widget.varietyName,
                  cropIconUrl: widget.cropIconUrl,
                  technologyLevelName: selectedTechnologyLevel?.name,
                  showTechnologyLevelName: true,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownFieldWidget<int>(
                  labelText: l10n.riskScoreSelectTechnologyLevelLabel,
                  hintText: l10n.selectAnOption,
                  validator: (value) {
                    if (value == null) {
                      return l10n.requiredField;
                    }
                    return null;
                  },
                  items: provider.technologyLevels
                      .map(
                        (level) => DropdownMenuItem<int>(
                          value: level.technologyLevelId,
                          child: Text(level.name),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    provider.selectTechnologyLevel(val);
                  },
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
