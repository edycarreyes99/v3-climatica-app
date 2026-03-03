import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/formatters/decimal_text_input_formatter.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/core/widgets/segmented_button_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_production/farm_production_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_chip_grid_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_chip_grid_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

import 'farm_onboarding_provider.dart';

class FarmOnboardingScreen extends StatefulWidget {
  final bool lockScreen;

  const FarmOnboardingScreen({super.key, this.lockScreen = true});

  @override
  State<FarmOnboardingScreen> createState() => _FarmOnboardingScreenState();
}

class _FarmOnboardingScreenState extends State<FarmOnboardingScreen> {
  final provider = locator<FarmOnboardingProvider>();
  final notif = locator<NotificationService>();

  final uuid = const Uuid();
  late final String farmUUID;

  final MapController _mapController = MapController();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  late final TextEditingController _searchController;
  late final FocusNode _searchFocus;
  String query = '';

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _areaFocus = FocusNode();

  List<CropModel> _crops = [];
  List<LivestockModel> _livestock = [];
  List<PastureModel> _pastures = [];

  bool _initializedValidators = false;

  @override
  void initState() {
    super.initState();

    farmUUID = uuid.v4();
    _searchController = TextEditingController();
    _searchFocus = FocusNode();

    provider.clearAll();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      if (!_initializedValidators) {
        final l10n = AppLocalizations.of(context)!;
        provider.configureValidators(
          requiredFieldMessage: l10n.requiredField,
          invalidNumberMessage: l10n.requiredField,
        );
        _initializedValidators = true;
      }

      await provider.fetchInitialData();
      await _getUserLocationAndCenter();

      //set default values for crops, livestock and pastures to show in the production screen
      _crops = provider.crops;
      _livestock = provider.livestock;
      _pastures = provider.pastures;

      _sheetController.jumpTo(0.25);

      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _areaFocus.dispose();
    _searchController.dispose();
    _searchFocus.dispose();

    provider.removeListener(_providerListener);
    provider.dispose();
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    switch (provider.status) {
      case FarmOnboardingStateEnum.loading:
      case FarmOnboardingStateEnum.loadingInitialData:
        notif.showLoading();
        break;
      case FarmOnboardingStateEnum.loaded:
        notif.hideLoading();
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          _showSuccessModal();
        });
        break;
      case FarmOnboardingStateEnum.validateError:
        notif.hideLoading();

