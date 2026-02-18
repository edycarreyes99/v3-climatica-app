import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/formatters/decimal_text_input_formatter.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/dropdown_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/location_field_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm/farm_provider.dart';
import 'package:v3_climatica_app/presentation/farm_production/farm_production_screen.dart';
import 'package:v3_climatica_app/presentation/location/location_screen.dart';
import 'package:v3_climatica_app/presentation/location/models/location_result_model.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_chip_grid_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_chip_grid_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class FarmScreen extends StatefulWidget {
  final int? farmId;
  final bool lockScreen;
  final bool showContinueWithoutSavingModal;

  const FarmScreen({
    super.key,
    this.farmId,
    this.lockScreen = false,
    this.showContinueWithoutSavingModal = false,
  });

  @override
  State<FarmScreen> createState() => _FarmScreenState();
}

class _FarmScreenState extends State<FarmScreen> {
  late final FarmProvider provider;

  final uuid = const Uuid();
  late final String farmUUID;

  bool _initialized = false;
  bool _shownEntryModal = false;

  bool get isEditMode => widget.farmId != null;

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _areaFocusNode = FocusNode();

  String _initialName = '';
  String _initialArea = '';
  int? _initialMeasurementUnit;
  int? _initialFarmTenure;
  LatLng? _initialLocation;

  List<CropModel> _crops = [];
  List<LivestockModel> _livestock = [];
  List<PastureModel> _pastures = [];

