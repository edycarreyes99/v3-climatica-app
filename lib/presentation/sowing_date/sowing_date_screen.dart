import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/searchable_dropdown_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/date_range_calendar_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/empty_farms_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_slider_selector_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/presentation/sowing_date/sowing_date_provider.dart';
import 'package:v3_climatica_app/presentation/sowing_date/widgets/crop_section_header_widget.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SowingDateScreen extends StatefulWidget {
  const SowingDateScreen({super.key});

  @override
  State<SowingDateScreen> createState() => _SowingDateScreenState();
}

class _SowingDateScreenState extends State<SowingDateScreen> {
  late final SowingDateProvider provider;
  final farmProvider = locator<FarmProvider>();

  final _formKey = GlobalKey<FormState>();
  bool _hasTriedSubmission = false;

  int? _lastFarmIdLoaded;

  @override
  void initState() {
    super.initState();

    provider = locator<SowingDateProvider>();
    farmProvider.addListener(_farmListener);
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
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

    if (provider.status == SowingDateState.error) {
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
    provider.setFarmId(farmId);

    await provider.loadInitialData();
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

  Future<void> _onAddCropPressed() async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const InterestScreen(
          flow: InterestFlow.sowingDate,
          initialTab: InterestTab.crops,
        ),
      ),
    );

    if (updated == true) {
      await provider.linkNewCropsToFarm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      appBarTitle: l10n.sowingDate,
      showBackButton: true,
      scroll: false,
      footerHeight: AppDimens.footerHeight,
      footerPadding: AppDimens.footerPadding,
      footer: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() => _hasTriedSubmission = true);
                if (_formKey.currentState?.validate() == true &&
                    provider.selectedCropId != null) {
                  Navigator.of(context).pop();
                }
              },
              child: Text(l10n.sowingDateConsultButton),
            ),
          );
        },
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
                return const SizedBox(height: AppSpacing.sm);
              }

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                child: FarmSliderSelectorWidget(
                  onSelected: (farmId) {
                    _lastFarmIdLoaded = farmId;
                    provider.setFarmId(farmId);
                  },
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: AnimatedBuilder(
              animation: Listenable.merge([provider, farmProvider]),
              builder: (context, _) {
                if (farmProvider.farms.isEmpty ||
                    farmProvider.selectedFarm == null) {
                  return const SizedBox.shrink();
                }

                return Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingBody,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DateRangeCalendarWidget(
                              initialRange: provider.dateRange,
                              onRangeChanged: (range) =>
                                  provider.setDateRange(range),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CropSectionHeader(
                        title: l10n.sowingDateCropsTitle,
                        count: provider.farmCrops.length,
                        actionText: l10n.sowingDateAddCrop,
                        onAction: _onAddCropPressed,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListHorizontalWidget(
                            items: provider.farmCrops
                                .map(
                                  (c) => ItemHorizontalModel(
                                    id: c.cropId,
                                    name: c.name,
                                    imageUrl: c.iconUrl,
                                    typeId: ItemHorizontalTypeEnum.crop.value,
                                  ),
                                )
                                .toList(),
                            selectedId: provider.selectedCropId,
                            selectedColor: AppColors.primary,
                            onTap: (item) => provider.selectCrop(item.id!),
                          ),
                          if (_hasTriedSubmission &&
                              provider.selectedCropId == null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingBody,
                              ).copyWith(top: AppSpacing.xs),
                              child: Text(
                                l10n.requiredField,
                                style: AppTextStyles.bodySmall(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (provider.selectedCropId != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.paddingBody,
                          ),
                          child: Column(
                            children: [
                              if (provider.status ==
                                  SowingDateState.loadingVarieties)
                                const Center(child: CircularProgressIndicator())
                              else
                                SearchableDropdownFieldWidget<int>(
                                  key: ValueKey(provider.selectedCropId),
                                  label: l10n.riskScoreSelectVarietyLabel,
                                  entries: provider.cropVarieties
                                      .map(
                                        (v) => DropdownMenuEntry(
                                          value: v.cropVarietyId,
                                          label: v.name,
                                        ),
                                      )
                                      .toList(),
                                  validator: (value) =>
                                      value == null ? l10n.requiredField : null,
                                  onSelected: (varietyId) =>
                                      provider.selectVariety(varietyId),
                                  initialValue: provider.selectedVarietyId,
                                ),
                            ],
                          ),
                        ),
                      const SizedBox(height: AppSpacing.xl),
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
