import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/farm_measurement_unit_enum.dart';
import 'package:v3_climatica_app/core/enums/farm_tenure_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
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
  static const double MAX_HECTARE_AREA = 5000.0;
  static const double MAX_BLOCK_AREA = 12355.0;
  final uuid = Uuid();
  late String farmUUID = '';

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _areaFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    provider = locator<ChooseFarmLocationScreenProvider>();

    provider.addListener(_providerListener);
    provider.setFarmAreaMaxLimit(provider.farmMeasurementUnit);

    farmUUID = uuid.v4();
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

      case ChooseFarmLocationScreenStateEnum.loaded:
      case ChooseFarmLocationScreenStateEnum.validateError:
        notif.hideLoading();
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
    provider.farmMeasurementUnit = FarmMeasurementUnitEnum.hectare;
    provider.farmTenure = FarmTenureEnum.owned;
    provider.setFarmAreaMaxLimit(FarmMeasurementUnitEnum.hectare);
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
      final currentMaxArea =
          provider.farmMeasurementUnit == FarmMeasurementUnitEnum.hectare
          ? MAX_HECTARE_AREA
          : MAX_BLOCK_AREA;

      if (areaValue.isEmpty ||
          area == null ||
          area <= 0 ||
          area > currentMaxArea) {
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
      final l10n = notif.l10n;

      if (savedFarm && mounted) {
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
      }
    } catch (error) {
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final currentMaxArea =
        provider.farmMeasurementUnit == FarmMeasurementUnitEnum.hectare
        ? MAX_HECTARE_AREA
        : MAX_BLOCK_AREA;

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
        title: Text(l10n.farmInfo, style: TextStyle(color: theme.primaryColor)),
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
                      validator: (value) => value == null || value.isEmpty
                          ? l10n.requiredField
                          : null,
                    ),
                    const SizedBox(height: 10),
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
                                RegExp(r'^\d*\.?\d{0,2}'),
                              ),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return l10n.requiredField;
                              }

                              final area = double.tryParse(value);
                              if (area == null || area <= 0) {
                                return l10n.requiredField;
                              }

                              if (area > currentMaxArea) {
                                return 'Max: $currentMaxArea';
                              }

                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TabGroupWidget<FarmMeasurementUnitEnum>(
                            label: l10n.chooseFarmUnitOfMeasurementLabel,
                            initialSelectedValue: provider.farmMeasurementUnit,
                            onSelectionChange: (value) {
                              provider.farmPlantingAreaController.clear();
                              provider.setFarmAreaMaxLimit(value);
                              setState(() {
                                provider.farmMeasurementUnit = value;
                              });
                            },
                            children: [
                              TabGroupButtonWidget<FarmMeasurementUnitEnum>(
                                label: l10n.chooseFarmHectareTypeLabel,
                                value: FarmMeasurementUnitEnum.hectare,
                              ),
                              TabGroupButtonWidget<FarmMeasurementUnitEnum>(
                                label: l10n.chooseFarmBlockTypeLabel,
                                value: FarmMeasurementUnitEnum.block,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TabGroupWidget<FarmTenureEnum>(
                      label: l10n.chooseFarmLandTenure,
                      initialSelectedValue: provider.farmTenure,
                      onSelectionChange: (value) {
                        setState(() {
                          provider.farmTenure = value;
                        });
                      },
                      children: [
                        TabGroupButtonWidget<FarmTenureEnum>(
                          label: l10n.chooseFarmLandTenureOwned,
                          value: FarmTenureEnum.owned,
                        ),
                        TabGroupButtonWidget<FarmTenureEnum>(
                          label: l10n.chooseFarmLandTenureRented,
                          value: FarmTenureEnum.rented,
                        ),
                        TabGroupButtonWidget<FarmTenureEnum>(
                          label: l10n.chooseFarmLandTenureBorrowed,
                          value: FarmTenureEnum.borrowed,
                        ),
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
                padding: const EdgeInsets.fromLTRB(15, 10, 15, 40),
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
