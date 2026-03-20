import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/searchable_dropdown_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/presentation/risk_score/choose_crop_technology_level/choose_crop_technology_level_screen.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/empty_farms_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_slider_selector_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class RiskScoreScreen extends StatefulWidget {
  const RiskScoreScreen({super.key});

  @override
  State<RiskScoreScreen> createState() => _RiskScoreScreenState();
}

class _RiskScoreScreenState extends State<RiskScoreScreen> {
  late final RiskScoreProvider provider;
  final farmProvider = locator<FarmProvider>();
  final _formKey = GlobalKey<FormState>();

  int? _lastFarmIdLoaded;
  bool _showCropError = false;

  @override
  void initState() {
    super.initState();

    provider = locator<RiskScoreProvider>();
    farmProvider.addListener(_farmListener);
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      provider.resetSelection();
      await _loadFromSelectedFarm(force: true);
    });
  }

  @override
  void dispose() {
    farmProvider.removeListener(_farmListener);
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    if (provider.status == RiskScoreStateEnum.error) {
      final l10n = AppLocalizations.of(context)!;
      locator<NotificationService>().showSystemError(
        l10n.unexpectedErrorOccurredTryAgainLater,
      );
    }

    setState(() {});
  }

  void _farmListener() {
    final farmId = farmProvider.selectedFarm?.farmId;
    if (farmId == null) return;

    if (_lastFarmIdLoaded == farmId) return;

    _loadFromSelectedFarm();
  }

  Future<void> _loadFromSelectedFarm({bool force = false}) async {
    final farmId = farmProvider.selectedFarm?.farmId;
    if (farmId == null) return;

    if (!force && _lastFarmIdLoaded == farmId) return;

    _lastFarmIdLoaded = farmId;

    await provider.fetchInitialData();
  }

  Future<void> _goToFarmScreen() async {
    final updated = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => FarmFormScreen()));

    if (updated != null && updated) {
      await locator<AppBootstrapper>().refreshMainData();
      await _loadFromSelectedFarm(force: true);
    }
  }

  void _validateSelection() {
    setState(() {
      _showCropError = provider.selectedCropId == null;
    });

    final isFormValid = _formKey.currentState?.validate() ?? false;

    if (_showCropError || !isFormValid) {
      return;
    }

    final selectedFarm = farmProvider.selectedFarm;
    final selectedCrop = provider.allCrops.firstWhere(
      (c) => c.cropId == provider.selectedCropId,
    );
    final selectedVariety = provider.cropVarieties.firstWhere(
      (v) => v.cropVarietyId == provider.selectedVarietyId,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChooseCropTechnologyLevelScreen(
          farmName: selectedFarm?.name ?? '',
          cropName: selectedCrop.name,
          varietyName: selectedVariety.name,
          cultivationFrequencyId: selectedCrop.cultivationFrequencyId,
          cropIconUrl: selectedCrop.iconUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.riskScoreScreenTitle,
      padding: EdgeInsets.zero,
      scroll: false,
      appBarActions: const [],
      footerHeight: AppDimens.footerHeight,
      footerPadding: AppDimens.footerPadding,
      footer: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _validateSelection,
          child: Text(l10n.btnContinue),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.sm),
          AnimatedBuilder(
            animation: farmProvider,
            builder: (_, __) {
              if (farmProvider.farms.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingBody,
                  ),
                  child: EmptyFarmsWidget(
                    title: l10n.sowingCalendarEmptyFarmsTitle,
                    description: l10n.sowingCalendarEmptyFarmsDescription,
                    onAction: _goToFarmScreen,
                  ),
                );
              }

              final selectedFarm = farmProvider.selectedFarm;
              if (selectedFarm == null) {
                return const SizedBox(height: AppSpacing.lg * 2);
              }

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                child: FarmSliderSelectorWidget(
                  onSelected: (farmId) {
                    _lastFarmIdLoaded = farmId;
                  },
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: AnimatedBuilder(
              animation: Listenable.merge([provider, farmProvider]),
              builder: (context, _) {
                if (farmProvider.farms.isEmpty ||
                    farmProvider.selectedFarm == null) {
                  return const SizedBox.shrink();
                }

                if (provider.status == RiskScoreStateEnum.loadingInitialData) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingBody,
                    ),
                    children: [
                      TextFieldWidget(
                        labelText: l10n.riskScoreSearchCropLabel,
                        hintText: l10n.riskScoreSearchCropHint,
                        onChanged: (value) {
                          provider.filterCrops(value);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),

                      if (provider.filteredCrops.isNotEmpty)
                        ListHorizontalWidget(
                          items: provider.filteredCrops
                              .map(
                                (c) => ItemHorizontalModel(
                                  id: c.cropId,
                                  typeId: 0,
                                  name: c.name,
                                  imageUrl: c.iconUrl,
                                ),
                              )
                              .toList(),
                          selectedId: provider.selectedCropId,
                          selectedColor: AppColors.primary,
                          onTap: (item) {
                            if (item.id != null) {
                              provider.selectCrop(item.id!);
                              provider.selectVariety(null);
                              setState(() {
                                _showCropError = false;
                              });
                            }
                          },
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.lg,
                          ),
                          child: Center(child: Text(l10n.itemsNotFound)),
                        ),

                      if (_showCropError && provider.selectedCropId == null)
                        Text(
                          l10n.requiredField,
                          style: AppTextStyles.bodyMedium().copyWith(
                            color: AppColors.error,
                            fontSize: 12,
                          ),
                        ),

                      const SizedBox(height: AppSpacing.md),

                      if (provider.selectedCropId != null) ...[
                        if (provider.status ==
                            RiskScoreStateEnum.loadingVarieties)
                          const Center(child: CircularProgressIndicator())
                        else
                          SearchableDropdownFieldWidget<int>(
                            key: ValueKey(provider.selectedCropId),
                            label: l10n.riskScoreSelectVarietyLabel,
                            hintText: l10n.selectAnOption,
                            validator: (value) {
                              if (value == null) {
                                return l10n.requiredField;
                              }
                              return null;
                            },
                            entries: provider.cropVarieties
                                .map(
                                  (variety) => DropdownMenuEntry<int>(
                                    value: variety.cropVarietyId,
                                    label: variety.name,
                                  ),
                                )
                                .toList(),
                            onSelected: (value) {
                              provider.selectVariety(value);
                            },
                          ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
