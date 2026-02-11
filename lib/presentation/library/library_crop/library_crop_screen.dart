import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/library_crop_info_section_enum.dart';
import 'package:v3_climatica_app/core/enums/stage_enum.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_disease_crop/library_disease_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_pest/library_pest_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/widgets/library_image_widget.dart';
import 'package:v3_climatica_app/presentation/library_search/library_search_screen.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/filled_card_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/library_card_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/library_grid_view_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/outline_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LibraryCropScreen extends StatefulWidget {
  final int cropId;

  const LibraryCropScreen({super.key, required this.cropId});

  @override
  State<LibraryCropScreen> createState() => _LibraryCropScreenState();
}

class _LibraryCropScreenState extends State<LibraryCropScreen>
    with SingleTickerProviderStateMixin {
  late final LibraryCropProvider provider;
  late final LibraryProvider libraryProvider;
  late final FavoriteProvider favoriteProvider;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    provider = locator<LibraryCropProvider>();
    libraryProvider = locator<LibraryProvider>();
    favoriteProvider = locator<FavoriteProvider>();

    provider.addListener(_providerListener);
    libraryProvider.addListener(_providerListener);

    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      provider.cropId = widget.cropId;
      await provider.fetchInitialData();
      if (!mounted) return;

      setState(() {});
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    libraryProvider.removeListener(_providerListener);
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == LibraryCropStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }

    setState(() {});
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (!mounted) return;

    if (_tabController.index ==
        LibraryCropInfoSectionEnum.goodPractices.value) {
      provider.selectedGoodPracticeStage = StageEnum.preSowing.value;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final appBarTitle = provider.status == LibraryCropStateEnum.loading
        ? ''
        : (provider.selectedCrop?.name ?? '');

    return AppPageWidget(
      padding: EdgeInsets.zero,
      scroll: false,
      appBarTitle: appBarTitle,
      appBarActions: [
        IconButton(
          icon: Icon(Icons.search),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LibrarySearchScreen()),
          ),
        ),
      ],
      child: PopScope(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            provider,
            libraryProvider,
            favoriteProvider,
          ]),
          builder: (_, __) {
            if (provider.status == LibraryCropStateEnum.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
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
                        label: l10n.libraryCropInfoCropTabLabel,
                        value: LibraryCropInfoSectionEnum.crop.value,
                      ),
                      TabGroupButtonWidget<int>(
                        label: l10n.libraryCropInfoPestsTabLabel,
                        value: LibraryCropInfoSectionEnum.pests.value,
                      ),
                      TabGroupButtonWidget<int>(
                        label: l10n.libraryCropInfoDiseasesTabLabel,
                        value: LibraryCropInfoSectionEnum.diseases.value,
                      ),
                      TabGroupButtonWidget<int>(
                        label: l10n.libraryCropInfoGoodPracticesTabLabel,
                        value: LibraryCropInfoSectionEnum.goodPractices.value,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.xxs),

                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            LibraryImageWidget(
                              items: provider.buildCropImages(),
                              actionText: '',
                              isFavorite: favoriteProvider.isCropFavorite(
                                provider.cropId,
                              ),
                              onFavoriteTap: (_) async {
                                await favoriteProvider.toggleUserCropFavorite(
                                  provider.cropId,
                                );
                              },
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppDimens.paddingBody,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 10,
                                      right: 20,
                                    ),
                                    child: CachedImageWidget(
                                      path:
                                          provider.selectedCrop?.iconUrl ?? '',
                                      height: 60,
                                      width: 60,
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          provider.selectedCrop?.name ?? '',
                                          style: AppTextStyles.bodyLargeBold(),
                                        ),
                                        Text(
                                          provider
                                                  .selectedCrop
                                                  ?.scientificallyName ??
                                              '',
                                          style: AppTextStyles.bodyMedium(),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        RichText(
                                          text: TextSpan(
                                            style: AppTextStyles.bodyMedium(),
                                            text:
                                                '${l10n.libraryCropInfoVarietiesLabel}: ',
                                            children: [
                                              TextSpan(
                                                text: provider
                                                    .getCropVarietiesNames(
                                                      provider
                                                          .selectedCrop
                                                          ?.cropId,
                                                    ),
                                                style:
                                                    AppTextStyles.bodyMedium(),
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
                            const SizedBox(height: AppSpacing.xs),
                            const Divider(),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                        ),
                      ),
                      _buildCurrentTabSliver(l10n, theme),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppDimens.paddingBody),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCurrentTabSliver(AppLocalizations l10n, ThemeData theme) {
    if (_tabController.index == LibraryCropInfoSectionEnum.crop.value) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingBody,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.libraryCropInfoClimateLabel,
                style: AppTextStyles.bodyLargeBold(),
              ),
              const SizedBox(height: AppSpacing.xs),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.libraryCropInfoTemperatureLabel,
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        'min ${provider.selectedCrop?.minTemp ?? 0} °C max ${provider.selectedCrop?.maxTemp ?? 0}°C',
                                        style: AppTextStyles.bodyMedium()
                                            .copyWith(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.libraryCropInfoClimateLabel,
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        '${provider.selectedCrop?.minPrecipitation ?? 0} - ${provider.selectedCrop?.maxPrecipitation ?? 0}mm',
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
                        padding: AppSpacing.md,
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
                              '${provider.selectedCrop?.minRh ?? 0} - ${provider.selectedCrop?.maxRh ?? 0} %',
                              style: AppTextStyles.bodyMedium(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.libraryCropInfoSoilLabel,
                style: AppTextStyles.bodyLargeBold(),
              ),
              const SizedBox(height: AppSpacing.xs),
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OutlinedCardWidget(
                            padding: AppSpacing.md,
                            child: Row(
                              children: [
                                SvgPicture.asset(AppSvg.slope),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.libraryCropInfoSlopeLabel,
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        '${provider.selectedCrop?.minSlope ?? 0} - ${provider.selectedCrop?.maxSlope ?? 0} %',
                                        style: AppTextStyles.bodyMedium()
                                            .copyWith(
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
                                Transform.translate(
                                  offset: const Offset(-10, 0),
                                  child: SvgPicture.asset(
                                    AppSvg.elevation,
                                    width: 60,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.libraryCropInfoElevationLabel,
                                        style: AppTextStyles.bodyMediumBold(),
                                      ),
                                      Text(
                                        '${provider.selectedCrop?.minElevation ?? 0} - ${provider.selectedCrop?.maxElevation ?? 0} m.s.n.m.',
                                        style: AppTextStyles.bodyMedium()
                                            .copyWith(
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
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      flex: 2,
                      child: OutlinedCardWidget(
                        padding: AppSpacing.sm,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.libraryCropInfoDepthLabel,
                              style: AppTextStyles.bodyMediumBold(),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SvgPicture.asset(AppSvg.soilDepth, height: 50),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '${l10n.libraryCropInfoAboveLabel} ${provider.selectedCrop?.minSoilDepth} cm',
                              style: AppTextStyles.bodyMedium(),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_tabController.index == LibraryCropInfoSectionEnum.pests.value ||
        _tabController.index == LibraryCropInfoSectionEnum.diseases.value) {
      final isPests =
          _tabController.index == LibraryCropInfoSectionEnum.pests.value;

      final gridItems = isPests
          ? libraryProvider.buildPestCards(context, cropId: widget.cropId)
          : libraryProvider.buildDiseaseCards(context, cropId: widget.cropId);

      final isProcessing =
          libraryProvider.status == LibraryStateEnum.processing;
      final isEmpty = gridItems.isEmpty;

      if (isProcessing) {
        return const SliverToBoxAdapter(
          child: SizedBox(
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }

      if (isEmpty) {
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: Text(
                l10n.itemsNotFound,
                style: AppTextStyles.bodyMedium(),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }

      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
        sliver: LibraryGridViewWidget(
          itemCount: gridItems.length,
          itemBuilder: (context, index) {
            final model = gridItems[index];
            return LibraryCardWidget(
              title: model.title,
              description: Text(
                model.description,
                style: AppTextStyles.bodyMedium(),
              ),
              imageUrl: model.imageUrl,
              isFavorite: model.isFavorite,
              onFavoriteToggle: () => model.upsertFavorite(model.id),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => isPests
                        ? LibraryPestScreen(
                            pestId: model.id,
                            cropId: widget.cropId,
                          )
                        : LibraryDiseaseCropScreen(
                            diseaseCropId: model.id,
                            cropId: widget.cropId,
                          ),
                  ),
                );
              },
            );
          },
        ),
      );
    }

    if (_tabController.index ==
        LibraryCropInfoSectionEnum.goodPractices.value) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingBody,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.libraryCropInfoGoodPracticesDescriptionText,
                style: AppTextStyles.bodyMedium(),
              ),
              const SizedBox(height: AppSpacing.sm),
              TabGroupWidget<int>(
                initialSelectedValue: provider.selectedGoodPracticeStage,
                showLabel: false,
                labelSpacing: 0,
                scrollable: true,
                children: libraryProvider.stages.map((stage) {
                  return TabGroupButtonWidget<int>(
                    label: stage.name,
                    value: stage.stageId,
                    active: stage.stageId == provider.selectedGoodPracticeStage,
                  );
                }).toList(),
                onSelectionChange: (value) =>
                    provider.selectedGoodPracticeStage = value,
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildGoodPracticeSection(l10n, theme),
            ],
          ),
        ),
      );
    }

    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }

  Widget _buildGoodPracticeSection(AppLocalizations l10n, ThemeData theme) {
    final practices = provider.getPracticesByStage(
      provider.selectedGoodPracticeStage,
    );

    if (practices.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(l10n.itemsNotFound, style: AppTextStyles.bodyMedium()),
        ),
      );
    }

    return FilledCardWidget(
      child: ListView.builder(
        key: ValueKey('stage_${provider.selectedGoodPracticeStage}'),
        itemCount: practices.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final practice = practices[index];
          final displayIndex = practice.position;

          return ListTile(
            minVerticalPadding: 0,
            leading: SizedBox(
              width: 25,
              child: Text(
                '$displayIndex. ',
                textAlign: TextAlign.end,
                style: AppTextStyles.bodyMedium().copyWith(
                  color: AppColors.orange,
                ),
              ),
            ),
            minLeadingWidth: 25,
            titleAlignment: ListTileTitleAlignment.top,
            horizontalTitleGap: 10,
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
            minTileHeight: 0,
            title: Text(
              practice.description,
              style: AppTextStyles.bodyMedium(),
            ),
          );
        },
      ),
    );
  }
}
