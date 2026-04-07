import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/map_type_enum.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/domain/services/soil_descriptor_location_service.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/presentation/soil_descriptor/soil_detail/soil_detail_provider.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:v3_climatica_app/core/utils/date_util.dart';

class SoilDetailScreen extends StatefulWidget {
  final int? farmId;
  final int? locationId;

  const SoilDetailScreen({super.key, this.farmId, this.locationId});

  @override
  State<SoilDetailScreen> createState() => _SoilDetailScreenState();
}

class _SoilDetailScreenState extends State<SoilDetailScreen> {
  late final SoilDetailProvider provider;
  late final FarmProvider _farmProvider;

  String? _name;
  double? _latitude;
  double? _longitude;
  bool _isFarm = false;

  @override
  void initState() {
    super.initState();
    provider = locator<SoilDetailProvider>();
    _farmProvider = locator<FarmProvider>();

    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.farmId != null) {
        final farm = _farmProvider.farms.firstWhere(
          (f) => f.farmId == widget.farmId,
        );
        setState(() {
          _name = farm.name;
          _latitude = farm.latitude;
          _longitude = farm.longitude;
          _isFarm = true;
        });
        await provider.fetchInitialData(farmId: widget.farmId);
      } else if (widget.locationId != null) {
        final locationService = locator<SoilDescriptorLocationService>();
        final location = await locationService.getById(widget.locationId!);
        if (location != null) {
          setState(() {
            _name = location.name;
            _latitude = location.latitude;
            _longitude = location.longitude;
            _isFarm = false;
          });
          await provider.fetchInitialData(locationId: widget.locationId);
        }
      }
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();

    switch (provider.status) {
      case SoilDetailStateEnum.processing:
        notif.showLoading();
        break;
      case SoilDetailStateEnum.loaded:
        notif.hideLoading();
        break;
      case SoilDetailStateEnum.success:
        notif.hideLoading();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(context).pop();
        });
        break;
      case SoilDetailStateEnum.error:
        notif.hideLoading();
        break;
      default:
        break;
    }
  }

  Future<void> _deleteLocationAction() async {
    if (widget.locationId == null) return;

    final l10n = AppLocalizations.of(context)!;
    final notif = locator<NotificationService>();

    final confirmed = await notif.showConfirmDialog(
      title: l10n.confirm,
      message: l10n.farmScreenConfirmDeleteFarmMessage,
      cancelText: l10n.btnCancel,
      confirmText: l10n.accept,
    );

    if (confirmed == true) {
      await provider.deleteLocation(widget.locationId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.soilDescriptorScreenTitle,
      scroll: false,
      padding: EdgeInsets.zero,
      appBarActions: [
        if (widget.locationId != null)
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _deleteLocationAction,
          ),
      ],
      child: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          if (provider.status == SoilDetailStateEnum.loading ||
              _latitude == null) {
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

          return ListView(
            children: [
              _buildMapPreview(),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                child: _buildFarmInfoCard(l10n),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (provider.soilResults.isEmpty) ...[
                Text(
                  l10n.itemsNotFound,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium(),
                ),
              ] else ...[
                _buildSoilDescriptorCards(l10n),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildMapPreview() {
    if (_latitude == null || _longitude == null) return const SizedBox();

    final center = LatLng(_latitude!, _longitude!);

    return SizedBox(
      height: 300,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: center,
          initialZoom: 11.0,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.none,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.climatica',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: center,
                width: 50,
                height: 50,
                alignment: Alignment.topCenter,
                child: SvgPicture.asset(AppSvg.location),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFarmInfoCard(AppLocalizations l10n) {
    if (_latitude == null || _longitude == null) return const SizedBox();

    final coordinates =
        '${_latitude!.toStringAsFixed(5)} , ${_longitude!.toStringAsFixed(5)}';

    return FilledCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: _isFarm
                      ? '${l10n.forecastScreenNameFarm}: '
                      : '${l10n.soilDescriptorLocationLabel}: ',
                  style: AppTextStyles.bodyMediumBold(),
                ),
                TextSpan(text: _name ?? '', style: AppTextStyles.bodyMedium()),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.soilDescriptorCoordinatesLabel}: ',
                  style: AppTextStyles.bodyMediumBold(),
                ),
                TextSpan(text: coordinates, style: AppTextStyles.bodyMedium()),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.soilDescriptorConsultationDateLabel}: ',
                  style: AppTextStyles.bodyMediumBold(),
                ),
                TextSpan(
                  text: DateUtil.formatDate(DateTime.now()),
                  style: AppTextStyles.bodyMedium(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSoilDescriptorCards(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
      child: Column(
        children: [
          FilledCardWidget(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    provider.getMapTypeName(
                                      MapTypeEnum.depth,
                                      l10n,
                                    ),
                                    style: AppTextStyles.bodyMediumBold(),
                                  ),
                                  Text(
                                    provider.getMapTypeValueText(
                                      MapTypeEnum.depth.value,
                                      l10n,
                                    ),
                                    style: AppTextStyles.bodyMedium(),
                                  ),
                                ],
                              ),
                            ),
                  
                            Expanded(child: SvgPicture.asset(AppSvg.soilDepth)),
                          ],
                        ),
                      ),
                  
                      VerticalDivider(
                        color: AppColors.primary,
                        width: 1,
                      ),
                      const SizedBox(width: AppSpacing.md),
                  
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        provider.getMapTypeName(
                                          MapTypeEnum.drainage,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        provider.getMapTypeValueText(
                                          MapTypeEnum.drainage.value,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                                              
                                  SizedBox(height: AppSpacing.sm),
                                              
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        provider.getMapTypeName(
                                          MapTypeEnum.erosion,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        provider.getMapTypeValueText(
                                          MapTypeEnum.erosion.value,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                
                            Expanded(child: SvgPicture.asset(AppSvg.erosion)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: AppSpacing.sm),

          FilledCardWidget(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        provider.getMapTypeName(
                                          MapTypeEnum.slope,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        '${provider.getMapTypeValueText(MapTypeEnum.slope.value, l10n)}%',
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                              
                                  SizedBox(height: AppSpacing.sm),
                              
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        provider.getMapTypeName(
                                          MapTypeEnum.stoniness,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        provider.getMapTypeValueText(
                                          MapTypeEnum.stoniness.value,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                  
                            Expanded(child: SvgPicture.asset(AppSvg.slope)),
                          ],
                        ),
                      ),
                  
                      VerticalDivider(
                        color: AppColors.primary,
                        width: 1,
                      ),
                      const SizedBox(width: AppSpacing.md),
                  
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        provider.getMapTypeName(
                                          MapTypeEnum.soilTexture,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        provider.getMapTypeValueText(
                                          MapTypeEnum.soilTexture.value,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                              
                                  SizedBox(height: AppSpacing.sm),
                              
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        provider.getMapTypeName(
                                          MapTypeEnum.agriculturalVocation,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        provider.getMapTypeValueText(
                                          MapTypeEnum.agriculturalVocation.value,
                                          l10n,
                                        ),
                                        style: AppTextStyles.bodyMedium(),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                
                            Expanded(child: SvgPicture.asset(AppSvg.texture)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
