import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm/farm_provider.dart';
import 'package:v3_climatica_app/presentation/farm_production/farm_production_screen.dart';
import 'package:v3_climatica_app/presentation/location/location_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_chip_grid_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_chip_grid_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class FarmScreen extends StatefulWidget {
  /// null => crear
  /// !null => editar
  final int? farmId;

  /// true => no back / no salida (muestra modal en lugar de salir)
  final bool lockScreen;

  /// true => muestra modal al ENTRAR (para continuar sin guardar)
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

  late String farmUUID;

  bool _initialized = false;
  bool _loadingEditFarm = false;

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _areaFocusNode = FocusNode();

  final TextEditingController _locationController = TextEditingController();

  // snapshot para detectar cambios
  String _initialName = '';
  String _initialArea = '';
  int? _initialMeasurementUnit;
  int? _initialFarmTenure;
  LatLng? _initialLocation;

  bool _shownEntryModal = false;

  bool get isEditMode => widget.farmId != null;

  List<CropModel> _crops = [];
  List<LivestockModel> _livestock = [];
  List<PastureModel> _pastures = [];

  @override
  void initState() {
    super.initState();

    provider = locator<FarmProvider>();
    farmUUID = uuid.v4();

    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      await provider.fetchInitialData();
      _setDefaultSelections();

      // Si viene farmId => cargar datos para editar
      if (isEditMode) {
        _loadingEditFarm = true;
        setState(() {});
        await provider.loadFarmForEdit(widget.farmId!);
        _loadingEditFarm = false;
        if (!mounted) return;
        _syncLocationField();
      }

      _captureInitialState();
      if (mounted) setState(() {});

      if (widget.showContinueWithoutSavingModal &&
          !_shownEntryModal &&
          mounted) {
        _shownEntryModal = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _showSuccessModal(
            context,
            AppLocalizations.of(context)!,
            Theme.of(context),
            Theme.of(context).textTheme,
          );
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final l10n = AppLocalizations.of(context)!;
      provider.configureValidators(
        requiredFieldMessage: l10n.requiredField,
        invalidNumberMessage: l10n.requiredField,
      );
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _areaFocusNode.dispose();
    _locationController.dispose();
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _setDefaultSelections() {
    if (!mounted) return;

    if (provider.measurementUnits.isNotEmpty) {
      final exists =
          provider.measurementUnit != null &&
          provider.measurementUnits.any(
            (u) => u.measurementUnitId == provider.measurementUnit,
          );

      if (!exists) {
        provider.measurementUnit =
            provider.measurementUnits.first.measurementUnitId;
      }
    }

    if (provider.landTenures.isNotEmpty) {
      final exists =
          provider.farmTenure != null &&
          provider.landTenures.any(
            (t) => t.landTenureId == provider.farmTenure,
          );

      if (!exists) {
        provider.farmTenure = provider.landTenures.first.landTenureId;
      }
    }

    setState(() {});
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    switch (provider.status) {
      case FarmScreenStateEnum.loading:
        notif.showLoading();
        break;

      case FarmScreenStateEnum.validateError:
        notif.hideLoading();
        if (provider.farmNameValidator.error != null) {
          _nameFocusNode.requestFocus();
        } else if (provider.farmAreaValidator.error != null) {
          _areaFocusNode.requestFocus();
        }
        break;

      case FarmScreenStateEnum.noInternet:
        notif.hideLoading();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notif.showValidationError(
            title: l10n.noInternet,
            message: l10n.noInternetMessage,
            button: l10n.accept,
          );
        });
        break;

      case FarmScreenStateEnum.error:
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;

      case FarmScreenStateEnum.loaded:
      case FarmScreenStateEnum.loadingInitialData:
      case FarmScreenStateEnum.loadingLocation:
      case FarmScreenStateEnum.idle:
        break;
    }

    setState(() {});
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

    final a = provider.selectedLocation;
    final b = _initialLocation;
    if (a == null && b == null) return false;
    if (a == null || b == null) return true;
    if (a.latitude != b.latitude || a.longitude != b.longitude) return true;

    return false;
  }

  Future<bool> _confirmExitIfNeeded() async {
    if (widget.lockScreen) return false; // bloqueado => no sale
    if (!_isDirty()) return true;

    final l10n = AppLocalizations.of(context)!;
    final notif = locator<NotificationService>();

    final result = await notif.showConfirmDialog(
      title: l10n.confirm,
      message: l10n.confirmNavigationMessage,
      cancelText: l10n.btnCancel,
      confirmText: l10n.accept,
      onConfirm: () {},
    );

    return result == true;
  }

  void _resetFormFields() {
    provider.clearControllers();
    provider.selectedLocation = null;
    _locationController.clear();
    _setDefaultSelections();
    _captureInitialState();
  }

  void _syncLocationField() {
    final loc = provider.selectedLocation;
    if (loc == null) {
      _locationController.text = '';
      return;
    }
    _locationController.text =
        '${loc.latitude.toStringAsFixed(6)}, ${loc.longitude.toStringAsFixed(6)}';
  }

  Future<void> _pickLocation() async {
    final LatLng? result = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => LocationScreen(initialPoint: provider.selectedLocation),
      ),
    );

    if (!mounted || result == null) return;

    provider.selectedLocation = result;
    _syncLocationField();
    setState(() {});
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

    if (!mounted || result == null) return;

    setState(() {
      _crops = result.crops;
      _livestock = result.livestock;
      _pastures = result.pastures;
    });
  }

  Future<void> _saveFarm() async {
    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    try {
      final success = await provider.saveFarm(
        farmUUID,
        farmId: widget.farmId,
        updateOnboardingState: true,
      );

      if (!mounted) return;

      notif.hideLoading();
      if (!success) return;

      await Future.delayed(const Duration(milliseconds: 150));

      _captureInitialState();
      if (!mounted) return;

      if (widget.showContinueWithoutSavingModal) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const MainScreen()),
            (route) => false,
          );
        });
      } else {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      notif.hideLoading();
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }
  }

  void _handleBackBlocked() {
    _showSuccessModal(
      context,
      AppLocalizations.of(context)!,
      Theme.of(context),
      Theme.of(context).textTheme,
    );
  }

  void _showSuccessModal(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    TextTheme textTheme,
  ) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(AppSvg.successIllustration),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Text(
                  l10n.chooseFarmSuccessModalTitle,
                  style: theme.textTheme.titleLarge?.copyWith(fontSize: 25),
                ),
              ),
              Text(
                l10n.chooseFarmSuccessModalDescription,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    child: Text(l10n.chooseFarmSuccessModalAddFarmButtonText),
                  ),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();

                  final notif = locator<NotificationService>();
                  await notif.showLoading();

                  final success = await provider
                      .setToCompletedOnboardingState();

                  await notif.hideLoading();

                  if (success && mounted) {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const MainScreen()),
                        (route) => false,
                      );
                    });
                  } else if (mounted) {
                    notif.showSystemError(
                      l10n.unexpectedErrorOccurredTryAgainLater,
                    );
                  }
                },
                child: Text(
                  l10n.chooseFarmSuccessModalContinueWithoutFarmButtonText,
                  style: const TextStyle(
                    color: AppColors.orange,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = isEditMode ? "Edit Farm" : l10n.newFarmTitle;
    final theme = Theme.of(context);

    return AppPageWidget(
      showAppBar: false,
      customAppBar: AppBar(
        title: Text(title),
        backgroundColor: theme.scaffoldBackgroundColor,
        automaticallyImplyLeading: !widget.lockScreen,
        leading: widget.lockScreen
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _handleBackBlocked,
              )
            : null,
      ),
      padding: EdgeInsets.zero,
      scroll: false,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;

          if (widget.lockScreen) {
            _handleBackBlocked();
            return;
          }

          final leave = await _confirmExitIfNeeded();
          if (leave && mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.listViewHorizontalPadding,
                ),
                children: [
                  const SizedBox(height: AppSpacing.sm),

                  if (_loadingEditFarm) ...[
                    const SizedBox(height: 24),
                    const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: 24),
                  ],

                  TextFieldWidget(
                    fieldValidator: provider.farmNameValidator,
                    focusNode: _nameFocusNode,
                    hintText: l10n.chooseFarmChooseNewFarmNameHint,
                    labelText: l10n.chooseFarmChooseNewFarmNameLabel,
                    maxLength: 50,
                    showMaxString: false,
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
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.]'),
                            ),
                            TextInputFormatter.withFunction((
                              oldValue,
                              newValue,
                            ) {
                              final text = newValue.text;
                              if (text.isEmpty) return newValue;
                              if (RegExp(r'^\d*\.?\d{0,2}$').hasMatch(text)) {
                                return newValue;
                              }
                              return oldValue;
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (provider.measurementUnits.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 30,
                          ), // ajusta el valor a tu gusto
                          child: SizedBox(
                            width: 150,
                            child: DropdownButtonFormField<int>(
                              initialValue:
                                  provider.measurementUnit ??
                                  provider
                                      .measurementUnits
                                      .first
                                      .measurementUnitId,
                              decoration: InputDecoration(
                                labelText:
                                    l10n.chooseFarmUnitOfMeasurementLabel,
                                border: const OutlineInputBorder(),
                              ),
                              items: provider.measurementUnits
                                  .map(
                                    (u) => DropdownMenuItem<int>(
                                      value: u.measurementUnitId,
                                      child: Text(u.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  provider.measurementUnit = value;
                                });
                              },
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  if (provider.landTenures.isNotEmpty)
                    DropdownButtonFormField<int>(
                      initialValue:
                          provider.farmTenure ??
                          provider.landTenures.first.landTenureId,
                      decoration: const InputDecoration(
                        labelText: "tenure",
                        border: OutlineInputBorder(),
                      ),
                      items: provider.landTenures
                          .map(
                            (t) => DropdownMenuItem<int>(
                              value: t.landTenureId,
                              child: Text(t.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          provider.farmTenure = value;
                        });
                      },
                    ),

                  const SizedBox(height: AppSpacing.sm),

                  GestureDetector(
                    onTap: _pickLocation,
                    child: AbsorbPointer(
                      child: TextFormField(
                        controller: _locationController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: "ubicacion",
                          hintText: "ubicacion",
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.location_on_outlined),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  _buildProductionSection(l10n, theme),
                ],
              ),
            ),

            SafeArea(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.listViewHorizontalPadding,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveFarm,
                        child: Text(isEditMode ? l10n.save : l10n.save),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductionSection(AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),

        Text(
          l10n.farmScreenSelectCropLivestockPastureTitle,
          style: theme.textTheme.titleLarge,
        ),

        const SizedBox(height: 8),

        Text(
          l10n.farmScreenSelectCropLivestockPastureDescription,
          style: theme.textTheme.bodyMedium,
        ),

        const SizedBox(height: 12),

        TextButton.icon(
          onPressed: _openFarmProduction,
          icon: const Icon(Icons.add),
          label: Text(l10n.farmScreenAddAnotherElement),
        ),

        const SizedBox(height: 16),

        if (_crops.isNotEmpty)
          _buildGroup(
            title: l10n.farmScreenFarmProductionScreenCrops,
            items: _crops
                .map(
                  (e) => ItemChipGridModel(
                    id: e.cropId.toString(),
                    name: e.name,
                    imageUrl: e.iconUrl ,
                    typeId: 1,
                  ),
                )
                .toList(),
          ),

        if (_livestock.isNotEmpty)
          _buildGroup(
            title: l10n.farmScreenFarmProductionScreenCattleBreed,
            items: _livestock
                .map(
                  (e) => ItemChipGridModel(
                    id: e.livestockId.toString(),
                    name: e.name,
                    imageUrl: e.iconUrl ?? '',
                    typeId: 2,
                  ),
                )
                .toList(),
          ),

        if (_pastures.isNotEmpty)
          _buildGroup(
            title: l10n.farmScreenFarmProductionScreenPasture,
            items: _pastures
                .map(
                  (e) => ItemChipGridModel(
                    id: e.pastureId.toString(),
                    name: e.name,
                    imageUrl: e.iconUrl ?? '',
                    typeId: 3,
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildGroup({
    required String title,
    required List<ItemChipGridModel> items,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          ListChipGridWidget(
            items: items,
            showClose: true,
            onRemove: (item) {
              setState(() {
                if (item.typeId == 1) {
                  _crops.removeWhere((e) => e.cropId.toString() == item.id);
                } else if (item.typeId == 2) {
                  _livestock.removeWhere(
                    (e) => e.livestockId.toString() == item.id,
                  );
                } else if (item.typeId == 3) {
                  _pastures.removeWhere(
                    (e) => e.pastureId.toString() == item.id,
                  );
                }
              });
            },
          ),
        ],
      ),
    );
  }
}
