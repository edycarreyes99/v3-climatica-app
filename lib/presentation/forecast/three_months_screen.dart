import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/domain/helpers/date_helper.dart';
import 'package:v3_climatica_app/domain/models/forecast_three_month_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';
import 'package:v3_climatica_app/presentation/shared/models/line_series_input_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_bar_chart_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_line_chart_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/climatica_card_info_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class ThreeMonthsScreen extends StatelessWidget {
  const ThreeMonthsScreen({super.key});

  String toTwoDecimalsNoRound(num value) {
    final s = value.toString();
    if (!s.contains('.')) return '$s.00';
    final parts = s.split('.');
    final decimals = parts[1].padRight(2, '0');
    return '${parts[0]}.${decimals.substring(0, 2)}';
  }

  @override
  Widget build(BuildContext context) {
    final fp = locator<ForecastProvider>();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: fp,
      builder: (_, __) {
        if (fp.threeMonthsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (fp.threeMonthsError != null) {
          return Center(child: Text('${fp.threeMonthsError}'));
        }
        final model = fp.forecastThreeMonthModel;
        if (model == null) {
          return const SizedBox.shrink();
        }

        final location = fp.departmentModel != null
            ? fp.departmentModel!.name
            : "";

        // Period start/end from year + startMonth/endMonth
        final startDateTime = DateTime(model.year, model.startMonth, 1);
        final endDateTime = DateTime(model.year, model.endMonth + 1, 0);

        final startDate = DateHelper().formatDate(startDateTime);
        final endDate = DateHelper().formatDate(endDateTime);

        final rainCards = _buildRainCards(model, l10n);
        final tempCards = _buildTempCards(model, l10n);
        final humidityCards = _buildHumidityCards(model, l10n);

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

            // Info Card (same style as TenDays)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DefaultTextStyle(
                    style: theme.textTheme.bodyMedium!,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoRow(
                          label: '${l10n.forecastScreenLocation}:',
                          value: location,
                          theme: theme,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _infoRow(
                          label: '${l10n.forecastScreenStartDate}:',
                          value: startDate,
                          theme: theme,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _infoRow(
                          label: '${l10n.forecastScreenEndDate}:',
                          value: endDate,
                          theme: theme,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),

            // --- RAIN ---
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: _sectionHeader(
                  context,
                  iconPath: AppSvg.rain,
                  title: l10n.forecastScreenTenScreenRain,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.all(AppSpacing.listViewVerticalPadding),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      ClimateInfoCardWidget(item: rainCards[index]),
                  childCount: rainCards.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
              ),
            ),

            // --- TEMP ---
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: _sectionHeader(
                  context,
                  iconPath: AppSvg.temperature,
                  title: l10n.forecastScreenTenScreenTemperature,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.all(AppSpacing.listViewVerticalPadding),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      ClimateInfoCardWidget(item: tempCards[index]),
                  childCount: tempCards.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
              ),
            ),

            // --- HUMIDITY ---
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: _sectionHeader(
                  context,
                  iconPath: AppSvg.humidity,
                  title: l10n.forecastScreenTenScreenHumidity,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.all(AppSpacing.listViewVerticalPadding),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      ClimateInfoCardWidget(item: humidityCards[index]),
                  childCount: humidityCards.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

            // --- CHARTS ---
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(child: _buildCharts(model, l10n)),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          ],
        );
      },
    );
  }

  Widget _sectionHeader(
    BuildContext context, {
    required String iconPath,
    required String title,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SvgPicture.asset(iconPath, width: 18, height: 18),
        const SizedBox(width: AppSpacing.sm),
        Text(title, style: theme.textTheme.titleMedium),
      ],
    );
  }

  Widget _infoRow({
    required String label,
    required String value,
    required ThemeData theme,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label ',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }

  List<ClimateCardModel> _buildRainCards(
    ForecastThreeMonthModel model,
    AppLocalizations l10n,
  ) {
    return [
      ClimateCardModel(
        title: l10n.forecastScreenAccumulatedPrecipitation,
        value: '${toTwoDecimalsNoRound(model.rain.accumulated)} mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMinPrecipitation,
        value: '${toTwoDecimalsNoRound(model.rain.minPerMonth)} mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMaxPrecipitation,
        value: '${toTwoDecimalsNoRound(model.rain.maxPerMonth)} mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
    ];
  }

  List<ClimateCardModel> _buildTempCards(
    ForecastThreeMonthModel model,
    AppLocalizations l10n,
  ) {
    return [
      ClimateCardModel(
        title: l10n.forecastScreenAverageTemperature,
        value: '${toTwoDecimalsNoRound(model.temperature.mean)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMinTemperature,
        value: '${toTwoDecimalsNoRound(model.temperature.min)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMaxTemperature,
        value: '${toTwoDecimalsNoRound(model.temperature.max)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenAvgSoilTemperature,
        value: '${toTwoDecimalsNoRound(model.temperature.soilMean)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMinSoilTemperature,
        value: '${toTwoDecimalsNoRound(model.temperature.soilMin)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMaxSoilTemperature,
        value: '${toTwoDecimalsNoRound(model.temperature.soilMax)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
    ];
  }

  List<ClimateCardModel> _buildHumidityCards(
    ForecastThreeMonthModel model,
    AppLocalizations l10n,
  ) {
    return [
      ClimateCardModel(
        title: l10n.forecastScreenAvgRelativeHumidity,
        value: '${toTwoDecimalsNoRound(model.humidity.mean)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMinRelativeHumidity,
        value: '${toTwoDecimalsNoRound(model.humidity.min)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMaxRelativeHumidity,
        value: '${toTwoDecimalsNoRound(model.humidity.max)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenAvgSoilHumidity,
        value: '${toTwoDecimalsNoRound(model.humidity.soilMean)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMinSoilHumidity,
        value: '${toTwoDecimalsNoRound(model.humidity.soilMin)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenMaxSoilHumidity,
        value: '${toTwoDecimalsNoRound(model.humidity.soilMax)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
    ];
  }

  Widget _buildCharts(ForecastThreeMonthModel model, AppLocalizations l10n) {
    final p = model.charts.precipitation;
    final t = model.charts.temperature;
    final soilT = model.charts.soilTemperature;
    final soilM = model.charts.soilMoisture;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Precipitation (BAR)
        AppBarChart(
          title: l10n.forecastScreenCharPrecipitationTitle,
          unitLabel: l10n.forecastScreenCharPrecipitationUnit,
          legend: l10n.forecastScreenCharPrecipitationLegend,
          categories: p.categories,
          values: p.series.first.values,
          xAxisLabel: l10n.forecastScreenCharPrecipitationLabel,
        ),
        const SizedBox(height: AppSpacing.md),

        // Temperature (LINE)
        AppLineChart(
          title: l10n.forecastScreenCharTemperatureTitle,
          unitLabel: l10n.forecastScreenCharTemperatureUnit,
          xAxisLabel: l10n.forecastScreenCharTemperatureLabel,
          categories: t.categories,
          series: t.series
              .map((s) => LineSeriesInputModel(name: s.name, values: s.values))
              .toList(),
          showDots: true,
          lineColors: const [
            Colors.green, // if only 1 series, this is used
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Soil Temperature (LINE)
        AppLineChart(
          title: l10n.forecastScreenCharSoilTemperatureTitle,
          unitLabel: l10n.forecastScreenCharSoilTemperatureUnit,
          xAxisLabel: l10n.forecastScreenCharSoilTemperatureLabel,
          categories: soilT.categories,
          series: soilT.series
              .map((s) => LineSeriesInputModel(name: s.name, values: s.values))
              .toList(),
          showDots: true,
          lineColors: const [Colors.blueGrey],
        ),
        const SizedBox(height: AppSpacing.md),

        // Soil Moisture (BAR)
        AppBarChart(
          title: l10n.forecastScreenCharSoilMoistureTitle,
          unitLabel: l10n.forecastScreenCharSoilMoistureUnit,
          legend: l10n.forecastScreenCharSoilMoistureLegend,
          categories: soilM.categories,
          values: soilM.series.first.values,
          xAxisLabel: l10n.forecastScreenCharSoilMoistureLabel,
        ),
      ],
    );
  }
}
