import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/location_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:v3_climatica_app/presentation/soil_descriptor/soil_descriptor_provider.dart';

class LocationSelectorListWidget extends StatelessWidget {
  final ValueChanged<int>? onSelected;

  const LocationSelectorListWidget({
    super.key,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final provider = locator<SoilDescriptorProvider>();

    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        final locations = provider.locations;

        if (locations.isEmpty) {
          final l10n = AppLocalizations.of(context)!;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                l10n.itemsNotFound,
                style: AppTextStyles.bodyMedium(),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: locations.map((location) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _LocationSelectorListItem(
                location: location,
                onTap: () => onSelected?.call(location.locationId),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _LocationSelectorListItem extends StatefulWidget {
  final LocationModel location;
  final VoidCallback onTap;

  const _LocationSelectorListItem({
    required this.location,
    required this.onTap,
  });

  @override
  State<_LocationSelectorListItem> createState() => _LocationSelectorListItemState();
}

class _LocationSelectorListItemState extends State<_LocationSelectorListItem> {
  final _departmentService = locator<DepartmentService>();
  final _measurementUnitService = locator<MeasurementUnitService>();

  DepartmentModel? _department;
  MeasurementUnitModel? _measurementUnit;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMetadata();
  }

  @override
  void didUpdateWidget(covariant _LocationSelectorListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location.locationId != widget.location.locationId) {
      _loadMetadata();
    }
  }

  Future<void> _loadMetadata() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _departmentService.getDepartmentById(widget.location.departmentId),
        _measurementUnitService.getMeasurementUnitById(widget.location.measurementUnitId),
      ]);

      if (mounted) {
        setState(() {
          _department = results[0] as DepartmentModel?;
          _measurementUnit = results[1] as MeasurementUnitModel?;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final location = widget.location;
    final unitName = _measurementUnit?.name ?? '';
    final coordinates =
        '${location.latitude.toStringAsFixed(5)} , ${location.longitude.toStringAsFixed(5)}';

    return GestureDetector(
      onTap: widget.onTap,
      child: FilledCardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              location.name,
              style: AppTextStyles.bodyMediumBold(),
            ),
            if (_department != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _department!.name,
                textAlign: TextAlign.start,
                style: AppTextStyles.bodyMedium(),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            _loading
                ? const LinearProgressIndicator(minHeight: 2)
                : Text(
                    '${l10n.soilDescriptorAreaLabel}: ${location.plantingArea} $unitName',
                    textAlign: TextAlign.start,
                    style: AppTextStyles.bodyMedium(),
                  ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${l10n.soilDescriptorLandTenureLabel}: ${l10n.soilDescriptorLandTenureOwnLabel}',
              textAlign: TextAlign.start,
              style: AppTextStyles.bodyMedium(),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${l10n.soilDescriptorCoordinatesLabel}: $coordinates',
              textAlign: TextAlign.start,
              style: AppTextStyles.bodyMedium(),
            ),
          ],
        ),
      ),
    );
  }
}
