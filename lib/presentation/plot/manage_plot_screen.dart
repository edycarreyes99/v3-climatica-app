import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/plot_measurement_unit_enum.dart';
import 'package:v3_climatica_app/core/enums/plot_tenure_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/plot/choose_plot_location_screen_provider.dart';
import 'package:uuid/uuid.dart';

class ManagePlotScreen extends StatefulWidget {
  final LatLng plotGeoposition;
  final bool navigateToMainScreenOnSave;

  const ManagePlotScreen({
    super.key,
    required this.plotGeoposition,
    this.navigateToMainScreenOnSave = false,
  });

  @override
  State<ManagePlotScreen> createState() => _ManagePlotScreenState();
}

class _ManagePlotScreenState extends State<ManagePlotScreen> {
  final _formKey = GlobalKey<FormState>();
  late final ChoosePlotLocationScreenProvider provider;
  static const double MAX_HECTARE_AREA = 5000.0;
  static const double MAX_BLOCK_AREA = 12355.0;
  final uuid = Uuid();
  late String plotUUID = '';

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _areaFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    provider = locator<ChoosePlotLocationScreenProvider>();

    provider.addListener(_providerListener);
    provider.setPlotAreaMaxLimit(provider.plotMeasurementUnit);

    plotUUID = uuid.v4();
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
      case ChoosePlotLocationScreenStateEnum.loading:
        notif.showLoading();
        break;

      case ChoosePlotLocationScreenStateEnum.loaded:
      case ChoosePlotLocationScreenStateEnum.validateError:
        notif.hideLoading();
        break;

      case ChoosePlotLocationScreenStateEnum.noInternet:
        notif.hideLoading();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notif.showValidationError(
            title: l10n.noInternet,
            message: l10n.noInternetMessage,
            button: l10n.accept,
          );
        });
        break;

      case ChoosePlotLocationScreenStateEnum.error:
        notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;

      default:
        break;
    }
  }

  Future<bool> _confirmExit() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirmNavigationTitle),
        content: Text(l10n.confirmNavigationMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.btnCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.exit),
          ),
        ],
      ),
    );

    return result == true;
  }

  void _resetFormFields() {
    provider.plotNameController.clear();
    provider.plotPlantingAreaController.clear();
    provider.plotMeasurementUnit = PlotMeasurementUnitEnum.hectare;
    provider.plotTenure = PlotTenureEnum.owned;
    provider.setPlotAreaMaxLimit(PlotMeasurementUnitEnum.hectare);
    return;
  }

  void _attemptSave(String savingText, String savedTitle, String savedMessage) {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      if (provider.plotNameController.text.isEmpty) {
        _nameFocusNode.requestFocus();
        return;
      }

      final areaValue = provider.plotPlantingAreaController.text;
      final area = double.tryParse(areaValue);
      final currentMaxArea =
          provider.plotMeasurementUnit == PlotMeasurementUnitEnum.hectare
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

    _savePlot(savingText, savedTitle, savedMessage);
  }

  void _savePlot(
    String savingText,
    String savedTitle,
    String savedMessage,
  ) async {
    try {
      final savedPlot = await provider.savePlot(plotUUID);

      if (savedPlot && mounted) {
        await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(savedTitle),
              content: Text(savedMessage),
              actions: [
                TextButton(
                  onPressed: () {
                    if (widget.navigateToMainScreenOnSave) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const MainScreen()),
                      );
                    }
                    Navigator.of(context).pop(false);
                  },
                  child: Text(AppLocalizations.of(context)!.close),
                ),
              ],
            );
          },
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
        provider.plotMeasurementUnit == PlotMeasurementUnitEnum.hectare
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
        title: Text(l10n.plotInfo, style: TextStyle(color: theme.primaryColor)),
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
                      labelText: l10n.choosePlotChooseNewPlotNameLabel,
                      controller: provider.plotNameController,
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
                            labelText: l10n.choosePlotNewPlotAreaLabel,
                            controller: provider.plotPlantingAreaController,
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
                          child: TabGroupWidget<PlotMeasurementUnitEnum>(
                            label: l10n.choosePlotUnitOfMeasurementLabel,
                            initialSelectedValue: provider.plotMeasurementUnit,
                            onSelectionChange: (value) {
                              provider.plotPlantingAreaController.clear();
                              provider.setPlotAreaMaxLimit(value);
                              setState(() {
                                provider.plotMeasurementUnit = value;
                              });
                            },
                            children: [
                              TabGroupButtonWidget<PlotMeasurementUnitEnum>(
                                label: l10n.choosePlotHectareTypeLabel,
                                value: PlotMeasurementUnitEnum.hectare,
                              ),
                              TabGroupButtonWidget<PlotMeasurementUnitEnum>(
                                label: l10n.choosePlotBlockTypeLabel,
                                value: PlotMeasurementUnitEnum.block,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TabGroupWidget<PlotTenureEnum>(
                      label: l10n.choosePlotLandTenure,
                      initialSelectedValue: provider.plotTenure,
                      onSelectionChange: (value) {
                        setState(() {
                          provider.plotTenure = value;
                        });
                      },
                      children: [
                        TabGroupButtonWidget<PlotTenureEnum>(
                          label: l10n.choosePlotLandTenureOwned,
                          value: PlotTenureEnum.owned,
                        ),
                        TabGroupButtonWidget<PlotTenureEnum>(
                          label: l10n.choosePlotLandTenureRented,
                          value: PlotTenureEnum.rented,
                        ),
                        TabGroupButtonWidget<PlotTenureEnum>(
                          label: l10n.choosePlotLandTenureBorrowed,
                          value: PlotTenureEnum.borrowed,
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
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                child: ElevatedButton(
                  onPressed: () => _attemptSave(
                    l10n.savingPlotText,
                    l10n.plotSavedTitle,
                    l10n.plotSavedMessage,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    l10n.choosePlotSavePlotButtonText,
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
