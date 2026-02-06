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
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class CropScreen extends StatefulWidget {
  const CropScreen({super.key});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen>
    with AutomaticKeepAliveClientMixin {
  late final LibraryProvider libraryProvider;
  late final MainProvider mainProvider;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    libraryProvider = locator<LibraryProvider>();
    mainProvider = locator<MainProvider>();
    libraryProvider.addListener(_providerListener);
  }

  @override
  void dispose() {
    libraryProvider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: libraryProvider,
      builder: (context, _) {
        final plantedCropsItems = _buildPlantedCropsList();

        List<LibraryCardModel> gridItems = [];
        bool isListEmpty = false;
        bool isPests = false;

        if (libraryProvider.selectedCropSection ==
            CropFavoriteSectionEnum.pests) {
          gridItems = libraryProvider.buildPestCards(context);
          isListEmpty = libraryProvider.pests.isEmpty;
          isPests = true;
        } else {
          gridItems = libraryProvider.buildDiseaseCards(context);
          isListEmpty = libraryProvider.diseases.isEmpty;
          isPests = false;
        }

        final isProcessing =
            libraryProvider.status == LibraryStateEnum.processing;
        final isLoadingInitial =
            libraryProvider.status == LibraryStateEnum.loadingInitialData ||
            libraryProvider.status == LibraryStateEnum.loading;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.libraryCropMyCropsTitle,
                style: AppTextStyles.bodyMedium(),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (plantedCropsItems.isNotEmpty)
                ListHorizontalWidget(
                  padding: 0,
                  items: plantedCropsItems,
                  onTap: (item) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LibraryCropScreen(cropId: item.id!),
                      ),
                    );
                  },
                ),
              if (plantedCropsItems.isEmpty)
                Text(
                  l10n.itemsNotFound,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium(),
                ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.libraryCropMyCropsDescription,
                style: AppTextStyles.bodyMedium(),
              ),

              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.libraryCropFavoritesTitle,
                style: AppTextStyles.bodyLargeBold(),
              ),

              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Transform.translate(
                      offset: const Offset(0, -AppSpacing.sm),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth,
                              ),
                              child: TabGroupWidget<CropFavoriteSectionEnum>(
                                initialSelectedValue:
                                    libraryProvider.selectedCropSection,
                                children: CropFavoriteSectionEnum.values.map((
                                  cfs,
                                ) {
                                  final label = libraryProvider
                                      .buildCropFavoriteSectionLabel(cfs, l10n);

                                  return TabGroupButtonWidget<
                                    CropFavoriteSectionEnum
                                  >(value: cfs, label: label);
                                }).toList(),
                                onSelectionChange: (value) {
                                  libraryProvider.selectedCropSection = value;
                                  libraryProvider.resetFilters();
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(width: AppSpacing.buttonGroupBetweenSpacing),
                  Transform.translate(
                    offset: const Offset(0, -AppSpacing.sm),
                    child: OrderingWidget(
                      initialOrder: libraryProvider.currentOrder,
                      onOrderChange: (value) {
                        libraryProvider.setOrder(value);
                      },
                    ),
                  ),
                ],
              ),

              if (isLoadingInitial)
                const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Stack(
                  children: [
                    if (isListEmpty && !isProcessing)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Center(
                          child: Text(
                            l10n.itemsNotFound,
                            style: AppTextStyles.bodyMedium(),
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
                            onFavoriteToggle: () =>
                                model.upsertFavorite(model.id),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => isPests
                                      ? LibraryPestScreen(pestId: model.id)
                                      : LibraryDiseaseCropScreen(
                                          diseaseCropId: model.id,
                                        ),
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
      return ItemHorizontalModel(
        name: pc.name,
        imageUrl: pc.iconUrl,
        id: pc.cropId,
        typeId: ItemHorizontalTypeEnum.crop.value,
      );
    }).toList();
  }
}
