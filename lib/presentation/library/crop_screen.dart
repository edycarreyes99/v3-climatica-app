import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/crop_favorite_section_enum.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/widgets/ordering_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_pest/library_pest_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_disease_crop/library_disease_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/models/library_card_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/library_card_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class CropScreen extends StatefulWidget {
  const CropScreen({super.key});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> with AutomaticKeepAliveClientMixin {
  late final LibraryProvider libraryProvider;
  late final MainProvider mainProvider;
  bool _isInit = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    libraryProvider = locator<LibraryProvider>();
    mainProvider = locator<MainProvider>();

    libraryProvider.addListener(_providerListener);

    mainProvider.searchBarController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      libraryProvider.fetchInitialData();
    });
  }

  void _onSearchChanged() {
    libraryProvider.setSearchQuery(mainProvider.searchBarController.text);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      _updateSearchHint();
      _isInit = false;
    }
  }

  @override
  void dispose() {
    mainProvider.searchBarController.removeListener(_onSearchChanged);
    libraryProvider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (mounted) setState(() {});
  }

  void _updateSearchHint() {
    final l10n = AppLocalizations.of(context)!;
    String hint = '';

    if (libraryProvider.selectedCropSection == CropFavoriteSectionEnum.pests) {
      hint = l10n.libraryCropSearchPestCropHintText;
    } else {
      hint = l10n.libraryLivestockSearchLivestockDiseasesHintText;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && mainProvider.searchBarHintText != hint) {
        mainProvider.setSearchBarHintText(hint);
        mainProvider.setShowSearchButton(true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: libraryProvider,
      builder: (context, _) {
        final plantedCropsItems = _buildPlantedCropsList();

        List<LibraryCardModel> gridItems = [];
        bool isListEmpty = false;

        bool isPests = false;

        if (libraryProvider.selectedCropSection == CropFavoriteSectionEnum.pests) {
          gridItems = libraryProvider.buildPestCards(context);
          isListEmpty = libraryProvider.pests.isEmpty;
          isPests = true;
        } else {
          gridItems = libraryProvider.buildDiseaseCards(context);
          isListEmpty = libraryProvider.diseases.isEmpty;
          isPests = false;
        }

        final isProcessing = libraryProvider.status == LibraryStateEnum.processing;
        final isLoadingInitial =
            libraryProvider.status == LibraryStateEnum.loadingInitialData ||
            libraryProvider.status == LibraryStateEnum.loading;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(l10n.libraryCropMyCropsTitle, style: textTheme.titleLarge),

              const SizedBox(height: AppSpacing.sm),

              ListHorizontalWidget(
                padding: 0,
                items: plantedCropsItems,
                onTap: (item) {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => LibraryCropScreen(cropId: item.id!)));
                },
              ),

              Text(l10n.libraryCropMyCropsDescription, style: textTheme.titleMedium),

              const SizedBox(height: AppSpacing.sm),

              Text(l10n.libraryCropFavoritesTitle, style: textTheme.displayMedium),

              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 2,
                    child: Transform.translate(
                      offset: const Offset(0, -AppSpacing.sm),
                      child: TabGroupWidget<CropFavoriteSectionEnum>(
                        initialSelectedValue: libraryProvider.selectedCropSection,
                        children: CropFavoriteSectionEnum.values.map((cfs) {
                          return TabGroupButtonWidget<CropFavoriteSectionEnum>(
                            label: libraryProvider.buildCropFavoriteSectionLabel(cfs, l10n),
                            value: cfs,
                          );
                        }).toList(),
                        onSelectionChange: (value) {
                          libraryProvider.selectedCropSection = value;
                          libraryProvider.resetFilters();
                          _updateSearchHint();
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Transform.translate(
                      offset: const Offset(AppSpacing.buttonGroupBetweenSpacing, -AppSpacing.sm),
                      child: OrderingWidget(
                        initialOrder: libraryProvider.currentOrder,
                        onOrderChange: (value) {
                          libraryProvider.setOrder(value);
                        },
                      ),
                    ),
                  ),
                ],
              ),

              if (isLoadingInitial)
                const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))
              else
                Stack(
                  children: [
                    if (isListEmpty && !isProcessing)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Center(
                          child: Text(
                            l10n.itemsNotFound,
                            style: textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else if (!isProcessing)
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 0.75,
                        children: gridItems.map((model) {
                          return LibraryCardWidget(
                            title: model.title,
                            description: Text(model.description),
                            imageUrl: model.imageUrl,
                            isFavorite: model.isFavorite,
                            onFavoriteToggle: () => model.upsertFavorite(model.id),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => isPests
                                      ? LibraryPestScreen(pestId: model.id)
                                      : LibraryDiseaseCropScreen(diseaseCropId: model.id),
                                ),
                              );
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
          ),
        );
      },
    );
  }

  List<ItemHorizontalModel> _buildPlantedCropsList() {
    return libraryProvider.plantedCrops.map((pc) {
      final crop = mainProvider.userCrop.firstWhere((c) => c.cropId == pc.cropId);
      return ItemHorizontalModel(
        name: crop.name,
        imageUrl: crop.iconUrl,
        id: crop.cropId,
        typeId: ItemHorizontalTypeEnum.crop.value,
      );
    }).toList();
  }
}
