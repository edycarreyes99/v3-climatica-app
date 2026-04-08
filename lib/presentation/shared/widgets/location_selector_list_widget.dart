import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/providers/location_provider.dart';
import 'package:v3_climatica_app/domain/models/location_selector_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LocationSelectorListWidget extends StatelessWidget {
  final ValueChanged<int>? onSelected;

  const LocationSelectorListWidget({
    super.key,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final locationProvider = locator<LocationProvider>();

    return AnimatedBuilder(
      animation: locationProvider,
      builder: (context, _) {
        final locations = locationProvider.locations;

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

class _LocationSelectorListItem extends StatelessWidget {
  final LocationSelectorModel location;
  final VoidCallback onTap;

  const _LocationSelectorListItem({
    required this.location,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unitName = location.measurementUnitName ?? '';
    final coordinates =
        '${location.latitude.toStringAsFixed(5)} , ${location.longitude.toStringAsFixed(5)}';

    return GestureDetector(
      onTap: onTap,
      child: FilledCardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              location.name,
              style: AppTextStyles.bodyMediumBold(),
            ),
            if (location.departmentName != null && location.departmentName!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                location.departmentName!,
                textAlign: TextAlign.start,
                style: AppTextStyles.bodyMedium(),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            Text(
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
