import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/plot_measurement_unit_enum.dart';
import 'package:v3_climatica_app/core/enums/plot_tenure_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/plot/choose_plot_location_screen_provider.dart';

class AddPlotScreen extends StatefulWidget {
  final ScrollController scrollController;
  final DraggableScrollableController sheetController;

  const AddPlotScreen({
    super.key,
    required this.scrollController,
    required this.sheetController,
  });

  @override
  State<AddPlotScreen> createState() => _AddPlotScreenState();
}

class _AddPlotScreenState extends State<AddPlotScreen> {
  ChoosePlotLocationScreenProvider get provider =>
      locator<ChoosePlotLocationScreenProvider>();

  bool _showButtons = false;

  @override
  void initState() {
    super.initState();
    widget.sheetController.addListener(_onSheetChanged);
  }

  @override
  void dispose() {
    widget.sheetController.removeListener(_onSheetChanged);
    super.dispose();
  }

  void _onSheetChanged() {
    final currentSize = widget.sheetController.size;

    final shouldShow = currentSize > 0.75;

    if (shouldShow != _showButtons) {
      setState(() {
        _showButtons = shouldShow;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: _showButtons ? 80 : 0),
          child: ListView(
            controller: widget.scrollController,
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
              Text(
                l10n.choosePlotChooseNewPlotNameLabel,
                style: textTheme.titleMedium?.copyWith(
                  color: theme.primaryColor,
                ),
              ),
              const SizedBox(height: 6),
              _buildTextField(provider.plotNameController, theme),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.choosePlotNewPlotAreaLabel,
                          style: textTheme.titleMedium?.copyWith(
                            color: theme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildTextField(
                          provider.plotPlantingAreaController,
                          theme,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.choosePlotUnitOfMeasurementLabel,
                          style: textTheme.titleMedium?.copyWith(
                            color: theme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTabButton<PlotMeasurementUnitEnum>(
                                label: l10n.choosePlotHectareTypeLabel,
                                value: PlotMeasurementUnitEnum.hectare,
                                currentValue: provider.plotMeasurementUnit,
                                onChanged: (v) => setState(
                                  () => provider.plotMeasurementUnit = v,
                                ),
                                theme: theme,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildTabButton<PlotMeasurementUnitEnum>(
                                label: l10n.choosePlotBlockTypeLabel,
                                value: PlotMeasurementUnitEnum.block,
                                currentValue: provider.plotMeasurementUnit,
                                onChanged: (v) => setState(
                                  () => provider.plotMeasurementUnit = v,
                                ),
                                theme: theme,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                l10n.choosePlotLandTenure,
                style: textTheme.titleMedium?.copyWith(
                  color: theme.primaryColor,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _buildTabButton<PlotTenureEnum>(
                      label: l10n.choosePlotLandTenureOwned,
                      value: PlotTenureEnum.owned,
                      currentValue: provider.plotTenure,
                      onChanged: (v) => setState(() => provider.plotTenure = v),
                      theme: theme,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTabButton<PlotTenureEnum>(
                      label: l10n.choosePlotLandTenureRented,
                      value: PlotTenureEnum.rented,
                      currentValue: provider.plotTenure,
                      onChanged: (v) => setState(() => provider.plotTenure = v),
                      theme: theme,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTabButton<PlotTenureEnum>(
                      label: l10n.choosePlotLandTenureBorrowed,
                      value: PlotTenureEnum.borrowed,
                      currentValue: provider.plotTenure,
                      onChanged: (v) => setState(() => provider.plotTenure = v),
                      theme: theme,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (!_showButtons)
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      l10n.back,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.orange,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 40),
            ],
          ),
        ),

        if (_showButtons)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _showButtons ? 1.0 : 0.0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(color: theme.primaryColor, width: 2),
                    left: BorderSide(color: theme.primaryColor, width: 2),
                    right: BorderSide(color: theme.primaryColor, width: 2),
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          l10n.btnCancel,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: theme.textTheme.titleLarge?.fontSize,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          l10n.save,
                          style: TextStyle(
                            fontSize: theme.textTheme.titleLarge?.fontSize,
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, ThemeData theme) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: theme.primaryColor, width: 1),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: theme.primaryColor),
        ),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, color: Colors.grey),
                onPressed: () {
                  controller.clear();
                  setState(() {});
                },
              )
            : Padding(
                padding: const EdgeInsets.all(10),
                child: SvgPicture.asset(AppSvg.edit, color: theme.primaryColor),
              ),
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildTabButton<T extends Enum>({
    required String label,
    required T value,
    required T currentValue,
    required void Function(T) onChanged,
    required ThemeData theme,
  }) {
    final active = value == currentValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? theme.colorScheme.primary : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? theme.colorScheme.primary : theme.primaryColor,
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? theme.colorScheme.onPrimary : theme.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
