import 'package:flutter/material.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';

class ThreeMonthsScreen extends StatelessWidget {
  const ThreeMonthsScreen({super.key});

   @override
  Widget build(BuildContext context) {
    final fp = locator<ForecastProvider>();

    return AnimatedBuilder(
      animation: fp,
      builder: (_, __) {
        if (fp.tenDaysLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (fp.threeMonthsError != null) {
          return Center(child: Text('Error 3 meses: ${fp.threeMonthsError}'));
        }
        if (fp.threeMonthsData == null) {
          return const Center(child: Text('Sin datos 3 meses.'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('3 meses: ${fp.threeMonthsData.toString()}'),
          ],
        );
      },
    );
  }
}