  @override
  void initState() {
    super.initState();

    provider = locator<FarmProvider>();
    farmUUID = uuid.v4();

    if (!isEditMode) {
      provider.clearControllers(clearProduction: true);
      provider.selectedLocation = null;
      provider.selectedDepartment = null;
      provider.measurementUnit = null;
      provider.farmTenure = null;

      _crops = [];
      _livestock = [];
      _pastures = [];
    }

    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      if (!_initialized) {
        final l10n = AppLocalizations.of(context)!;
        provider.configureValidators(
          requiredFieldMessage: l10n.requiredField,
          invalidNumberMessage: l10n.requiredField,
        );
        _initialized = true;
      }

      await provider.fetchInitialData();

      if (isEditMode) {
        await provider.loadFarmForEdit(widget.farmId!);

        _crops = List.from(provider.crops);
        _livestock = List.from(provider.livestock);
        _pastures = List.from(provider.pastures);
      } else {
        _setDefaultSelections();
      }

      _captureInitialState();

      if (widget.showContinueWithoutSavingModal && !_shownEntryModal) {
        _shownEntryModal = true;
        _showSuccessModal();
      }

      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _areaFocusNode.dispose();

    provider.removeListener(_providerListener);

    provider.dispose();

    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();

    switch (provider.status) {
      case FarmScreenStateEnum.loading:
      case FarmScreenStateEnum.loadingLocation:
      case FarmScreenStateEnum.loadingInitialData:
      case FarmScreenStateEnum.loadingEditFarm:
        notif.showLoading();
        break;

      case FarmScreenStateEnum.loaded:
        notif.hideLoading();
        break;

      case FarmScreenStateEnum.success:
        notif.hideLoading();

        provider.removeListener(_providerListener);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          if (widget.lockScreen) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MainScreen()),
              (_) => false,
            );
          } else {
            Navigator.of(context).pop<bool?>(provider.savedFarm);
          }
        });
        break;

      case FarmScreenStateEnum.validateError:
      case FarmScreenStateEnum.error:
      case FarmScreenStateEnum.noInternet:
        notif.hideLoading();
        if (provider.farmNameValidator.error != null) {
          _nameFocusNode.requestFocus();
        } else if (provider.farmAreaValidator.error != null) {
          _areaFocusNode.requestFocus();
        }
        break;

      default:
        break;
    }

    if (mounted) setState(() {});
  }

  void _captureInitialState() {
    _initialName = provider.farmNameValidator.controller.text;
    _initialArea = provider.farmAreaValidator.controller.text;
    _initialMeasurementUnit = provider.measurementUnit;
    _initialFarmTenure = provider.farmTenure;
    _initialLocation = provider.selectedLocation;
  }

  bool _isDirty() {
    if (provider.farmNameValidator.controller.text != _initialName) return true;
    if (provider.farmAreaValidator.controller.text != _initialArea) return true;
    if (provider.measurementUnit != _initialMeasurementUnit) return true;
    if (provider.farmTenure != _initialFarmTenure) return true;
    if (provider.selectedLocation?.latitude != _initialLocation?.latitude) {
      return true;
    }
    if (provider.selectedLocation?.longitude != _initialLocation?.longitude) {
      return true;
    }
    if (_crops.length != provider.crops.length) return true;
    if (_livestock.length != provider.livestock.length) return true;
    if (_pastures.length != provider.pastures.length) return true;

    return false;
  }

  void _handleBackAction() async {
    if (widget.lockScreen) {
      _showSuccessModal(isWarning: true);
      return;
    }

    if (!_isDirty()) {
      Navigator.of(context).pop();
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final notif = locator<NotificationService>();
    final result = await notif.showConfirmDialog(
      title: l10n.confirm,
      message: l10n.confirmNavigationMessage,
      cancelText: l10n.btnCancel,
      confirmText: l10n.accept,
    );

    if (result == true && mounted) Navigator.of(context).pop();
  }

  void _setDefaultSelections() {
    if (provider.measurementUnits.isNotEmpty &&
        provider.measurementUnit == null) {
      provider.measurementUnit =
          provider.measurementUnits.first.measurementUnitId;
    }
    if (provider.landTenures.isNotEmpty && provider.farmTenure == null) {
      provider.farmTenure = provider.landTenures.first.landTenureId;
    }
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

    return AppPageWidget(
      appBarTitle: isEditMode ? l10n.editFarmTitle : l10n.newFarmTitle,
      showBackButton: true,
      onBackAction: _handleBackAction,
      scroll: true,
      appBarActions: [
        if (isEditMode && !widget.lockScreen)
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _deleteFarmAction,
          ),
      ],
      footerHeight: AppDimens.footerHeight,
      footerPadding: AppDimens.footerPadding,
      footer: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => provider.saveFarm(
            farmUUID,
            farmId: widget.farmId,
            updateOnboardingState: widget.lockScreen,
          ),
          child: Text(l10n.save),
        ),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Form(
          key: provider.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFieldWidget(
                fieldValidator: provider.farmNameValidator,
                focusNode: _nameFocusNode,
                hintText: l10n.chooseFarmChooseNewFarmNameHint,
                labelText: l10n.chooseFarmChooseNewFarmNameLabel,
                maxLength: 50,
              ),

              const SizedBox(height: AppSpacing.sm),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFieldWidget(
                      fieldValidator: provider.farmAreaValidator,
                      focusNode: _areaFocusNode,
                      hintText: l10n.chooseFarmNewFarmAreaHint,
                      labelText: l10n.chooseFarmNewFarmAreaLabel,
                      keyboardType: const TextInputType.numberWithOptions(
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
                  const SizedBox(width: AppSpacing.sm),
                  if (provider.measurementUnits.isNotEmpty)
                    SizedBox(
                      width: 140,
                      child: DropdownFieldWidget<int>(
                        labelText: l10n.chooseFarmUnitOfMeasurementLabel,
                        initialValue: provider.measurementUnit,
                        items: provider.measurementUnits
                            .map(
                              (u) => DropdownMenuItem(
                                value: u.measurementUnitId,
                                child: Text(u.name),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => provider.measurementUnit = val),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              if (provider.landTenures.isNotEmpty)
                DropdownFieldWidget<int>(
                  labelText: l10n.farmScreenTenureLabel,
                  initialValue: provider.farmTenure,
                  items: provider.landTenures
                      .map(
                        (t) => DropdownMenuItem(
                          value: t.landTenureId,
                          child: Text(t.name),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => provider.farmTenure = val),
                ),

              const SizedBox(height: AppSpacing.sm),

              LocationFieldWidget(
                key: ValueKey(
                  '${widget.farmId ?? 'new'}-${provider.selectedLocation?.latitude ?? 'x'}-${provider.selectedLocation?.longitude ?? 'y'}',
                ),
                labelText: l10n.farmScreenlocation,
                hintText: l10n.farmScreenSelectlocation,
                value: provider.selectedLocation,
                validator: (v) => v == null ? l10n.requiredField : null,
                onPickLocation: () async {
                  FocusManager.instance.primaryFocus?.unfocus();

                  final result = await Navigator.push<LocationResultModel>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LocationScreen(
                        initialPoint: provider.selectedLocation,
                      ),
                    ),
                  );

                  if (result != null) {
                    provider.selectedDepartment = result.department;
                    return result.position;
                  }
                  return null;
                },
                onChanged: (pos) {
                  provider.selectedLocation = pos;
                  setState(() {});
                },
              ),

              const SizedBox(height: AppSpacing.sm),

              _buildProductionSection(l10n, theme),

              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductionSection(AppLocalizations l10n, ThemeData theme) {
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
                  _crops.removeWhere((e) => e.cropId.toString() == item.id);
                } else if (typeId == ItemHorizontalTypeEnum.livestock.value) {
                  _livestock.removeWhere(
                    (e) => e.livestockId.toString() == item.id,
                  );
                } else {
                  _pastures.removeWhere(
                    (e) => e.pastureId.toString() == item.id,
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

  Future<void> _deleteFarmAction() async {
    if (!isEditMode || widget.farmId == null) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await notif.showConfirmDialog(
      title: l10n.confirm,
      message: l10n.farmScreenConfirmDeleteFarmMessage,
      cancelText: l10n.btnCancel,
      confirmText: l10n.accept,
      onConfirm: () {},
    );

    if (confirmed == true) {
      await provider.deleteFarm(widget.farmId!);
    }
  }
}
