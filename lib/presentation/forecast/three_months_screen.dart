import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';

class ThreeMonthsScreen extends StatelessWidget {
  const ThreeMonthsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fp = locator<ForecastProvider>();
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: fp,
      builder: (_, __) {
        if (fp.threeMonthsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (fp.threeMonthsError != null) {
          return Center(child: Text('${fp.threeMonthsError}'));
        }
        if (fp.threeMonthsData == null) {
          return const Center(child: Text(''));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [Text(l10n.forecastScreenTabThreeMonths)],
        );
      },
    );
  }
}
