import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/livestock_section_enum.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/ordering_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock/library_livestock_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/library_card_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LivestockScreen extends StatefulWidget {
  const LivestockScreen({super.key});

  @override
  State<LivestockScreen> createState() => _LivestockScreenState();
}

class _LivestockScreenState extends State<LivestockScreen> {
  late final LibraryProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<LibraryProvider>();

    provider.addListener(_providerListener);

    provider.mainProvider.searchBarController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    provider.mainProvider.searchBarController.removeListener(_onSearchChanged);
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _onSearchChanged() {
    provider.setSearchQuery(provider.mainProvider.searchBarController.text);
  }

  void _providerListener() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    _updateHintText(provider.selectedLivestockSection, l10n);

    return SingleChildScrollView(
      child: Column(
        children: [
          Text(l10n.libraryLivestockDescription, style: textTheme.titleLarge),

          SizedBox(height: AppSpacing.sm),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: LivestockSectionEnum.values.map((livestockSection) {
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    provider.selectedLivestockSection = livestockSection;
                    provider.resetFilters();

                    _updateHintText(livestockSection, l10n);

                    setState(() {});
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: provider.selectedLivestockSection == livestockSection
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
                              path: provider.buildLivestockSectionIcon(livestockSection),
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
                          provider.buildLivestockSectionLabel(livestockSection, l10n),
                          textAlign: TextAlign.center,
                          style: textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          SizedBox(height: AppSpacing.sm),

          _buildLivestockSection(l10n, theme),
        ],
      ),
    );
  }

  void _updateHintText(LivestockSectionEnum section, AppLocalizations l10n) {
    String hint = '';
    switch (section) {
      case LivestockSectionEnum.breed:
        hint = l10n.libraryLivestockSearchLivestockBreedsHintText;
        break;
      case LivestockSectionEnum.pastures:
        hint = l10n.libraryLivestockSearchLivestockPasturesHintText;
        break;
      case LivestockSectionEnum.parasites:
        hint = l10n.libraryLivestockSearchLivestockParasitesHintText;
        break;
      case LivestockSectionEnum.diseases:
        hint = l10n.libraryLivestockSearchLivestockDiseasesHintText;
        break;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (provider.mainProvider.searchBarHintText != hint) {
        provider.mainProvider.setSearchBarHintText(hint);
        provider.mainProvider.setShowSearchButton(true);
      }
    });
  }

  Widget _buildLivestockSection(AppLocalizations l10n, ThemeData theme) {
    switch (provider.selectedLivestockSection) {
      case LivestockSectionEnum.breed:
        return _buildLivestockBreedSection(l10n, theme);
      case LivestockSectionEnum.pastures:
        return const Placeholder();
      case LivestockSectionEnum.parasites:
        return const Placeholder();
      case LivestockSectionEnum.diseases:
        return const Placeholder();
    }
  }

  Widget _buildLivestockBreedSection(AppLocalizations l10n, ThemeData theme) {
    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        if (provider.status == LibraryStateEnum.loadingInitialData ||
            provider.status == LibraryStateEnum.loading) {
          return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
        }

        final isProcessing = provider.status == LibraryStateEnum.processing;
        final isEmpty = provider.filteredLivestock.isEmpty;
        final cards = provider.buildLivestockCards(context);

        return Column(
          children: [
            TabGroupWidget<int>(
              label: l10n.filterBy,
              scrollable: true,
              initialSelectedValue: provider.selectedPurposeId,
              onSelectionChange: (value) {
                provider.setPurposeFilter(value);
              },
              children: provider.purposes.map((purpose) {
                return TabGroupButtonWidget<int>(
                  label: purpose.name,
                  value: purpose.purposeId,
                  horizontalPadding: AppSpacing.md,
                );
              }).toList(),
            ),

            SizedBox(height: AppSpacing.sm),

            OrderingWidget(
              initialOrder: provider.livestockOrder,
              onOrderChange: (value) {
                setState(() {
                  provider.livestockOrder = value;
                  provider.setOrder(value);
                });
              },
            ),

            Stack(
              children: [
                if (isEmpty && !isProcessing)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Center(
                      child: Text(
                        l10n.itemsNotFound,
                        style: theme.textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.75,
                    children: cards.map((model) {
                      return LibraryCardWidget(
                        title: model.title,
                        description: Text(model.description),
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
                    }).toList(),
                  ),

                if (isProcessing)
                  Container(
                    height: 200,
                    color: Colors.white.withValues(alpha: 0.5),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
