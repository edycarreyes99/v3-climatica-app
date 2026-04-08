import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/enum/soil_descriptor_tab_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_selector_list_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/location_selector_list_widget.dart';
import 'package:v3_climatica_app/presentation/soil_descriptor/soil_descriptor_provider.dart';
import 'package:v3_climatica_app/presentation/soil_descriptor/soil_detail/soil_detail_provider.dart';
import 'package:v3_climatica_app/presentation/soil_descriptor/soil_detail/soil_detail_screen.dart';
import 'package:v3_climatica_app/presentation/location/location_screen.dart';
import 'package:v3_climatica_app/presentation/location/models/location_result_model.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:latlong2/latlong.dart';

class SoilDescriptorScreen extends StatefulWidget {
  const SoilDescriptorScreen({super.key});

  @override
  State<SoilDescriptorScreen> createState() => _SoilDescriptorScreenState();
}

class _SoilDescriptorScreenState extends State<SoilDescriptorScreen> {
  late final FarmProvider _farmProvider;
  late final SoilDescriptorProvider _provider;

  @override
  void initState() {
    super.initState();
    _farmProvider = locator<FarmProvider>();
    _provider = locator<SoilDescriptorProvider>();

    _provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.fetchInitialData();
    });
  }

  @override
  void dispose() {
    _provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    if (_provider.status == SoilDescriptorStateEnum.error) {
      final notif = locator<NotificationService>();
      final l10n = AppLocalizations.of(context)!;
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        final userType = UserTypeEnum.fromValue(_provider.userTypeId);

        if (userType == UserTypeEnum.advisorOrPromoter) {
          return _buildAdvisorOrPromoterView(l10n);
        }

        return _buildProducerView(l10n);
      },
    );
  }

  Widget _buildProducerView(AppLocalizations l10n) {
    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.soilDescriptorScreenTitle,
      scroll: false,
      footerHeight: AppDimens.footerHeight,
      footerPadding: AppDimens.footerPadding,
      footer: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () async {
            final result = await Navigator.push<bool?>(
              context,
              MaterialPageRoute(builder: (_) => const FarmFormScreen()),
            );

            if (result == true) {
              await _farmProvider.reloadFarms();
            }
          },
          child: Text(l10n.soilDescriptorAddFarmButton),
        ),
      ),
      child: AnimatedBuilder(
        animation: _farmProvider,
        builder: (context, _) {
          return ListView(
            children: [
              Text(
                l10n.soilDescriptorChooseFarmMessage,
                style: AppTextStyles.bodyMedium(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              FarmSelectorListWidget(
                onSelected: (farmId) async {
                  if (await _provider.checkInternetConnection(l10n)) {
                    if (!mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SoilDetailScreen(farmId: farmId),
                      ),
                    );
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAdvisorOrPromoterView(AppLocalizations l10n) {
    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.soilDescriptorScreenTitle,
      padding: EdgeInsets.zero,
      scroll: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingBody,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  Text(
                    l10n.soilDescriptorChooseFarmMessage,
                    style: AppTextStyles.bodyMedium(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!await _provider.checkInternetConnection(
                              l10n,
                            )) {
                              return;
                            }

                            final notif = locator<NotificationService>();
                            await notif.showLoading();
                            try {
                              final LatLng? position = await _provider
                                  .handleCurrentLocation();
                              notif.hideLoading();

                              if (mounted) {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) async {
                                  final result =
                                      await Navigator.push<
                                        LocationResultModel?
                                      >(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => LocationScreen(
                                            initialPoint: position,
                                          ),
                                        ),
                                      );

                                  if (result != null && mounted) {
                                    await notif.showLoading();
                                    final locationId = await _provider
                                        .handleLocationResult(result);

                                    if (locationId != null) {
                                      final soilDetailProvider =
                                          locator<SoilDetailProvider>();
                                      await soilDetailProvider.fetchInitialData(
                                        locationId: locationId,
                                      );
                                    }

                                    notif.hideLoading();

                                    if (locationId != null && mounted) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    SoilDetailScreen(
                                                      locationId: locationId,
                                                    ),
                                              ),
                                            );
                                          });
                                    }
                                  }
                                });
                              }
                            } catch (_) {
                              notif.hideLoading();
                              if (mounted) {
                                notif.showSystemError(
                                  l10n.unexpectedErrorOccurredTryAgainLater,
                                );
                              }
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            spacing: AppSpacing.xs,
                            children: [
                              Icon(Icons.location_on),
                              Text(l10n.soilDescriptorAdvisorCurrentLocation),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!await _provider.checkInternetConnection(
                              l10n,
                            )) {
                              return;
                            }

                            final notif = locator<NotificationService>();

                            final result =
                                await Navigator.push<LocationResultModel?>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LocationScreen(),
                                  ),
                                );

                            if (result != null && mounted) {
                              await notif.showLoading();
                              final locationId = await _provider
                                  .handleLocationResult(result);

                              if (locationId != null) {
                                final soilDetailProvider =
                                    locator<SoilDetailProvider>();
                                await soilDetailProvider.fetchInitialData(
                                  locationId: locationId,
                                );
                              }

                              notif.hideLoading();

                              if (locationId != null && mounted) {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SoilDetailScreen(
                                        locationId: locationId,
                                      ),
                                    ),
                                  );
                                });
                              }
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            spacing: AppSpacing.xs,
                            children: [
                              Icon(Icons.my_location),
                              Text(l10n.soilDescriptorAdvisorMarkOnMap),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.soilDescriptorAdvisorSelectLocation,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMediumBold(),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverTabGroupDelegate(
              height: 55,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingBody,
                ),
                child: TabGroupWidget<SoilDescriptorTabEnum>(
                  showLabel: false,
                  labelSpacing: 0,
                  initialSelectedValue: _provider.selectedTab,
                  onSelectionChange: (value) {
                    _provider.selectTab(value);
                  },
                  children: [
                    TabGroupButtonWidget<SoilDescriptorTabEnum>(
                      label: l10n.soilDescriptorTabLocations,
                      value: SoilDescriptorTabEnum.locations,
                    ),
                    TabGroupButtonWidget<SoilDescriptorTabEnum>(
                      label: l10n.soilDescriptorTabPlots,
                      value: SoilDescriptorTabEnum.plots,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingBody,
            ),
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.xs,
                  bottom: AppSpacing.sm,
                ),
                child: _buildAdvisorContent(l10n),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvisorContent(AppLocalizations l10n) {
    switch (_provider.selectedTab) {
      case SoilDescriptorTabEnum.locations:
        return LocationSelectorListWidget(
          onSelected: (locationId) async {
            if (await _provider.checkInternetConnection(l10n)) {
              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SoilDetailScreen(locationId: locationId),
                ),
              );
            }
          },
        );
      case SoilDescriptorTabEnum.plots:
        return FarmSelectorListWidget(
          onSelected: (farmId) async {
            if (await _provider.checkInternetConnection(l10n)) {
              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SoilDetailScreen(farmId: farmId),
                ),
              );
            }
          },
        );
    }
  }
}

class _SliverTabGroupDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _SliverTabGroupDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabGroupDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
  }
}
