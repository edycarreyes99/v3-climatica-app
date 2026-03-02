import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/sowing_calendar_state_tab_enum.dart';
import 'package:v3_climatica_app/core/utils/date_util.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/presentation/farm-selector/farm_selector_screen.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/empty_farms_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/outline_card_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/selected_farm_info_widget.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/sowing_calendar_provider.dart';
import 'package:v3_climatica_app/presentation/sowing_calendar/add_sowing_calendar_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';

class SowingCalendarScreen extends StatefulWidget {
  final int? farmId;

  const SowingCalendarScreen({
    super.key,
    this.farmId,
  });

  @override
  State<SowingCalendarScreen> createState() => _SowingCalendarScreenState();
}

class _SowingCalendarScreenState extends State<SowingCalendarScreen> {
  late final SowingCalendarProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<SowingCalendarProvider>();
    provider.addListener(_providerListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      provider.fetchInitialData(
        initialFarmId: widget.farmId,
      );
    });
  }

  @override
  void dispose() {
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == SowingCalendarStateEnum.error) {
      notif.showSystemError(l10n.unexpectedErrorOccurredTryAgainLater);
    }

    setState(() {});
  }

  Future<void> _goToFarmScreen() async {
    final updated = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FarmFormScreen()),
    );

    if (updated != null && updated) {
      await locator<AppBootstrapper>().refreshMainData();
      await provider.fetchInitialData();
    }
  }

  Future<void> _openFarmSelector() async {
    final selectedId = await Navigator.of(context).push<int>(
      MaterialPageRoute(builder: (_) => const FarmSelectorScreen()),
    );

    if (selectedId != null) {
      provider.selectedFarmId = selectedId;
      await provider.fetchInitialData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppPageWidget(
      showAppBar: true,
      appBarTitle: l10n.sowingCalendarScreenTitle,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
      scroll: false,
      appBarActions: [
        IconButton(
          icon: const Icon(Icons.place_outlined),
          onPressed: _openFarmSelector,
        ),
      ],
      footerHeight: AppDimens.footerHeight,
      footerPadding: AppDimens.footerPadding,
      footer: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AddSowingCalendarScreen(
                  farmId: provider.selectedFarmId,
                ),
              ),
            );

            await provider.fetchInitialData();
          },
          child: Text(l10n.sowingCalendarNewPlanificationButtonLabel),
        ),
      ),
      child: AnimatedBuilder(
        animation: provider,
        builder: (context, _) {
          if (provider.status == SowingCalendarStateEnum.loadingInitialData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.farms.isEmpty) {
            return EmptyFarmsWidget(
              title: l10n.sowingCalendarEmptyFarmsTitle,
              description: l10n.sowingCalendarEmptyFarmsDescription,
              onAction: _goToFarmScreen,
            );
          }


          final filteredList = provider.filteredSowingCalendars;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.sm),
              SelectedFarmInfoWidget(
                farmName: provider.selectedFarm?.name ?? '',
                farmLocation: provider.departmentModel?.name ?? '',
                showDate: false,
              ),
              const SizedBox(height: AppSpacing.md),
              TabGroupWidget<SowingCalendarStateTabEnum>(
                showLabel: false,
                onSelectionChange: (value) =>
                    provider.selectedSowingCalendarStateTab = value,
                initialSelectedValue: provider.selectedSowingCalendarStateTab,
                children: [
                  TabGroupButtonWidget(
                    icon: AppIcons.list,
                    label: l10n.sowingCalendarCurrentSowingCalendarsTabLabel,
                    value: SowingCalendarStateTabEnum.current,
                  ),
                  TabGroupButtonWidget(
                    icon: AppIcons.clock,
                    label: l10n.sowingCalendarFinishedSowingCalendarsTabLabel,
                    value: SowingCalendarStateTabEnum.finished,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => provider.fetchInitialData(),
                  child: filteredList.isEmpty
                      ? ListView(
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
                          itemCount: filteredList.length,
                          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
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
                                      DateUtil.formatShortDate(item.registrationDate),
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
                                      Divider(),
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
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
