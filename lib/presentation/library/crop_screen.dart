import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/crop_favorite_section_enum.dart';
import 'package:v3_climatica_app/core/widgets/ordering_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/crop_disease_screen.dart';
import 'package:v3_climatica_app/presentation/library/crop_pest_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class CropScreen extends StatefulWidget {
  const CropScreen({super.key});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  late final LibraryProvider libraryProvider;

  @override
  void initState() {
    super.initState();
    libraryProvider = locator<LibraryProvider>();
    libraryProvider.addListener(_providerListener);
  }

  @override
  void dispose() {
    libraryProvider.removeListener(_providerListener);
    super.dispose();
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

    return AnimatedBuilder(
      animation: libraryProvider,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        final items = buildPlantedCrops();
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                l10n.libraryCropMyCropsTitle,
                style: textTheme.titleLarge,
                textAlign: TextAlign.start,
              ),

              SizedBox(height: AppSpacing.sm),

              ListHorizontalWidget(padding: 0, items: items, onTap: (item) {}),

              Text(l10n.libraryCropMyCropsDescription, style: textTheme.titleMedium),

              SizedBox(height: AppSpacing.sm),

              Text(l10n.libraryCropFavoritesTitle, style: textTheme.displayMedium),

              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 2,
                    child: Transform.translate(
                      offset: const Offset(0, -AppSpacing.sm),
                      child: TabGroupWidget<CropFavoriteSectionEnum>(
                        initialSelectedValue: libraryProvider.selectedCropSection,
                        children: CropFavoriteSectionEnum.values
                            .map(
                              (cfs) => TabGroupButtonWidget<CropFavoriteSectionEnum>(
                                label: libraryProvider.buildCropFavoriteSectionLabel(cfs, l10n),
                                value: cfs,
                              ),
                            )
                            .toList(),
                        onSelectionChange: (value) {
                          libraryProvider.selectedCropSection = value;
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

              _buildFavoriteCropSection(),
            ],
          ),
        );
      },
    );
  }

  List<ItemHorizontalModel> buildPlantedCrops() {
    final List<ItemHorizontalModel> items = [];
    final mainProvider = locator<MainProvider>();
    items.addAll(
      libraryProvider.plantedCrops.map((pc) {
        final crop = mainProvider.userCrop.firstWhere((c) => c.cropId == pc.cropId);
        return ItemHorizontalModel(name: crop.name, imageUrl: crop.iconUrl);
      }),
    );
    return items;
  }

  _buildFavoriteCropSection() {
    switch (libraryProvider.selectedCropSection) {
      case CropFavoriteSectionEnum.pests:
        return const CropPestScreen();
      case CropFavoriteSectionEnum.diseases:
        return const CropDiseaseScreen();
    }
  }
}
