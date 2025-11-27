import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/enums/plot_measurement_unit_enum.dart';
import 'package:v3_climatica_app/core/enums/plot_tenure_enum.dart';
import 'package:v3_climatica_app/core/utils/snackbar.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/core/widgets/text_field_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/plot/choose_plot_location_screen_provider.dart';

class AddPlotScreen extends StatefulWidget {
  final LatLng plotGeoposition;

  const AddPlotScreen({super.key, required this.plotGeoposition});

  @override
  State<AddPlotScreen> createState() => _AddPlotScreenState();
}

class _AddPlotScreenState extends State<AddPlotScreen> {
  ChoosePlotLocationScreenProvider get provider =>
      locator<ChoosePlotLocationScreenProvider>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      children: [
        Align(
          alignment: Alignment.center,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 45,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        ClimaticaTextFieldWidget(
          labelText: l10n.choosePlotChooseNewPlotNameLabel,
          controller: provider.plotNameController,
        ),

        const SizedBox(height: 20),

        Row(
          spacing: 12,
          children: [
            Expanded(
              child: ClimaticaTextFieldWidget(
                labelText: l10n.choosePlotNewPlotAreaLabel,
                controller: provider.plotPlantingAreaController,
              ),
            ),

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
          initialSelectedValue: PlotTenureEnum.owned,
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
          onPressed: () {
            showSnackBar(context: context, message: "Saving plot");
          },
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
    );
  }
}
