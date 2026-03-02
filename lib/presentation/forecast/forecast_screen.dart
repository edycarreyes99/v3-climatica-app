import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_button_widget.dart';
import 'package:v3_climatica_app/core/widgets/tab_group_widget.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm_form/farm_form_screen.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/main/navigation_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/empty_farms_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/farm_slider_selector_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

import 'today_screen.dart';
import 'ten_days_screen.dart';
import 'three_months_screen.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => ForecastScreenState();
}

class ForecastScreenState extends State<ForecastScreen>
    with SingleTickerProviderStateMixin {
  final navProvider = locator<NavigationProvider>();
  final farmProvider = locator<FarmProvider>();
  final forecastProvider = locator<ForecastProvider>();

  late final TabController _tabController;
  int? _lastFarmId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // listeners
    forecastProvider.addListener(_providerListener);
    navProvider.addListener(_maybeEnterForecast);
    farmProvider.addListener(_maybeEnterForecast);

    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeEnterForecast());
  }

  void _providerListener() {
    if (!mounted) return;

    final notif = locator<NotificationService>();
    final l10n = notif.l10n;

    final isNoInternet =
        forecastProvider.tenDaysStatus == ForecastStatus.noInternet ||
        forecastProvider.threeMonthsStatus == ForecastStatus.noInternet;

    if (isNoInternet && forecastProvider.shouldShowNoInternetPopup()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notif.showValidationError(
          title: l10n.noInternet,
          message: l10n.noInternetMessage,
          button: l10n.accept,
        );
      });
    }
  }

  @override
  void dispose() {
    navProvider.removeListener(_maybeEnterForecast);
    farmProvider.removeListener(_maybeEnterForecast);
    forecastProvider.removeListener(_providerListener);
    _tabController.dispose();
    super.dispose();
  }

  void _maybeEnterForecast() {
    if (!navProvider.isForecastVisible) return;

    final farm = farmProvider.selectedFarm;
    if (farm == null) return;

    if (_lastFarmId == farm.farmId) return;
    _lastFarmId = farm.farmId;

    _tabController.index = 0;
    forecastProvider.enterFarm(farm);
    if (mounted) setState(() {});
  }

  Future<void> _onGlobalRefresh() async {
    forecastProvider.refreshAllFireAndForget(clearOld: true);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  Future<void> _goToFarmScreen() async {
    final updated = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => FarmFormScreen()));

    if (updated != null && updated) {
      await locator<AppBootstrapper>().refreshMainData();

      final farm = farmProvider.selectedFarm;
      if (farm != null) {
        _tabController.index = 0;
        forecastProvider.enterFarm(farm, force: true);
        if (mounted) setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: Listenable.merge([
        navProvider,
        farmProvider,
        forecastProvider,
      ]),
      builder: (_, __) {
        final farm = farmProvider.selectedFarm;

        if (farm == null) {
          return EmptyFarmsWidget(
            title: l10n.forecastScreenNoFarmTitle,
            description: l10n.forecastScreenNoFarmMessage,
            onAction: _goToFarmScreen,
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingBody,
              ),
              child: FarmSliderSelectorWidget(
                onSelected: (_) {
                  final selected = farmProvider.selectedFarm;
                  if (selected == null) return;

                  forecastProvider.enterFarm(selected, force: true);

                  if (mounted) setState(() {});
                },
              ),
            ),

            const SizedBox(height: AppSpacing.sm),
            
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
                    label: l10n.forecastScreenTabToday,
                    value: 0,
                  ),
                  TabGroupButtonWidget<int>(
                    label: l10n.forecastScreenTabTenDays,
                    value: 1,
                  ),
                  TabGroupButtonWidget<int>(
                    label: l10n.forecastScreenTabThreeMonths,
                    value: 2,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _onGlobalRefresh,
                notificationPredicate: (notification) =>
                    notification.metrics.axis == Axis.vertical,
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    TodayScreen(),
                    TenDaysScreen(),
                    ThreeMonthsScreen(),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
