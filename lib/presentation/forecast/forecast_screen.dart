import 'package:flutter/material.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';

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

    // solo cambios globales (finca / bottom nav)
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
    // no cargar si no está visible forecast
    if (!mainProvider.isForecastVisible) return;

    final farmId = mainProvider.selectedFarmId;
    if (farmId == null) return;

    // ✅ NO recargar por cambiar tab interno
    if (_lastFarmId == farmId) return;
    _lastFarmId = farmId;

    // opcional: al cambiar finca, volver a HOY
    _tabController.index = 0;

    // ✅ dispara 3 requests separadas (hoy/10d/3m) desde el provider
    forecastProvider.enterFarm(farmId);
  }

  Future<void> _onGlobalRefresh() async {
    // ✅ esto evita “hold infinito” SIEMPRE
    try {
      await forecastProvider.refreshAll().timeout(const Duration(seconds: 15));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo actualizar. Intenta de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([mainProvider, forecastProvider]),
      builder: (_, __) {
        final farmId = mainProvider.selectedFarmId;

        if (farmId == null) {
          return const Center(
            child: Text('Selecciona una finca para ver el pronóstico.'),
          );
        }

        return Column(
          children: [
            const SizedBox(height: 8),

            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Hoy'),
                Tab(text: '10 días'),
                Tab(text: '3 meses'),
              ],
            ),

            // ✅ Refresh global (en ForecastScreen)
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onGlobalRefresh,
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
