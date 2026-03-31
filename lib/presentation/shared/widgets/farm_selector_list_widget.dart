import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class FarmSelectorListWidget extends StatelessWidget {
  final ValueChanged<int>? onSelected;

  const FarmSelectorListWidget({
    super.key,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final farmProvider = locator<FarmProvider>();

    return AnimatedBuilder(
      animation: farmProvider,
      builder: (context, _) {
        final farms = farmProvider.farms;

        if (farms.isEmpty) {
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
          children: farms.map((farm) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _FarmSelectorListItem(
                farmId: farm.farmId,
                farm: farm,
                onTap: () => onSelected?.call(farm.farmId),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _FarmSelectorListItem extends StatefulWidget {
  final int farmId;
  final FarmModel farm;
  final VoidCallback onTap;

  const _FarmSelectorListItem({
    required this.farmId,
    required this.farm,
    required this.onTap,
  });

  @override
  State<_FarmSelectorListItem> createState() => _FarmSelectorListItemState();
}

class _FarmSelectorListItemState extends State<_FarmSelectorListItem> {
  final _cropService = locator<CropService>();
  final _measurementUnitService = locator<MeasurementUnitService>();

  List<CropModel>? _crops;
  MeasurementUnitModel? _measurementUnit;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMetadata();
  }

  @override
  void didUpdateWidget(covariant _FarmSelectorListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.farmId != widget.farmId) {
      _loadMetadata();
    }
  }

  Future<void> _loadMetadata() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _cropService.loadPlantedCropsByFarm(widget.farmId),
        _measurementUnitService.getMeasurementUnitById(widget.farm.measurementUnitId),
      ]);

      if (mounted) {
        setState(() {
          _crops = results[0] as List<CropModel>;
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
    final farm = widget.farm;
    
    final cropsNames = _crops?.map((c) => c.name).join(', ') ?? '';
    final unitName = _measurementUnit?.name ?? '';
    final coordinates = '${farm.latitude.toStringAsFixed(5)} , ${farm.longitude.toStringAsFixed(5)}';

    return GestureDetector(
      onTap: widget.onTap,
      child: FilledCardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              farm.name,
              style: AppTextStyles.bodyMediumBold(),
            ),
            if (farm.departmentName != null && farm.departmentName!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                farm.departmentName!,
                textAlign: TextAlign.start,
                style: AppTextStyles.bodyMedium(),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            _loading
                ? const LinearProgressIndicator(minHeight: 2)
                : Text(
                    '${l10n.soilDescriptorCropsLabel}: $cropsNames',
                    textAlign: TextAlign.start,
                    style: AppTextStyles.bodyMedium(),
                  ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${l10n.soilDescriptorAreaLabel}: ${farm.plantingArea} $unitName',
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
