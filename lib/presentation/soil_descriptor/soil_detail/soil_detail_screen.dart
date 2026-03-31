import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/presentation/soil_descriptor/soil_detail/soil_detail_provider.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SoilDetailScreen extends StatefulWidget {
  final int farmId;

  const SoilDetailScreen({super.key, required this.farmId});

  @override
  State<SoilDetailScreen> createState() => _SoilDetailScreenState();
}

class _SoilDetailScreenState extends State<SoilDetailScreen> {
  late final SoilDetailProvider provider;
  late final FarmProvider _farmProvider;

  @override
  void initState() {
    super.initState();
    provider = locator<SoilDetailProvider>();
    _farmProvider = locator<FarmProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final farm = _farmProvider.farms.firstWhere((f) => f.farmId == widget.farmId);
      provider.fetchInitialData(farm.farmId, farm.measurementUnitId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.soilDescriptorScreenTitle,
      scroll: false,
      child: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.sm),
            children: [
              _buildContent(l10n),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(AppLocalizations l10n) {
    if (provider.status == SoilDetailStateEnum.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == SoilDetailStateEnum.error) {
      return Center(
        child: Text(
          l10n.unexpectedErrorOccurredTryAgainLater,
          style: AppTextStyles.bodyMedium(),
          textAlign: TextAlign.center,
        ),
      );
    }

    final farm = _farmProvider.farms.firstWhere((f) => f.farmId == widget.farmId);
    final cropsNames = provider.crops.map((c) => c.name).join(', ');
    final unitName = provider.measurementUnit?.name ?? '';
    final coordinates = '${farm.latitude.toStringAsFixed(5)} , ${farm.longitude.toStringAsFixed(5)}';

    return FilledCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(farm.name, style: AppTextStyles.bodyMediumBold()),
          if (farm.departmentName != null && farm.departmentName!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              farm.departmentName!,
              textAlign: TextAlign.start,
              style: AppTextStyles.bodyMedium(),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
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
    );
  }
}
