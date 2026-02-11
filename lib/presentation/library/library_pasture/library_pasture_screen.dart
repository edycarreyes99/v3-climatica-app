import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/library_pasture_section_enum.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_pasture/library_pasture_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/library_search/library_search_screen.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/outline_card_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/work_in_progress_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LibraryPastureScreen extends StatefulWidget {
  final int pastureId;

  const LibraryPastureScreen({super.key, required this.pastureId});

  @override
  State<LibraryPastureScreen> createState() => _LibraryPastureScreenState();
}

class _LibraryPastureScreenState extends State<LibraryPastureScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryPastureProvider provider;
  late final FavoriteProvider favoriteProvider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    provider = locator<LibraryPastureProvider>();
    favoriteProvider = locator<FavoriteProvider>();

    provider.addListener(_providerListener);

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      provider.pastureId = widget.pastureId;
      await provider.fetchInitialData();
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      _updateSearchConfiguration(l10n);

      setState(() {});
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);

    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();

    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    _updateSearchConfiguration(l10n);

    setState(() {});
  }

  void _updateSearchConfiguration(AppLocalizations l10n) {
    provider.selectedPastureSection = _tabController.index;
  }

  void _providerListener() async {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    setState(() {});

    switch (provider.status) {
      case LibraryPastureStateEnum.loaded:
        await notif.hideLoading();
        break;
      case LibraryPastureStateEnum.error:
        await notif.hideLoading();
        notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final appBarTitle =
        provider.status == LibraryPastureStateEnum.loadingInitialData
        ? ''
        : (provider.selectedPasture?.name ?? '');

    return AnimatedBuilder(
      animation: Listenable.merge([provider, favoriteProvider]),
      builder: (_, __) {
        return provider.status == LibraryPastureStateEnum.loadingInitialData
            ? const Center(child: CircularProgressIndicator())
            : AppPageWidget(
                appBarTitle: appBarTitle,
                padding: EdgeInsets.zero,
                appBarActions: [
                  IconButton(
                    icon: Icon(Icons.search),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LibrarySearchScreen(),
                      ),
                    ),
                  ),
                ],
                scroll: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.paddingBody,
                      ),
                      child: TabGroupWidget<int>(
                        showLabel: false,
                        labelSpacing: 0,
                        scrollable: true,

                        initialSelectedValue: _tabController.index,
                        onSelectionChange: (value) {
                          _tabController.animateTo(value);
                          setState(() {});
                        },
                        children: [
                          TabGroupButtonWidget<int>(
                            label: l10n.libraryPastureDescriptionTabLabel,
                            value: LibraryPastureSectionEnum.description.value,
                          ),
                          TabGroupButtonWidget<int>(
                            label: l10n.libraryPastureClimateTabLabel,
                            value: LibraryPastureSectionEnum.climate.value,
                          ),
                          TabGroupButtonWidget<int>(
                            label: l10n.libraryPastureManagementTabLabel,
                            value: LibraryPastureSectionEnum.manage.value,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          LibraryImageWidget(
                            items: provider.buildPastureImages(),
                            actionText: '',
                            isFavorite: favoriteProvider.isPastureFavorite(
                              provider.pastureId,
                            ),
                            onFavoriteTap: (_) async {
                              await favoriteProvider.toggleUserPastureFavorite(
                                provider.pastureId,
                              );
                            },
                          ),

                          const SizedBox(height: AppSpacing.xs),

                          Padding(
                            padding: const EdgeInsets.only(
                              left: AppDimens.paddingBody,
                              right: AppDimens.paddingBody,
                              bottom: AppDimens.paddingBody,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  provider.selectedPasture?.name ?? '',
                                  style: AppTextStyles.bodyMediumBold(),
                                ),
                                Text(
                                  '${l10n.libraryPastureClassificationLabel}: ${provider.pastureClassification?.name ?? ''}',
                                  style: AppTextStyles.bodyMedium(),
                                ),
                                Text(
                                  '${l10n.libraryPastureUseLabel}: ${provider.getPastureUses()}',
                                  style: AppTextStyles.bodyMedium(),
                                ),
                                Text(
                                  '${l10n.libraryPastureCycleLabel}: ${provider.pastureCycle?.name ?? ''}',
                                  style: AppTextStyles.bodyMedium(),
                                ),
                                Text(
                                  '${l10n.libraryPastureHarvestAgeLabel}: ${provider.selectedPasture?.minHarvestDay.toInt() ?? 0}-${provider.selectedPasture?.maxHarvestDay.toInt() ?? 0} ${l10n.libraryPastureHarvestAgeDaysLabel}',
                                  style: AppTextStyles.bodyMedium(),
                                ),
                              ],
                            ),
                          ),

                          const Divider(),
                          const SizedBox(height: AppSpacing.xs),

                          Padding(
                            padding: const EdgeInsets.only(
                              left: AppDimens.paddingBody,
                              right: AppDimens.paddingBody,
                              bottom: AppDimens.paddingBody,
                            ),
                            child: _buildLibraryPastureSection(l10n),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
      },
    );
  }

  Widget _buildLibraryPastureSection(AppLocalizations l10n) {
    if (provider.selectedPastureSection ==
        LibraryPastureSectionEnum.description.value) {
      return _buildLibraryPastureDescriptionSection(l10n);
    } else if (provider.selectedPastureSection ==
        LibraryPastureSectionEnum.climate.value) {
      return _buildLibraryPastureClimateSection(l10n);
    } else if (provider.selectedPastureSection ==
        LibraryPastureSectionEnum.manage.value) {
      return _buildLibraryPastureManageSection(l10n);
    } else {
      return WorkInProgressWidget(
        title: l10n.workInProgressTitle,
        description: l10n.workInProgressMessage,
      );
    }
  }

  Widget _buildLibraryPastureDescriptionSection(AppLocalizations l10n) {
    return Column(
      spacing: AppSpacing.sm,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: OutlinedCardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.xxs,
                    children: [
                      Text(
                        l10n.libraryPastureLoadCapacityLabel,
                        style: AppTextStyles.bodyLargeBold(),
                      ),
                      Row(
                        spacing: AppSpacing.xxs,
                        children: [
                          Expanded(
                            flex: 1,
                            child: SvgPicture.asset(AppSvg.female),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              '${l10n.libraryPastureLoadCapacityMeasurementUnitLabel}: ${provider.selectedPasture?.minYield.toInt() ?? 0}-${provider.selectedPasture?.maxYield.toInt() ?? 0}',
                              style: AppTextStyles.bodyMediumBold(),
                              overflow: TextOverflow.clip,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        l10n.libraryPastureLoadCapacityDescriptionText,
                        style: AppTextStyles.bodyMedium(),
                        overflow: TextOverflow.clip,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: OutlinedCardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        l10n.libraryPasturePerformanceLabel,
                        style: AppTextStyles.bodyLargeBold(),
                      ),
                      Row(
                        spacing: AppSpacing.xxs,
                        children: [
                          Expanded(
                            flex: 1,
                            child: CachedImageWidget(
                              path: AppSvg.efficiency,
                              height: AppDimens.iconSize,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              '${l10n.libraryPasturePerformanceMeasurementUnitLabel}: ${provider.selectedPasture?.minYield.toInt() ?? 0}-${provider.selectedPasture?.maxYield.toInt() ?? 0}',
                              style: AppTextStyles.bodyMediumBold(),
                              maxLines: 2,
                              overflow: TextOverflow.clip,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        l10n.libraryPasturePerformanceDescriptionText,
                        style: AppTextStyles.bodyMedium(),
                        overflow: TextOverflow.clip,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        OutlinedCardWidget(
          child: Column(
            children: [
              Row(
                spacing: AppSpacing.xs,
                children: [
                  CachedImageWidget(
                    path: AppIcons.pasture,
                    height: AppDimens.iconSize,
                  ),
                  Text(
                    l10n.libraryPastureNutritionLabel,
                    style: AppTextStyles.bodyLargeBold(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final nutrition = provider.pastureNutrition[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 0),
                    minVerticalPadding: 0,
                    minTileHeight: 0,
                    title: Text(
                      nutrition.description,
                      style: AppTextStyles.listMedium(),
                    ),
                    trailing: Text(
                      '${nutrition.min.toInt()}-${nutrition.max.toInt()}',
                      style: AppTextStyles.listMediumBold(),
                    ),
                  );
                },
                separatorBuilder: (context, index) => const Divider(),
                itemCount: provider.pastureNutrition.length,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLibraryPastureClimateSection(AppLocalizations l10n) {
    return Column(
      spacing: AppSpacing.sm,
      children: [
        IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedCardWidget(
                      padding: AppSpacing.sm,
                      child: Row(
                        children: [
                          SvgPicture.asset(AppSvg.temperature),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.libraryCropInfoTemperatureLabel,
                                  style: AppTextStyles.bodyMediumBold(),
                                ),
                                Text(
                                  'min ${provider.selectedPasture?.minTemp ?? 0} °C max ${provider.selectedPasture?.maxTemp ?? 0}°C',
                                  style: AppTextStyles.bodyMedium().copyWith(
                                    overflow: TextOverflow.clip,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedCardWidget(
                      padding: AppSpacing.md,
                      child: Row(
                        children: [
                          SvgPicture.asset(AppSvg.rain),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.libraryCropInfoClimateLabel,
                                  style: AppTextStyles.bodyMediumBold(),
                                ),
                                Text(
                                  '${provider.selectedPasture?.minPrecip ?? 0} - ${provider.selectedPasture?.maxPrecip ?? 0}mm',
                                  style: AppTextStyles.bodyMedium(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: OutlinedCardWidget(
                  child: Column(
                    children: [
                      Text(
                        l10n.libraryCropInfoRelativeHumidityLabel,
                        style: AppTextStyles.bodyMediumBold(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SvgPicture.asset(AppSvg.humidity, height: 50),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${provider.selectedPasture?.minRh ?? 0} - ${provider.selectedPasture?.maxRh ?? 0} %',
                        style: AppTextStyles.bodyMedium(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        OutlinedCardWidget(
          padding: AppSpacing.md,
          child: Row(
            children: [
              Transform.translate(
                offset: const Offset(-10, 0),
                child: SvgPicture.asset(AppSvg.elevation, width: 60),
              ),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.libraryCropInfoElevationLabel,
                      style: AppTextStyles.bodyMediumBold(),
                    ),
                    Text(
                      '${provider.selectedPasture?.minElev ?? 0} - ${provider.selectedPasture?.maxElev ?? 0} m.s.n.m.',
                      style: AppTextStyles.bodyMedium().copyWith(
                        overflow: TextOverflow.clip,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLibraryPastureManageSection(AppLocalizations l10n) {
    return Column(
      spacing: AppSpacing.sm,
      children: provider.pastureManageTypes.map((pMT) {
        final pastureManageFilteredList = provider.pastureManages
            .where(
              (pM) =>
                  pM.pastureId == provider.pastureId &&
                  pM.pastureTypeManageId == pMT.pastureTypeManageId,
            )
            .toList();

        return FilledCardWidget(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pMT.name, style: AppTextStyles.bodyLargeBold()),
              const SizedBox(height: AppSpacing.xs),
              ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: pastureManageFilteredList.length,
                itemBuilder: (context, index) {
                  final pastureManage = pastureManageFilteredList[index];
                  return ListTile(
                    minVerticalPadding: AppSpacing.xxs,
                    minLeadingWidth: 20,
                    titleAlignment: ListTileTitleAlignment.center,
                    horizontalTitleGap: 10,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    minTileHeight: AppSpacing.xxs,
                    leading: Text(
                      pastureManage.position.toString(),
                      textAlign: TextAlign.end,
                      style: AppTextStyles.bodyMedium(color: AppColors.orange),
                    ),
                    title: Text(
                      pastureManage.description,
                      style: AppTextStyles.bodyMedium(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
