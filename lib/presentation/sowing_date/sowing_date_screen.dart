import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/enums/sowing_date_priority_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/dropdown_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/interest/interest_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/date_range_calendar_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/empty_farms_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_slider_selector_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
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
  bool _showCropError = false;

  int? _lastFarmIdLoaded;

  @override
  void initState() {
    super.initState();

    provider = locator<SowingDateProvider>();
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

    if (provider.status == SowingDateStateEnum.error) {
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

    await provider.fetchInitialData();
  }

  Color _getPriorityColor(SowingDatePriorityEnum priority) {
    switch (priority) {
      case SowingDatePriorityEnum.firstPriority:
      case SowingDatePriorityEnum.secondPriority:
      case SowingDatePriorityEnum.thirdPriority:
        return AppColors.success;
      case SowingDatePriorityEnum.priority4:
      case SowingDatePriorityEnum.priority5:
        return AppColors.orange;
      case SowingDatePriorityEnum.noRain:
      case SowingDatePriorityEnum.noResultsFound:
        return AppColors.error;
    }
  }

  String _getPriorityIcon(SowingDatePriorityEnum priority) {
    switch (priority) {
      case SowingDatePriorityEnum.firstPriority:
      case SowingDatePriorityEnum.secondPriority:
      case SowingDatePriorityEnum.thirdPriority:
        return AppIcons.forecast;
      default:
        return AppIcons.alert;
    }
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
        builder: (_) => InterestScreen(
          flow: InterestFlow.sowingDate,
          initialTab: InterestTab.crops,
          farmId: provider.selectedFarmId,
          showOnlyCrops: true,
        ),
      ),
    );

    if (updated == true) {
      await provider.linkNewCropsToFarm();
    }
  }

  Future<void> _validateSelection() async {
    setState(() {
      _showCropError = provider.selectedCropId == null;
    });

    final isFormValid = _formKey.currentState?.validate() ?? false;

    if (_showCropError || !isFormValid) {
      return;
    }

    final notif = locator<NotificationService>();
    await notif.showLoading();
    try {
      await provider.getSowingDates();
    } finally {
      notif.hideLoading();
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
              onPressed: _validateSelection,
              child: Text(l10n.sowingDateConsultButton),
            ),
          );
        },
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: farmProvider,
            builder: (_, __) {
              if (farmProvider.farms.isEmpty) {
                return EmptyFarmsWidget(
                  title: l10n.sowingCalendarEmptyFarmsTitle,
                  description: l10n.sowingCalendarEmptyFarmsDescription,
                  onAction: _goToFarmScreen,
                );
              }

              final selectedFarm = farmProvider.selectedFarm;
              if (selectedFarm == null) {
                return const SizedBox(height: AppSpacing.sm);
              }
              return FarmSliderSelectorWidget(
                onSelected: (farmId) {
                  _lastFarmIdLoaded = farmId;
                  provider.setFarmId(farmId);
                },
              );
            },
          ),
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
                    children: [
                      CropSectionHeader(
                        title: l10n.sowingDateCropsTitle,
                        count: provider.farmCrops.length,
                        actionText: l10n.sowingDateAddCrop,
                        onAction: _onAddCropPressed,
                      ),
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
                        onTap: (item) {
                          provider.selectCrop(item.id!);
                          setState(() {
                            _showCropError = false;
                          });
                        },
                      ),
                      if (_showCropError && provider.selectedCropId == null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Text(
                            l10n.requiredField,
                            style: AppTextStyles.bodySmall(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      if (provider.selectedCropId != null) ...[
                        if (provider.status ==
                            SowingDateStateEnum.loadingVarieties)
                          const Center(child: CircularProgressIndicator())
                        else
                          DropdownFieldWidget<int>(
                            key: ValueKey(provider.selectedCropId),
                            labelText: l10n.riskScoreSelectVarietyLabel,
                            hintText: l10n.selectAnOption,
                            items: provider.cropVarieties
                                .map(
                                  (v) => DropdownMenuItem(
                                    value: v.cropVarietyId,
                                    child: Text(v.name),
                                  ),
                                )
                                .toList(),
                            validator: (value) =>
                                value == null ? l10n.requiredField : null,
                            onChanged: (varietyId) =>
                                provider.selectVariety(varietyId),
                            initialValue: provider.selectedVarietyId,
                          ),
                      ],
                      if (provider.selectedCropId != null &&
                          provider.selectedCropModel != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        FilledCardWidget(
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  provider.selectedCropModel!.name,
                                  style: AppTextStyles.bodyMediumBold(),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => LibraryCropScreen(
                                        cropId: provider.selectedCropId!,
                                      ),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 0,
                                  ),
                                  alignment: Alignment.centerRight,
                                  minimumSize: Size.zero,
                                ),
                                child: Text(
                                  l10n.learnMore,
                                  style: AppTextStyles.bodyMedium(
                                    color: AppColors.orange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (provider.message != null &&
                          provider.priority != null &&
                          provider.priority != SowingDatePriorityEnum.priority5 &&
                          provider.priority != SowingDatePriorityEnum.noRain &&
                          provider.priority !=
                              SowingDatePriorityEnum.noResultsFound) ...[
                        const SizedBox(height: AppSpacing.sm),
                        DateRangeCalendarWidget(
                          key: ValueKey(provider.dateRange?.start),
                          initialRange: provider.dateRange,
                          readOnly: true,
                          onRangeChanged: (range) => provider.setDateRange(range),
                        ),
                      ],
                      if (provider.message != null &&
                          provider.priority != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        FilledCardWidget(
                          fillColor: _getPriorityColor(provider.priority!)
                              .withValues(alpha: 0.1),
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                _getPriorityIcon(provider.priority!),
                                colorFilter: ColorFilter.mode(
                                  _getPriorityColor(provider.priority!),
                                  BlendMode.srcIn,
                                ),
                                height: 24,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  provider.message!,
                                  style: AppTextStyles.bodyMedium().copyWith(
                                    color:
                                        _getPriorityColor(provider.priority!),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.sowingDateNeedMoreInfo,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium(),
                        ),
                        Builder(
                          builder: (context) {
                            final phoneNumber =
                                dotenv.env['PROMOTER_PHONE_NUMBER'] ??
                                    '180-100-27337';
                            
                            return TextButton.icon(
                              onPressed: () async {
                                final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
                                String finalPhone = cleanPhone;
                                if (finalPhone.contains('+')) {
                                  final firstPlus = finalPhone.indexOf('+');
                                  if (firstPlus == 0) {
                                    finalPhone = '+${finalPhone.substring(1).replaceAll('+', '')}';
                                  } else {
                                    finalPhone = finalPhone.replaceAll('+', '');
                                  }
                                }

                                final uri = Uri.parse('tel:$finalPhone');
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                }
                              },
                              icon: const Icon(
                                Icons.headset_mic,
                                color: AppColors.orange,
                              ),
                              label: Text(
                                l10n.sowingDateContactPromoter(phoneNumber),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMedium(
                                  color: AppColors.orange,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                alignment: Alignment.center,
                              ),
                            );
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
