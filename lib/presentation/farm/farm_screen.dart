import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/domain/models/land_tenure_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:uuid/uuid.dart';
import 'package:v3_climatica_app/presentation/farm/farm_provider.dart';
import 'package:v3_climatica_app/presentation/location/location_screen.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class FarmScreen extends StatefulWidget {
  final bool showModal;

  const FarmScreen({super.key, this.showModal = false});

  @override
  State<FarmScreen> createState() => _FarmScreenState();
}

class _FarmScreenState extends State<FarmScreen> {
  late final FarmProvider provider;
  final uuid = Uuid();
  late String farmUUID = '';
  bool _initialized = false;

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _areaFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    provider = locator<FarmProvider>();
    //provider.selectedLocation = widget.farmGeoposition;
    farmUUID = uuid.v4();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        await provider.fetchInitialData();
        _setDefaultSelections();
      }
    });

    provider.addListener(_providerListener);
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

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _areaFocusNode.dispose();
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;
    final status = provider.status;

    setState(() {});

    switch (status) {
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

      case FarmScreenStateEnum.loaded:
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

      default:
        break;
    }
  }

  Future<bool> _confirmExit() async {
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
    _setDefaultSelections();
  }

  void _saveFarm(
    String savingText,
    String savedTitle,
    String savedMessage,
  ) async {
    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;
    try {
      final savedFarm = await provider.saveFarm(farmUUID);

      if (savedFarm && mounted) {
        notif.hideLoading();

        await Future.delayed(const Duration(milliseconds: 150));

        await notif.showConfirmDialog(
          title: savedTitle,
          message: savedMessage,
          confirmText: l10n.accept,
          onConfirm: () {},
          showCancelButton: false,
        );

        _resetFormFields();

        if (!mounted) return;

        /*if (widget.navigateToMainScreenOnSave) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const MainScreen()),
                (_) => false,
          );
        } else {*/
        Navigator.of(context).pop(true);
        /*}*/
      } else if (mounted) {
        notif.hideLoading();
      }
    } catch (error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }
  }

  Future<void> _pickLocation() async {
    final LatLng? result = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => const LocationScreen(showSuccessModal: false),
      ),
    );

    if (!mounted || result == null) return;

    print('Location picked: ${result.latitude}, ${result.longitude}');
    /*setState(() {
      _selectedLocation = result;
      _locationController.text =
          '${result.latitude.toStringAsFixed(6)}, ${result.longitude.toStringAsFixed(6)}';
    });*/

    // Si tu FarmProvider tiene selectedLocation, descomentá esto:
    // provider.selectedLocation = result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.newFarmTitle,
      padding: EdgeInsets.zero,
      scroll: false,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (!didPop) {
            final leave = await _confirmExit();
            if (leave) {
              _resetFormFields();
              if (context.mounted) Navigator.of(context).pop();
            }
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
                              if (RegExp(
                                r'^\d{0,6}(\.\d{0,2})?$',
                              ).hasMatch(text)) {
                                return newValue;
                              }
                              return oldValue;
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxs * 2),
                      if (provider.measurementUnits.isNotEmpty)
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue:
                                provider.measurementUnit ??
                                provider
                                    .measurementUnits
                                    .first
                                    .measurementUnitId,
                            decoration: InputDecoration(
                              labelText: l10n.chooseFarmUnitOfMeasurementLabel,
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
                              provider.farmAreaValidator.controller.clear();
                              setState(() {
                                provider.measurementUnit = value;
                              });
                            },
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
                      decoration: InputDecoration(
                        labelText: l10n.chooseFarmLandTenure,
                        border: const OutlineInputBorder(),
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
                        //controller: _locationController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación',
                          hintText: 'Seleccionar ubicación',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.location_on_outlined),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
            SafeArea(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(
                  AppSpacing.listViewHorizontalPadding,
                ),
                child: ElevatedButton(
                  onPressed: () => _saveFarm(
                    l10n.saving,
                    l10n.notification,
                    l10n.recordSavedSuccessfully,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    l10n.save,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
