import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/sowing_calendar_state_tab_enum.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/utils/date_util.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/empty_farms_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_slider_selector_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/outline_card_widget.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/add_sowing_calendar_screen.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/sowing_calendar_provider.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class SowingCalendarScreen extends StatefulWidget {
  final int? farmId;

  const SowingCalendarScreen({super.key, this.farmId});

  @override
  State<SowingCalendarScreen> createState() => _SowingCalendarScreenState();
}

class _SowingCalendarScreenState extends State<SowingCalendarScreen> {
  late final SowingCalendarProvider provider;
  final farmProvider = locator<FarmProvider>();

  int? _lastFarmIdLoaded;

  @override
  void initState() {
    super.initState();

    provider = locator<SowingCalendarProvider>();
    farmProvider.addListener(_farmListener);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      if (widget.farmId != null) {
        farmProvider.setSelectedFarmId(widget.farmId!);
      }

      await _loadFromSelectedFarm(force: true);
    });
  }

  @override
  void dispose() {
    farmProvider.removeListener(_farmListener);
    super.dispose();
  }

  void _farmListener() {
    final farmId = farmProvider.selectedFarm?.farmId;
    if (farmId == null) return;

    if (_lastFarmIdLoaded == farmId) return;

    // Fire and forget para evitar “tirones” (la lista se actualiza sola vía provider)
    _loadFromSelectedFarm();
  }

  Future<void> _loadFromSelectedFarm({bool force = false}) async {
    final farmId = farmProvider.selectedFarm?.farmId;
    if (farmId == null) return;

    if (!force && _lastFarmIdLoaded == farmId) return;

    _lastFarmIdLoaded = farmId;

    await provider.fetchInitialData(initialFarmId: farmId);
    
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (provider.status == SowingCalendarStateEnum.error) {
      locator<NotificationService>().showSystemError(
        l10n.unexpectedErrorOccurredTryAgainLater,
      );
    }
  }

  Future<void> _goToFarmScreen() async {
    final updated = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => FarmFormScreen()));

    if (updated != null && updated) {
      await locator<AppBootstrapper>().refreshMainData();
      await _loadFromSelectedFarm(force: true);
    }
  }

  Future<void> _goToAddPlanification() async {
    final farmId = farmProvider.selectedFarm?.farmId;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddSowingCalendarScreen(farmId: farmId),
      ),
    );

    await _loadFromSelectedFarm(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.sowingCalendarScreenTitle,
      padding: EdgeInsets.zero,
      scroll: false,
      appBarActions: const [],
      footerHeight: AppDimens.footerHeight,
      footerPadding: AppDimens.footerPadding,
      footer: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _goToAddPlanification,
          child: Text(l10n.sowingCalendarNewPlanificationButtonLabel),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.sm),
          AnimatedBuilder(
            animation: farmProvider,
            builder: (_, __) {
              if (farmProvider.farms.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingBody,
                  ),
                  child: EmptyFarmsWidget(
                    title: l10n.sowingCalendarEmptyFarmsTitle,
                    description: l10n.sowingCalendarEmptyFarmsDescription,
                    onAction: _goToFarmScreen,
                  ),
                );
              }

              final selectedFarm = farmProvider.selectedFarm;
              if (selectedFarm == null) {
                return const SizedBox(height: AppSpacing.lg * 2);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingBody,
                    ),
                    child: FarmSliderSelectorWidget(
                      onSelected: (farmId) {
                        _lastFarmIdLoaded = farmId;
                        provider.fetchInitialData(initialFarmId: farmId);
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingBody,
                    ),
                    child: TabGroupWidget<SowingCalendarStateTabEnum>(
                      showLabel: false,
                      initialSelectedValue:
                          provider.selectedSowingCalendarStateTab,
                      onSelectionChange: (value) {
                        provider.selectedSowingCalendarStateTab = value;
                      },
                      children: [
                        TabGroupButtonWidget(
                          icon: AppIcons.list,
                          label:
                              l10n.sowingCalendarCurrentSowingCalendarsTabLabel,
                          value: SowingCalendarStateTabEnum.current,
                        ),
                        TabGroupButtonWidget(
                          icon: AppIcons.clock,
                          label: l10n
                              .sowingCalendarFinishedSowingCalendarsTabLabel,
                          value: SowingCalendarStateTabEnum.finished,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),
                ],
              );
            },
          ),

          Expanded(
            child: AnimatedBuilder(
              animation: provider,
              builder: (context, _) {
                if (provider.status ==
                    SowingCalendarStateEnum.loadingInitialData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.status == SowingCalendarStateEnum.error) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.paddingBody,
                      ),
                      child: Text(
                        l10n.unexpectedErrorOccurredTryAgainLater,
                        style: AppTextStyles.bodyMedium(),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final filteredList = provider.filteredSowingCalendars;

                return RefreshIndicator(
                  onRefresh: () => _loadFromSelectedFarm(force: true),
                  child: filteredList.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.paddingBody,
                          ),
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.4,
                              child: Center(
                                child: Text(
                                  l10n.itemsNotFound,
                                  style: AppTextStyles.bodyMedium(),
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppDimens.paddingBody,
                            0,
                            AppDimens.paddingBody,
                            AppSpacing.lg,
                          ),
                          itemCount: filteredList.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final item = filteredList[index];
                            final crop = provider.allCrops.firstWhere(
                              (c) => c.cropId == item.cropId,
                            );

                            final sowingDate = DateTime.parse(item.sowingDate);

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      DateUtil.formatTimeAgo(
                                        item.registrationDate,
                                        l10n,
                                      ),
                                      style: AppTextStyles.bodyMedium(),
                                    ),
                                    Text(
                                      DateUtil.formatShortDate(
                                        item.registrationDate,
                                      ),
                                      style: AppTextStyles.bodyMedium(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                OutlinedCardWidget(
                                  borderColor: AppColors.primary,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 60,
                                            height: 60,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: AppColors.primary,
                                                width: 1.1,
                                              ),
                                            ),
                                            clipBehavior: Clip.hardEdge,
                                            child: CachedImageWidget(
                                              width: 60,
                                              height: 60,
                                              path: crop.iconUrl,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Text(
                                            crop.name,
                                            style:
                                                AppTextStyles.bodyMediumBold(),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.xxs),
                                      const Divider(),
                                      const SizedBox(height: AppSpacing.xxs),
                                      Row(
                                        children: [
                                          Text(
                                            '${l10n.sowingCalendarPlanneddDateLabel}:',
                                            style: AppTextStyles.bodyMedium(),
                                          ),
                                          const SizedBox(width: AppSpacing.xxs),
                                          Text(
                                            DateUtil.formatShortDate(
                                              sowingDate,
                                            ),
                                            style: AppTextStyles.bodyMedium(),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
