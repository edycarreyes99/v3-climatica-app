import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';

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

    mainProvider.addListener(_maybeEnterForecast);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeEnterForecast());
  }

  @override
  void dispose() {
    mainProvider.removeListener(_maybeEnterForecast);
    _tabController.dispose();
    super.dispose();
  }

  void _maybeEnterForecast() {
    if (!mainProvider.isForecastVisible) return;

    final farmId = mainProvider.selectedFarmId;
    if (farmId == null) return;

    if (_lastFarmId == farmId) return;
    _lastFarmId = farmId;

    _tabController.index = 0;
    forecastProvider.enterFarm(farmId);
  }

  Future<void> _onGlobalRefresh() async {
    forecastProvider.refreshAllFireAndForget(clearOld: true);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: Listenable.merge([mainProvider, forecastProvider]),
      builder: (_, __) {
        final farmId = mainProvider.selectedFarmId;

        if (farmId == null) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            TabBar(
              controller: _tabController,
              labelColor: colorScheme.primary,
              unselectedLabelColor: colorScheme.onSurfaceVariant,
              labelStyle: theme.textTheme.labelLarge,
              unselectedLabelStyle: theme.textTheme.labelLarge,
              tabs: [
                Tab(text: l10n.forecastScreenTabToday),
                Tab(text: l10n.forecastScreenTabTenDays),
                Tab(text: l10n.forecastScreenTabThreeMonths),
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
