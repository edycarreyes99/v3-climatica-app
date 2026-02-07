import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/livestock_section_enum.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/ordering_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock/library_livestock_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_disease/library_livestock_disease_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_parasite/library_livestock_parasite_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_pasture/library_pasture_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/library_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LivestockScreen extends StatefulWidget {
  const LivestockScreen({super.key});

  @override
  State<LivestockScreen> createState() => _LivestockScreenState();
}

class _LivestockScreenState extends State<LivestockScreen> with AutomaticKeepAliveClientMixin {
  late final LibraryProvider provider;
  late final FavoriteProvider favoriteProvider;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    provider = locator<LibraryProvider>();
    favoriteProvider = locator<FavoriteProvider>();
    provider.addListener(_providerListener);
    favoriteProvider.addListener(_providerListener);
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    favoriteProvider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              Text(l10n.libraryLivestockDescription, style: AppTextStyles.bodyMedium()),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: LivestockSectionEnum.values.map((section) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        provider.selectedLivestockSection = section;
                        provider.resetFilters();
                        setState(() {});
                      },
                      child: Column(
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              border: provider.selectedLivestockSection == section
                                  ? Border.all(color: AppColors.primary, width: 3)
                                  : null,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(3.0),
                              child: CircleAvatar(
                                radius: 35,
                                backgroundColor: AppColors.cardColor,
                                child: CachedImageWidget(
                                  path: provider.buildLivestockSectionIcon(section),
                                  fit: BoxFit.cover,
                                  svgScale: 0.85,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          SizedBox(
                            width: AppSpacing.xxl * 2,
                            child: Text(
                              provider.buildLivestockSectionLabel(section, l10n),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyMedium(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
        _buildSliverContent(l10n),
      ],
    );
  }

  Widget _buildSliverContent(AppLocalizations l10n) {
    switch (provider.selectedLivestockSection) {
      case LivestockSectionEnum.breed:
        return _buildSliverLivestockBreed(l10n);
      case LivestockSectionEnum.pastures:
        return _buildSliverPastures(l10n);
      case LivestockSectionEnum.parasites:
        return _buildSliverParasites(l10n);
      case LivestockSectionEnum.diseases:
        return _buildSliverDiseases(l10n);
    }
  }

  Widget _buildSliverLivestockBreed(AppLocalizations l10n) {
    if (provider.status == LibraryStateEnum.loadingInitialData ||
        provider.status == LibraryStateEnum.loading) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final isProcessing = provider.status == LibraryStateEnum.processing;
    final isEmpty = provider.filteredLivestock.isEmpty;
    final cards = provider.buildLivestockCards(context);

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              TabGroupWidget<int>(
                label: l10n.filterBy,
                scrollable: true,
                initialSelectedValue: provider.selectedPurposeId,
                onSelectionChange: (value) => provider.setPurposeFilter(value),
                children: provider.purposes.map((purpose) {
                  return TabGroupButtonWidget<int>(
                    label: purpose.name,
                    value: purpose.purposeId,
                    horizontalPadding: AppSpacing.md,
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.xxs),
              OrderingWidget(
                mainAxisAlignment: MainAxisAlignment.end,
                initialOrder: provider.livestockOrder,
                onOrderChange: (value) {
                  provider.livestockOrder = value;
                  provider.setOrder(value);
                  setState(() {});
                },
              ),
              if (isEmpty && !isProcessing)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Center(
                    child: Text(
                      l10n.itemsNotFound,
                      style: AppTextStyles.bodyMedium(),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SliverPadding(
          padding: EdgeInsetsGeometry.zero,
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              mainAxisSpacing: AppSpacing.xxs,
              crossAxisSpacing: AppSpacing.xxs,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final model = cards[index];
              return LibraryCardWidget(
                title: model.title,
                description: Text(model.description, style: AppTextStyles.bodyMedium()),
                imageUrl: model.imageUrl,
                isFavorite: model.isFavorite,
                onFavoriteToggle: () => model.upsertFavorite(model.id),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LibraryLivestockScreen(livestockId: model.id),
                    ),
                  );
                  if (result == true) {
                    provider.fetchInitialData();
                  }
                },
              );
            }, childCount: cards.length),
          ),
        ),
        if (isProcessing)
          const SliverToBoxAdapter(
            child: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
          ),
      ],
    );
  }

