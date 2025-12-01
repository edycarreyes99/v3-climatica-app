import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/plot_measurement_unit_enum.dart';
import 'package:v3_climatica_app/core/enums/plot_tenure_enum.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_screen.dart';
import 'package:v3_climatica_app/presentation/plot/choose_plot_location_screen_provider.dart';

class AddPlotScreen extends StatefulWidget {
  final LatLng plotGeoposition;
  final bool navigateToMainScreenOnSave;

  const AddPlotScreen({
    super.key,
    required this.plotGeoposition,
    this.navigateToMainScreenOnSave = false,
  });

  @override
  State<AddPlotScreen> createState() => _AddPlotScreenState();
}

class _AddPlotScreenState extends State<AddPlotScreen> {
  final _formKey = GlobalKey<FormState>();

  ChoosePlotLocationScreenProvider get provider =>
      locator<ChoosePlotLocationScreenProvider>();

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
    return;
  }

  void _savePlot(
    String savingText,
    String savedTitle,
    String savedMessage,
  ) async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    try {
      final savedPlot = await provider.savePlot();

      if (savedPlot) {
        await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(savedTitle),
              content: Text(savedMessage),
              actions: [
                TextButton(
                  onPressed: () {
                    if(widget.navigateToMainScreenOnSave) {
                      Navigator.of(
                        context,
                      ).pushReplacement(MaterialPageRoute(builder: (_) => MainScreen()));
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

        if (widget.navigateToMainScreenOnSave) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => MainScreen()),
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

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: theme.primaryColor,
        centerTitle: true,
        iconTheme: IconThemeData(color: theme.primaryColor),
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.notifications_none)),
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
              Navigator.of(context).pop();
            }
          }
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            children: [
              const SizedBox(height: 20),
              ClimaticaTextFieldWidget(
                labelText: l10n.choosePlotChooseNewPlotNameLabel,
                controller: provider.plotNameController,
                validator: (value) =>
                    value == null || value.isEmpty ? l10n.requiredField : null,
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClimaticaTextFieldWidget(
                      labelText: l10n.choosePlotNewPlotAreaLabel,
                      controller: provider.plotPlantingAreaController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*$'),
                        ),
                      ],
                      validator: (value) => value == null || value.isEmpty
                          ? l10n.requiredField
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TabGroupWidget<PlotMeasurementUnitEnum>(
                      label: l10n.choosePlotUnitOfMeasurementLabel,
                      initialSelectedValue: provider.plotMeasurementUnit,
                      onSelectionChange: (value) {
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
              ElevatedButton(
                onPressed: () => _savePlot(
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
            ],
          ),
        ),
      ),
    );
  }
}