        _sheetController.animateTo(
          0.90,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
        if (provider.selectedLocation == null) {
          notif.showValidationError(
            title: notif.l10n.notification,
            message: notif.l10n.locationPleaseSelectALocationOnTheMap,
          );
        } else if (provider.farmNameValidator.error != null) {
          _nameFocus.requestFocus();
        } else if (provider.farmAreaValidator.error != null) {
          _areaFocus.requestFocus();
        }
        break;

      case FarmOnboardingStateEnum.noInternet:
        notif.hideLoading();
        notif.showValidationError(
          title: notif.l10n.notification,
          message: notif.l10n.noInternetMessage,
        );
        break;

      case FarmOnboardingStateEnum.error:
        notif.hideLoading();
        notif.showSystemError(notif.l10n.unexpectedErrorOccurredTryAgainLater);
        break;

      case FarmOnboardingStateEnum.success:
        notif.hideLoading();

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const MainScreen()),
            (_) => false,
          );
        });
        break;

      default:
        break;
    }

    if (mounted) setState(() {});
  }

  Future<void> _getUserLocationAndCenter() async {
    final l10n = AppLocalizations.of(context)!;

    try {
      final pos = await provider.getUserLocation();
      if (!mounted) return;

      if (pos != null) {
        _mapController.move(pos, 15.0);

        _sheetController.animateTo(
          0.35,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    } catch (_) {
      if (!mounted) return;
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }
  }

  void _selectDepartmentAndMove(LatLng target, department) {
    FocusScope.of(context).unfocus();
    _mapController.move(target, 10.0);
    provider.selectedDepartment = department;
  }

  void _onMapTap(LatLng point) {
    if (provider.isLoading) return;

    provider.selectedLocation = point;

    _sheetController.animateTo(
      0.90,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );

    setState(() {});
  }

  void _onSave() {
    FocusScope.of(context).unfocus();
    provider.saveFarm(farmUUID, updateOnboardingState: widget.lockScreen);
  }

  Future<void> _openFarmProduction() async {
    final result = await Navigator.of(context).push<FarmProductionResult>(
      MaterialPageRoute(
        builder: (_) => FarmProductionScreen(
          crops: _crops,
          livestock: _livestock,
          pastures: _pastures,
        ),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        _crops = result.crops;
        _livestock = result.livestock;
        _pastures = result.pastures;
      });

      provider.setFarmProductions(
        crops: result.crops,
        livestock: result.livestock,
        pastures: result.pastures,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: provider,
      builder: (_, __) {
        return AppPageWidget(
          scroll: false,
          padding: EdgeInsets.zero,
          showAppBar: true,
          onBackAction: () => {_showSuccessModal(isWarning: true)},
          appBarTitle: l10n.newFarmTitle,
          enableSearch: false,

          child: Stack(
            children: [
              Positioned.fill(
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: const LatLng(13.0, -85.0),
                    initialZoom: 6.0,
                    minZoom: 3.0,
                    maxZoom: 18.0,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                    onTap: (tapPosition, point) => _onMapTap(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.climatica',
                    ),
                    MarkerLayer(
                      markers: [
                        if (provider.currentLocation != null)
                          Marker(
                            point: provider.currentLocation!,
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.my_location,
                              color: theme.primaryColor,
                              size: 30,
                            ),
                          ),
                        if (provider.selectedLocation != null)
                          Marker(
                            point: provider.selectedLocation!,
                            width: 50,
                            height: 50,
                            alignment: Alignment.topCenter,
                            child: SvgPicture.asset(AppSvg.location),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2) SEARCH BAR FLOTANTE
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: SearchBarFloatingWidget(
                          hintText: l10n.searchDepartmentHintInputText,
                          controller: _searchController,
                          focusNode: _searchFocus,
                          showIconSearch: true,
                          showCloseButton: false,
                          onChanged: (value) {
                            provider.filterDepartments(value);
                          },
                          onClose: () {
                            _searchController.clear();
                            provider.filterDepartments('');
                            FocusScope.of(context).unfocus();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Chip
              Positioned(
                top: 50,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8, left: 16, right: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        if (!provider.isLoading &&
                            provider.filteredDepartments.isNotEmpty)
                          SizedBox(
                            height: 40,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: provider.filteredDepartments.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final department =
                                    provider.filteredDepartments[index];
                                return Material(
                                  color: Colors.white,
                                  elevation: 0,
                                  borderRadius: BorderRadius.circular(20),
                                  child: InkWell(
                                    onTap: () => _selectDepartmentAndMove(
                                      LatLng(
                                        department.latitude,
                                        department.longitude,
                                      ),
                                      department,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: theme.primaryColor.withAlpha(
                                            30,
                                          ),
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Center(
                                        child: Text(
                                          department.name,
                                          style: TextStyle(
                                            color: theme.primaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // FAB My locacion
              Positioned(
                right: 16,
                bottom: 12 + 54 + 16,
                child: FloatingActionButton(
                  heroTag: "btnLocation",
                  onPressed: provider.isLoading
                      ? null
                      : _getUserLocationAndCenter,
                  backgroundColor: Colors.white,
                  foregroundColor: theme.primaryColor,
                  child: const Icon(Icons.my_location),
                ),
              ),

              DraggableScrollableSheet(
                controller: _sheetController,
                initialChildSize: 0.25,
                minChildSize: 0.20,
                maxChildSize: 0.95,
                snap: true,
                snapSizes: const [0.20, 0.25, 0.55, 0.95],
                builder: (context, scrollController) {
                  return Material(
                    elevation: 12,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView(
                            controller: scrollController,
                            padding: const EdgeInsets.fromLTRB(
                              AppDimens.paddingBody,
                              0,
                              AppDimens.paddingBody,
                              120,
                            ),
                            children: [
                              const _SheetHandle(),
                              _buildLocationInfoHeader(l10n),
                              const SizedBox(height: AppSpacing.sm),

                              AnimatedOpacity(
                                duration: const Duration(milliseconds: 180),
                                opacity: 1,
                                child: IgnorePointer(
                                  ignoring: false,
                                  child: Form(
                                    key: provider.formKey,
                                    child: Column(
                                      children: [
                                        TextFieldWidget(
                                          fieldValidator:
                                              provider.farmNameValidator,
                                          focusNode: _nameFocus,
                                          hintText: l10n
                                              .chooseFarmChooseNewFarmNameHint,
                                          labelText: l10n
                                              .chooseFarmChooseNewFarmNameLabel,
                                          maxLength: 50,
                                        ),
                                        const SizedBox(height: AppSpacing.sm),

                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              flex: 2,
                                              child: TextFieldWidget(
                                                fieldValidator:
                                                    provider.farmAreaValidator,
                                                focusNode: _areaFocus,
                                                hintText: l10n
                                                    .chooseFarmNewFarmAreaHint,
                                                labelText: l10n
                                                    .chooseFarmNewFarmAreaLabel,
                                                keyboardType:
                                                    const TextInputType.numberWithOptions(
                                                      decimal: true,
                                                    ),
                                                inputFormatters: [
                                                  DecimalTextInputFormatter(
                                                    decimalRange: 2,
                                                    maxValue: 999999.99,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),

                                            if (provider
                                                .measurementUnits
                                                .isNotEmpty)
                                              Expanded(
                                                flex: 2,
                                                child: SegmentedButtonFieldWidget<int>(
                                                  labelText: l10n
                                                      .chooseFarmUnitOfMeasurementLabel,
                                                  initialValue:
                                                      provider.measurementUnit,
                                                  validator: provider
                                                      .measurementUnitValidator,
                                                  items: provider
                                                      .measurementUnits
                                                      .map(
                                                        (u) => DropdownMenuItem(
                                                          value: u
                                                              .measurementUnitId,
                                                          child: Text(u.name),
                                                        ),
                                                      )
                                                      .toList(),
                                                  onChanged: (val) => setState(
                                                    () =>
                                                        provider.measurementUnit =
                                                            val,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),

                                        const SizedBox(height: AppSpacing.sm),

                                        _buildProductionSection(l10n),

                                        const SizedBox(height: AppSpacing.sm),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SafeArea(
                          top: false,
                          child: Padding(
                            padding: AppDimens.footerPadding,
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _onSave,
                                child: Text(l10n.save),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              if (provider.isLoading)
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.black.withAlpha(80),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          l10n.gettingYourCurrentLocation,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLocationInfoHeader(AppLocalizations l10n) {
    final dep = provider.selectedDepartment; // asumo que tiene .name
    final loc = provider.selectedLocation;

    final hasDep = dep != null;
    final hasLoc = loc != null;

    final placeText = hasDep ? dep.name : l10n.searchDepartmentHintInputText;

    final coordsText = hasLoc
        ? '${loc.latitude.toStringAsFixed(5)}, ${loc.longitude.toStringAsFixed(5)}'
        : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingBody,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        border: Border.all(color: AppColors.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            l10n.farmScreenLocationAreYouInYourPlotTitle,
            style: AppTextStyles.bodyMediumBold(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),

          Text(
            placeText,
            style: AppTextStyles.bodyMedium(),
            textAlign: TextAlign.center,
          ),

          if (hasLoc) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 14,
                  color: AppColors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  coordsText,
                  style: AppTextStyles.bodyMedium()
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProductionSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.farmScreenSelectCropLivestockPastureTitle,
          style: AppTextStyles.bodyMediumBold(),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.farmScreenSelectCropLivestockPastureDescription,
          style: AppTextStyles.bodyMedium(),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          onPressed: _openFarmProduction,
          icon: const Icon(Icons.add),
          label: Text(l10n.farmScreenAddAnotherElement),
        ),
        if (_crops.isNotEmpty)
          _buildGroup(
            l10n.farmScreenFarmProductionScreenCrops,
            _crops,
            ItemHorizontalTypeEnum.crop.value,
          ),
        if (_livestock.isNotEmpty)
          _buildGroup(
            l10n.farmScreenFarmProductionScreenCattleBreed,
            _livestock,
            ItemHorizontalTypeEnum.livestock.value,
          ),
        if (_pastures.isNotEmpty)
          _buildGroup(
            l10n.farmScreenFarmProductionScreenPasture,
            _pastures,
            ItemHorizontalTypeEnum.pasture.value,
          ),
      ],
    );
  }

  void _showSuccessModal({bool isWarning = false}) {
    final l10n = AppLocalizations.of(context)!;
    final title = isWarning
        ? l10n.chooseFarmExitWarningTitle
        : l10n.chooseFarmSuccessModalTitle;
    final description = isWarning
        ? l10n.chooseFarmExitWarningDescription
        : l10n.chooseFarmSuccessModalDescription;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(AppSvg.successIllustration),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMediumBold(),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              description,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.chooseFarmSuccessModalAddFarmButtonText),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final success = await provider.setToCompletedOnboardingState();
                if (success && mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const MainScreen()),
                    (r) => false,
                  );
                }
              },
              child: Text(
                l10n.chooseFarmSuccessModalContinueWithoutFarmButtonText,
                style: AppTextStyles.bodyMedium(color: AppColors.orange)
                    .copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.orange,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroup(String title, List items, int typeId) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.paddingBody),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSpacing.xs),
          ListChipGridWidget(
            items: items.map((e) {
              final id =
                  (typeId == ItemHorizontalTypeEnum.crop.value
                          ? e.cropId
                          : typeId == ItemHorizontalTypeEnum.livestock.value
                          ? e.livestockId
                          : e.pastureId)
                      .toString();

              return ItemChipGridModel(
                id: id,
                name: e.name,
                imageUrl: e.iconUrl ?? '',
                typeId: typeId,
              );
            }).toList(),
            showClose: true,
            onRemove: (item) {
              setState(() {
                if (typeId == ItemHorizontalTypeEnum.crop.value) {
                  _crops.removeWhere((x) => x.cropId.toString() == item.id);
                } else if (typeId == ItemHorizontalTypeEnum.livestock.value) {
                  _livestock.removeWhere(
                    (x) => x.livestockId.toString() == item.id,
                  );
                } else {
                  _pastures.removeWhere(
                    (x) => x.pastureId.toString() == item.id,
                  );
                }
              });

              provider.removeProductionItem(typeId: typeId, id: item.id);
            },
          ),
        ],
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: Center(
        child: Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ),
    );
  }
}