  Widget _buildSliverParasites(AppLocalizations l10n) {
    return SliverPadding(
      padding: EdgeInsetsGeometry.zero,
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          mainAxisSpacing: AppSpacing.xxs,
          crossAxisSpacing: AppSpacing.xxs,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final parasite = provider.parasiteLivestock[index];
          return LibraryCardWidget(
            title: parasite.name,
            description: Text(
              '${l10n.libraryLivestockParasiteParasiteClassificationLabel}: ${provider.getParasiteClassificationName(parasite.parasiteLivestockClassificationId)}',
              style: AppTextStyles.bodyMedium(),
            ),
            imageUrl: parasite.thumbnail ?? '',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LibraryLivestockParasiteScreen(
                    parasiteLivestockId: parasite.parasiteLivestockId,
                  ),
                ),
              );
            },
            isFavorite: favoriteProvider.isParasiteLivestockFavorite(parasite.parasiteLivestockId),
            onFavoriteToggle: () =>
                favoriteProvider.toggleUserParasiteLivestockFavorite(parasite.parasiteLivestockId),
          );
        }, childCount: provider.parasiteLivestock.length),
      ),
    );
  }

  Widget _buildSliverDiseases(AppLocalizations l10n) {
    return SliverPadding(
      padding: EdgeInsetsGeometry.zero,
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          mainAxisSpacing: AppSpacing.xxs,
          crossAxisSpacing: AppSpacing.xxs,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final disease = provider.diseaseLivestock[index];
          return LibraryCardWidget(
            title: disease.name,
            description: Text(
              '${l10n.libraryLivestockParasiteDiseaseClassificationLabel}: ${provider.getDiseaseClassificationName(disease.diseaseLivestockClassificationId)}',
              style: AppTextStyles.bodyMedium(),
            ),
            imageUrl: disease.thumbnail,
            isFavorite: favoriteProvider.isDiseaseLivestockFavorite(disease.diseaseLivestockId),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      LibraryLivestockDiseaseScreen(diseaseLivestockId: disease.diseaseLivestockId),
                ),
              );
            },
            onFavoriteToggle: () =>
                favoriteProvider.toggleUserDiseaseLivestockFavorite(disease.diseaseLivestockId),
          );
        }, childCount: provider.diseaseLivestock.length),
      ),
    );
  }

  Widget _buildSliverPastures(AppLocalizations l10n) {
    if (provider.status == LibraryStateEnum.loadingInitialData ||
        provider.status == LibraryStateEnum.loading) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final isProcessing = provider.status == LibraryStateEnum.processing;
    final isEmpty = provider.filteredPastures.isEmpty;
    final cards = provider.buildPastureCards(context);

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              TabGroupWidget<int>(
                label: l10n.filterBy,
                scrollable: true,
                initialSelectedValue: provider.selectedPastureClassificationId,
                onSelectionChange: (value) => provider.setPastureClassificationFilter(value),
                children: provider.pastureClassifications.map((pastureClassification) {
                  return TabGroupButtonWidget<int>(
                    label: pastureClassification.name,
                    value: pastureClassification.pastureClassificationId,
                    horizontalPadding: AppSpacing.md,
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.xxs),
              OrderingWidget(
                mainAxisAlignment: MainAxisAlignment.end,
                initialOrder: provider.pastureOrder,
                onOrderChange: (value) {
                  provider.pastureOrder = value;
                  provider.setOrder(value);
                  setState(() {});
                },
              ),
              if (isEmpty && !isProcessing)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Center(
                    child: Text(
                      l10n.itemsNotFound,
                      style: AppTextStyles.bodyMedium(),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SliverPadding(
          padding: EdgeInsetsGeometry.zero,
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              mainAxisSpacing: AppSpacing.xxs,
              crossAxisSpacing: AppSpacing.xxs,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final model = cards[index];
              return LibraryCardWidget(
                title: model.title,
                description: Text(model.description, style: AppTextStyles.bodyMedium()),
                footer: model.footer,
                imageUrl: model.imageUrl,
                isFavorite: model.isFavorite,
                onFavoriteToggle: () => model.upsertFavorite(model.id),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LibraryPastureScreen(pastureId: model.id),
                    ),
                  );
                  if (result == true) {
                    provider.fetchInitialData();
                  }
                },
              );
            }, childCount: cards.length),
          ),
        ),
        if (isProcessing)
          const SliverToBoxAdapter(
            child: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
          ),
      ],
    );
  }
}
