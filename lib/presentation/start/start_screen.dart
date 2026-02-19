import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/app_service_key_enum.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/core/enums/farm_livestock_health_type.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/enums/type_highlight_enum.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/alert/alert_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_crop/library_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_disease_crop/library_disease_crop_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock/library_livestock_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_disease/library_livestock_disease_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_livestock_parasite/library_livestock_parasite_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_pasture/library_pasture_screen.dart';
import 'package:v3_climatica_app/presentation/library/library_pest/library_pest_screen.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/market_price/market_price_screen.dart';
import 'package:v3_climatica_app/presentation/meteoblue/meteoblue_screen.dart';
import 'package:v3_climatica_app/presentation/risk_score/risk_score_screen.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_forecast_card_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_highlight_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_livestock_health_carousel_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_livestock_productivity_slider_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_pasture_performance_slider_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/tools_grid_widget.dart';
import 'package:v3_climatica_app/presentation/soil_descriptor/soil_descriptor_screen.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/sowing_calendar_screen.dart';
import 'package:v3_climatica_app/presentation/start/start_provider.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  StartScreenState createState() => StartScreenState();
}

class StartScreenState extends State<StartScreen> {
  late final MainProvider mainProvider;
  late final StartProvider startProvider;

  @override
  void initState() {
    super.initState();
    mainProvider = locator<MainProvider>();
    startProvider = locator<StartProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      startProvider.fetchHighlights();
    });
  }

  List<ItemHorizontalModel> buildInterestList(MainProvider provider) {
    final List<ItemHorizontalModel> items = [];

    items.addAll(
      provider.userCrop.map(
        (e) => ItemHorizontalModel(
          name: e.name,
          imageUrl: e.iconUrl,
          typeId: ItemHorizontalTypeEnum.crop.value,
          id: e.cropId,
        ),
      ),
    );
    items.addAll(
      provider.userPasture.map(
        (e) => ItemHorizontalModel(
          name: e.name,
          imageUrl: e.iconUrl,
          typeId: ItemHorizontalTypeEnum.pasture.value,
          id: e.pastureId,
        ),
      ),
    );
    items.addAll(
      provider.userLivestock.map(
        (e) => ItemHorizontalModel(
          name: e.name,
          imageUrl: e.iconUrl!,
          typeId: ItemHorizontalTypeEnum.livestock.value,
          id: e.livestockId,
        ),
      ),
    );

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: AnimatedBuilder(
            animation: mainProvider,
            builder: (context, _) {
              final items = buildInterestList(mainProvider);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.sm),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
                    child: Text(
                      l10n.startScreenMyCropsLiveStockPastureTitle,
                      style: AppTextStyles.bodyMedium(),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  ListHorizontalWidget(
                    items: items,
                    onTap: (item) {
                      if (item.typeId == ItemHorizontalTypeEnum.crop.value) {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => LibraryCropScreen(cropId: item.id!)),
                        );
                      } else if (item.typeId == ItemHorizontalTypeEnum.livestock.value) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LibraryLivestockScreen(livestockId: item.id!),
                          ),
                        );
                      } else if (item.typeId == ItemHorizontalTypeEnum.pasture.value) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LibraryPastureScreen(pastureId: item.id!),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (mainProvider.hasService(AppServiceKey.forecast)) ...[
                    FarmForecastCardWidget(
                      farms: mainProvider.farms,
                      weatherByFarmId: mainProvider.farmWeatherById,
                      departamentName: (farm, weather) => weather?.departmentName,
                      title: l10n.startScreenFarmWeatherTitle,
                      accionText: l10n.startScreenFarmWeatherActionText,
                      onTapForecast: (farm) {
                        //update selected farm ID in provider
                        mainProvider.setSelectedFarmId(farm.farmId);

                        //navigate to forecast screen
                        mainProvider.updateBottomNavigationSelection(BottomNavigationEnum.forecast);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],

                  AnimatedBuilder(
                    animation: startProvider,
                    builder: (context, _) {
                      if (startProvider.isLoading) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
                          child: SizedBox(
                            height: 220,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        );
                      }

                      if (startProvider.error != null) {
                        return const SizedBox.shrink();
                      }

                      if (startProvider.highlights.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return FarmHighlightCarouselWidget(
                        items: startProvider.highlights,
                        height: 200,
                        actionText: l10n.startScreenHighlightActionText,
                        onTap: (selectedItem) {
                          final typeEnum = TypeHighlightEnum.fromValue(selectedItem.type);
                          if (typeEnum == null) return;

                          switch (typeEnum) {
                            case TypeHighlightEnum.pest:
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LibraryPestScreen(pestId: selectedItem.id),
                                ),
                              );
                              break;
                            case TypeHighlightEnum.disease:
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      LibraryDiseaseCropScreen(diseaseCropId: selectedItem.id),
                                ),
                              );
                              break;
                          }
                        },
                      );
                    },
                  ),

                  const SizedBox(height: AppSpacing.sm),
                  ToolsGridWidget(
                    services: mainProvider.serviceList,
                    onTap: (service) {
                      if (service.nameKey == AppServiceKey.climateMap.value) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const MeteoblueScreen()),
                        );

                        return;
                      }

                      if (service.nameKey == AppServiceKey.forecast.value) {
                        mainProvider.updateBottomNavigationSelection(BottomNavigationEnum.forecast);

                        return;
                      }

                      if (service.nameKey == AppServiceKey.marketPrice.value) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const MarketPriceScreen()),
                        );

                        return;
                      }

                      if (service.nameKey == AppServiceKey.library.value) {
                        mainProvider.updateBottomNavigationSelection(BottomNavigationEnum.library);

                        return;
                      }

                      if (service.nameKey == AppServiceKey.soilDescriptor.value) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SoilDescriptorScreen()),
                        );

                        return;
                      }

                      if (service.nameKey == AppServiceKey.sowingCalendar.value) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SowingCalendarScreen(
                              farmId: mainProvider.selectedFarm?.farmId,
                            ),
                          ),
                        );

                        return;
                      }

                      if (service.nameKey == AppServiceKey.riskScore.value) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RiskScoreScreen()),
                        );

                        return;
                      }

                      if (service.nameKey == AppServiceKey.earlyAlerts.value) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AlertScreen()),
                        );

                        return;
                      }
                    },
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  if (mainProvider.farmLivestockProductivity.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
                      child: FarmLivestockProductivitySliderWidget(
                        onTap: (livestockId) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LibraryLivestockScreen(livestockId: livestockId),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],

                  if (mainProvider.farmLivestockProductivity.isNotEmpty &&
                      mainProvider.farmLivestockHealths.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
                      child: Text(
                        l10n.startScreenLivestockDiseasesCarouselLabel,
                        style: AppTextStyles.bodyMedium(),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    FarmLivestockHealthCarouselWidget(
                      onTap: (selectedItem) {
                        if (selectedItem.type == FarmLivestockHealthType.parasite.value) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LibraryLivestockParasiteScreen(
                                parasiteLivestockId: selectedItem.id,
                              ),
                            ),
                          );
                        } else if (selectedItem.type == FarmLivestockHealthType.disease.value) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LibraryLivestockDiseaseScreen(
                                diseaseLivestockId: selectedItem.id,
                              ),
                            ),
                          );
                        }
                      },
                      items: mainProvider.farmLivestockHealths,
                      actionText: l10n.startScreenHighlightActionText,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],

                  if (mainProvider.farmPasturePerformances.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
                      child: FarmPasturePerformanceSliderWidget(
                        onTap: (pastureId) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LibraryPastureScreen(pastureId: pastureId),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
