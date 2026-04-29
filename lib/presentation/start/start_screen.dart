import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/app_service_key_enum.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/core/enums/farm_livestock_health_type.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/enums/type_highlight_enum.dart';
import 'package:v3_climatica_app/core/providers/achievement_provider.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/domain/enum/achievement_source_enum.dart';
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
import 'package:v3_climatica_app/presentation/main/navigation_provider.dart';
import 'package:v3_climatica_app/presentation/market_price/market_price_screen.dart';
import 'package:v3_climatica_app/presentation/meteoblue/meteoblue_screen.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/achievement_screen.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/screens/achievement_modal_route.dart';
import 'package:v3_climatica_app/presentation/profile/achievement/widgets/achievement_horizontal_list_widget.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/profile_section_header_widget.dart';
import 'package:v3_climatica_app/presentation/resilience/resilience_screen.dart';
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
import 'package:v3_climatica_app/presentation/sowing_date/sowing_date_screen.dart';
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
  late final MainProvider mainProvider; // intereses + services + sliders
  late final FarmProvider farmProvider; // farms + selectedFarm + weather
  late final NavigationProvider navProvider; // bottom nav
  late final StartProvider startProvider;
  late final AchievementProvider achievementProvider;

  @override
  void initState() {
    super.initState();
    mainProvider = locator<MainProvider>();
    farmProvider = locator<FarmProvider>();
    navProvider = locator<NavigationProvider>();
    startProvider = locator<StartProvider>();
    achievementProvider = locator<AchievementProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      startProvider.fetchHighlights();
      _tryShowAutomaticAchievementModal();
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

  void _tryShowAutomaticAchievementModal() {
    if (!mounted) return;

    final achievementId = achievementProvider.automaticFirstAchievementId;

    if (achievementId == null) return;

    achievementProvider.markAutomaticModalAsShown();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.of(
        context,
      ).push(AchievementModalRoute(achievementId: achievementId, source: AchievementSourceEnum.home,));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ====== Intereses(mainProvider) ======
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingBody,
              ),
              child: Text(
                l10n.startScreenMyCropsLiveStockPastureTitle,
                style: AppTextStyles.bodyMedium(),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            AnimatedBuilder(
              animation: mainProvider,
              builder: (_, __) {
                final items = buildInterestList(mainProvider);

                return ListHorizontalWidget(
                  items: items,
                  onTap: (item) {
                    if (item.id == null) return;

                    if (item.typeId == ItemHorizontalTypeEnum.crop.value) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LibraryCropScreen(cropId: item.id!),
                        ),
                      );
                      return;
                    }

                    if (item.typeId == ItemHorizontalTypeEnum.livestock.value) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              LibraryLivestockScreen(livestockId: item.id!),
                        ),
                      );
                      return;
                    }

                    if (item.typeId == ItemHorizontalTypeEnum.pasture.value) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              LibraryPastureScreen(pastureId: item.id!),
                        ),
                      );
                      return;
                    }
                  },
                );
              },
            ),

            const SizedBox(height: AppSpacing.sm),

            AnimatedBuilder(
              animation: Listenable.merge([mainProvider, farmProvider]),
              builder: (_, __) {
                if (!mainProvider.hasService(AppServiceKey.forecast)) {
                  return const SizedBox.shrink();
                }

                return Column(
                  children: [
                    FarmForecastCardWidget(
                      farms: farmProvider.farms,
                      weatherByFarmId: farmProvider.farmWeatherById,
                      departamentName: (farm, weather) =>
                          weather?.departmentName,
                      title: l10n.startScreenFarmWeatherTitle,
                      accionText: l10n.startScreenFarmWeatherActionText,
                      onTapForecast: (farm) {
                        farmProvider.setSelectedFarmId(farm.farmId);
                        navProvider.setSelection(
                          navProvider.selection = navProvider.selection,
                        );
                        navProvider.setIndex(
                          BottomNavigationEnum.forecast.index,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                );
              },
            ),

            AnimatedBuilder(
              animation: achievementProvider,
              builder: (_, __) {
                final achievements = achievementProvider.userAchievements.map((
                  c,
                ) {
                  return ItemHorizontalModel(
                    id: c.achievementId,
                    name: c.name,
                    imageUrl: c.iconUrl,
                    typeId: 0,
                  );
                }).toList();

                if (achievements.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileSectionHeader(
                      title: l10n.profileScreenSectionAchievements,
                      count: achievementProvider.userAchievements.length,
                      actionText: l10n.profileScreenActionSeeAchievements,
                      onAction: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AchievementScreen(),
                          ),
                        );
                        return;
                      },
                    ),
                    AchievementHorizontalListWidget(
                      items: achievements,
                      onTap: (item) {
                        Navigator.of(context).push(
                          AchievementModalRoute(
                            achievementId: item.id!,
                            source: AchievementSourceEnum.home,
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: AppSpacing.sm),

            AnimatedBuilder(
              animation: startProvider,
              builder: (context, _) {
                if (startProvider.isLoading) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingBody,
                    ),
                    child: SizedBox(
                      height: 220,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }

                if (startProvider.error != null) return const SizedBox.shrink();
                if (startProvider.highlights.isEmpty) {
                  return const SizedBox.shrink();
                }

                return FarmHighlightCarouselWidget(
                  items: startProvider.highlights,
                  height: 200,
                  actionText: l10n.startScreenHighlightActionText,
                  onTap: (selectedItem) {
                    final typeEnum = TypeHighlightEnum.fromValue(
                      selectedItem.type,
                    );
                    if (typeEnum == null) return;

                    switch (typeEnum) {
                      case TypeHighlightEnum.pest:
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                LibraryPestScreen(pestId: selectedItem.id),
                          ),
                        );
                        break;
                      case TypeHighlightEnum.disease:
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LibraryDiseaseCropScreen(
                              diseaseCropId: selectedItem.id,
                            ),
                          ),
                        );
                        break;
                    }
                  },
                );
              },
            ),

            const SizedBox(height: AppSpacing.sm),

            AnimatedBuilder(
              animation: Listenable.merge([
                mainProvider,
                farmProvider,
                navProvider,
              ]),
              builder: (_, __) {
                return ToolsGridWidget(
                  services: mainProvider.serviceList,
                  onTap: (service) {
                    if (service.nameKey == AppServiceKey.climateMap.value) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MeteoblueScreen(),
                        ),
                      );
                      return;
                    }

                    if (service.nameKey == AppServiceKey.forecast.value) {
                      navProvider.setIndex(BottomNavigationEnum.forecast.index);
                      return;
                    }

                    if (service.nameKey == AppServiceKey.marketPrice.value) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MarketPriceScreen(),
                        ),
                      );
                      return;
                    }

                    if (service.nameKey == AppServiceKey.library.value) {
                      navProvider.setIndex(BottomNavigationEnum.library.index);
                      return;
                    }

                    if (service.nameKey == AppServiceKey.soilDescriptor.value) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SoilDescriptorScreen(),
                        ),
                      );
                      return;
                    }

                    if (service.nameKey == AppServiceKey.sowingCalendar.value) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SowingCalendarScreen(
                            farmId: farmProvider.selectedFarm?.farmId,
                          ),
                        ),
                      );
                      return;
                    }

                    if (service.nameKey == AppServiceKey.sowingDate.value) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SowingDateScreen(),
                        ),
                      );
                      return;
                    }

                    if (service.nameKey == AppServiceKey.riskScore.value) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RiskScoreScreen(),
                        ),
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

                    if (service.nameKey == AppServiceKey.resilience.value) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ResilienceScreen(),
                        ),
                      );
                      return;
                    }
                  },
                );
              },
            ),

            const SizedBox(height: AppSpacing.sm),

            // ====== Sliders ======
            AnimatedBuilder(
              animation: mainProvider,
              builder: (_, __) {
                return Column(
                  children: [
                    if (mainProvider.farmLivestockProductivity.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingBody,
                        ),
                        child: FarmLivestockProductivitySliderWidget(
                          onTap: (livestockId) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LibraryLivestockScreen(
                                  livestockId: livestockId,
                                ),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingBody,
                        ),
                        child: Text(
                          l10n.startScreenLivestockDiseasesCarouselLabel,
                          style: AppTextStyles.bodyMedium(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FarmLivestockHealthCarouselWidget(
                        onTap: (selectedItem) {
                          if (selectedItem.type ==
                              FarmLivestockHealthType.parasite.value) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LibraryLivestockParasiteScreen(
                                  parasiteLivestockId: selectedItem.id,
                                ),
                              ),
                            );
                          } else if (selectedItem.type ==
                              FarmLivestockHealthType.disease.value) {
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.paddingBody,
                        ),
                        child: FarmPasturePerformanceSliderWidget(
                          onTap: (pastureId) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    LibraryPastureScreen(pastureId: pastureId),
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
          ],
        ),
      ),
    );
  }
}
