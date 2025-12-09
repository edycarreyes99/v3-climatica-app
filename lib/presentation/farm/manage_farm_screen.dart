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
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/farm/choose_farm_location_screen_provider.dart';
import 'package:uuid/uuid.dart';

class ManageFarmScreen extends StatefulWidget {
  final LatLng farmGeoposition;
  final bool navigateToMainScreenOnSave;

  const ManageFarmScreen({
    super.key,
    required this.farmGeoposition,
    this.navigateToMainScreenOnSave = false,
  });

  @override
  State<ManageFarmScreen> createState() => _ManageFarmScreenState();
}

class _ManageFarmScreenState extends State<ManageFarmScreen> {
  final _formKey = GlobalKey<FormState>();
  late final ChooseFarmLocationScreenProvider provider;

  final uuid = Uuid();
  late String farmUUID = '';

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _areaFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    provider = locator<ChooseFarmLocationScreenProvider>();

    provider.addListener(_providerListener);

    farmUUID = uuid.v4();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        await provider.fetchInitialData();

        if (provider.measurementUnits.isNotEmpty) {
          final exists =
              provider.measurementUnit != null &&
              provider.measurementUnits.any(
                (u) => u.measurementUnitId == provider.measurementUnit,
              );

          if (!exists) {
            provider.measurementUnit =
                provider.measurementUnits.first.measurementUnitId;
            provider.setFarmAreaMaxLimit(provider.measurementUnits.first);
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

        if (mounted) setState(() {});
      }
    });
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

    switch (status) {
      case ChooseFarmLocationScreenStateEnum.loading:
        notif.showLoading();
        break;

      case ChooseFarmLocationScreenStateEnum.validateError:
        notif.hideLoading();
        break;

      case ChooseFarmLocationScreenStateEnum.loaded:
        break;

      case ChooseFarmLocationScreenStateEnum.noInternet:
        notif.hideLoading();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notif.showValidationError(
            title: l10n.noInternet,
            message: l10n.noInternetMessage,
            button: l10n.accept,
          );
        });
        break;

      case ChooseFarmLocationScreenStateEnum.error:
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
    provider.farmNameController.clear();
    provider.farmPlantingAreaController.clear();
    if (provider.measurementUnits.isNotEmpty) {
      provider.measurementUnit =
          provider.measurementUnits.first.measurementUnitId;
      provider.setFarmAreaMaxLimit(provider.measurementUnits.first);
    }
    if (provider.landTenures.isNotEmpty) {
      provider.farmTenure = provider.landTenures.first.landTenureId;
    }
    return;
  }

  void _attemptSave(String savingText, String savedTitle, String savedMessage) {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      if (provider.farmNameController.text.isEmpty) {
        _nameFocusNode.requestFocus();
        return;
      }

      final areaValue = provider.farmPlantingAreaController.text;
      final area = double.tryParse(areaValue);

      if (areaValue.isEmpty || area == null || area <= 0) {
        _areaFocusNode.requestFocus();
        return;
      }

      return;
    }

    _saveFarm(savingText, savedTitle, savedMessage);
  }

  void _saveFarm(
    String savingText,
    String savedTitle,
    String savedMessage,
  ) async {
    try {
      final savedFarm = await provider.saveFarm(farmUUID);
      final notif = locator<NotificationService>();
      final l10n = AppLocalizations.of(context)!;

      if (savedFarm && mounted) {
        notif.hideLoading();

        await Future.delayed(
          const Duration(milliseconds: 100),
        );

        await notif.showConfirmDialog(
          title: savedTitle,
          message: savedMessage,
          confirmText: l10n.accept,
          onConfirm: () {},
          showCancelButton: false,
        );

        _resetFormFields();

        if (!mounted) return;

        if (widget.navigateToMainScreenOnSave) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const MainScreen()),
            (_) => false,
          );
        } else {
          Navigator.of(context).pop(true);
        }
      } else if (mounted) {
        notif.hideLoading();
      }
    } catch (error) {
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: theme.primaryColor,
        centerTitle: true,
        iconTheme: IconThemeData(color: theme.primaryColor),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
        title: Text(l10n.newFarmTitle, style: TextStyle(color: theme.primaryColor)),
      ),
      body: PopScope(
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
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  children: [
                    const SizedBox(height: 20),
                    ClimaticaTextFieldWidget(
                      focusNode: _nameFocusNode,
                      hintText: l10n.chooseFarmChooseNewFarmNameHint,
                      labelText: l10n.chooseFarmChooseNewFarmNameLabel,
                      controller: provider.farmNameController,
                      maxLength: 50,
                      showMaxString: false,
                      validator: (value) => value == null || value.isEmpty
                          ? l10n.requiredField
                          : null,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClimaticaTextFieldWidget(
                            focusNode: _areaFocusNode,
                            hintText: l10n.chooseFarmNewFarmAreaHint,
                            labelText: l10n.chooseFarmNewFarmAreaLabel,
                            controller: provider.farmPlantingAreaController,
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
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return l10n.requiredField;
                              }

                              final area = double.tryParse(value);
                              if (area == null || area <= 0) {
                                return l10n.requiredField;
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (provider.measurementUnits.isNotEmpty)
                          Expanded(
                            child: TabGroupWidget<MeasurementUnitModel>(
                              key: ValueKey(
                                'mu_tab_${provider.measurementUnits.length}_${provider.measurementUnit}',
                              ),
                              label: l10n.chooseFarmUnitOfMeasurementLabel,
                              initialSelectedValue: provider.measurementUnits
                                  .firstWhere(
                                    (element) =>
                                        element.measurementUnitId ==
                                        provider.measurementUnit,
                                    orElse: () =>
                                        provider.measurementUnits.first,
                                  ),
                              onSelectionChange: (value) {
                                provider.farmPlantingAreaController.clear();
                                provider.setFarmAreaMaxLimit(value);
                                setState(() {
                                  provider.measurementUnit =
                                      value.measurementUnitId;
                                });
                              },
                              children: [
                                for (var measurementUnit
                                    in provider.measurementUnits) ...{
                                  TabGroupButtonWidget<MeasurementUnitModel>(
                                    label: measurementUnit.name,
                                    value: measurementUnit,
                                  ),
                                },
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (provider.landTenures.isNotEmpty)
                      TabGroupWidget<LandTenureModel>(
                        key: ValueKey(
                          'lt_tab_${provider.landTenures.length}_${provider.farmTenure}',
                        ),
                        label: l10n.chooseFarmLandTenure,
                        initialSelectedValue: provider.landTenures.firstWhere(
                          (element) =>
                              element.landTenureId == provider.farmTenure,
                          orElse: () => provider.landTenures.first,
                        ),
                        onSelectionChange: (value) {
                          setState(() {
                            provider.farmTenure = value.landTenureId;
                          });
                        },
                        children: [
                          for (var landTenure in provider.landTenures) ...{
                            TabGroupButtonWidget<LandTenureModel>(
                              label: landTenure.name,
                              value: landTenure,
                            ),
                          },
                        ],
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                child: ElevatedButton(
                  onPressed: () => _attemptSave(
                    l10n.savingFarmText,
                    l10n.farmSavedTitle,
                    l10n.farmSavedMessage,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    l10n.chooseFarmSaveFarmButtonText,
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
