import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/services/notification_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/farm/farm_screen.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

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
  final mainProvider = locator<MainProvider>();
  final forecastProvider = locator<ForecastProvider>();

  late final TabController _tabController;
  int? _lastFarmId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    forecastProvider.addListener(_providerListener);
    mainProvider.addListener(_maybeEnterForecast);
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
    mainProvider.removeListener(_maybeEnterForecast);
    _tabController.dispose();
    super.dispose();
  }

  void _maybeEnterForecast() {
    if (!mainProvider.isForecastVisible) return;

    final farmId = mainProvider.selectedFarm;
    if (farmId == null) return;

    if (_lastFarmId == farmId.farmId) return;
    _lastFarmId = farmId.farmId;

    _tabController.index = 0;
    forecastProvider.enterFarm(farmId);
  }

  Future<void> _onGlobalRefresh() async {
    forecastProvider.refreshAllFireAndForget(clearOld: true);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  Future<void> _goToFarmScreen(BuildContext context) async {
    final updated = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => FarmScreen()));

     if (updated != null && updated) {
      await locator<AppBootstrapper>().refreshMainData();
      final farmId = mainProvider.selectedFarm;
      if (farmId != null) {
        _tabController.index = 0;
        forecastProvider.enterFarm(farmId, force: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: Listenable.merge([mainProvider, forecastProvider]),
      builder: (_, __) {
        final farmId = mainProvider.selectedFarm;

        if (farmId == null) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(AppSvg.successIllustration),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.forecastScreenNoFarmTitle,
                    style: AppTextStyles.bodyLargeBold(),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.forecastScreenNoFarmMessage,
                    style: AppTextStyles.bodyMedium(),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () => _goToFarmScreen(context),
                      child: Text(l10n.forecastScreenAddFarmButton),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            TabBar(
              controller: _tabController,
              labelColor: colorScheme.primary,
              unselectedLabelColor: colorScheme.onSurfaceVariant,
              labelStyle: AppTextStyles.bodyMedium(),
              unselectedLabelStyle: AppTextStyles.bodyMedium(),
              tabs: [
                Tab(
                  child: Text(
                    l10n.forecastScreenTabToday,
                    style: AppTextStyles.bodyMedium(),
                  ),
                ),
                Tab(
                  child: Text(
                    l10n.forecastScreenTabTenDays,
                    style: AppTextStyles.bodyMedium(),
                  ),
                ),
                Tab(
                  child: Text(
                    l10n.forecastScreenTabThreeMonths,
                    style: AppTextStyles.bodyMedium(),
                  ),
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onGlobalRefresh,
                notificationPredicate: (notification) =>
                    notification.metrics.axis == Axis.vertical,
                child: TabBarView(
                  controller: _tabController,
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
