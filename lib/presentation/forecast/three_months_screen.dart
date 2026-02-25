import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/utils/date_util.dart';
import 'package:v3_climatica_app/domain/models/forecast_three_month_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/no_data_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';
import 'package:v3_climatica_app/presentation/shared/models/line_series_input_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_bar_chart_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_line_chart_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/climatica_card_info_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class ThreeMonthsScreen extends StatefulWidget {
  const ThreeMonthsScreen({super.key});

  @override
  State<ThreeMonthsScreen> createState() => _ThreeMonthsScreenState();
}

class _ThreeMonthsScreenState extends State<ThreeMonthsScreen> {
  late final ForecastProvider fp;

  @override
  void initState() {
    super.initState();
    fp = locator<ForecastProvider>();
  }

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

    final monthFull = <String>[
      l10n.monthJanuary,
      l10n.monthFebruary,
      l10n.monthMarch,
      l10n.monthApril,
      l10n.monthMay,
      l10n.monthJune,
      l10n.monthJuly,
      l10n.monthAugust,
      l10n.monthSeptember,
      l10n.monthOctober,
      l10n.monthNovember,
      l10n.monthDecember,
    ];

    final monthShort = <String>[
      l10n.monthJan,
      l10n.monthFeb,
      l10n.monthMar,
      l10n.monthApr,
      l10n.monthMayShort,
      l10n.monthJun,
      l10n.monthJul,
      l10n.monthAug,
      l10n.monthSep,
      l10n.monthOct,
      l10n.monthNov,
      l10n.monthDec,
    ];

    int addMonths(int month1to12, int offset) =>
        ((month1to12 - 1 + offset) % 12) + 1;

    return AnimatedBuilder(
      animation: fp,
      builder: (_, __) {
        if (fp.threeMonthsLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (fp.threeMonthsStatus == ForecastStatus.noData ||
            fp.threeMonthsStatus == ForecastStatus.noInternet ||
            fp.forecastThreeMonthModel == null) {
          return NoDataWidget(
            title: l10n.forecastNoDataTitle,
            message: l10n.forecastNoDataMessage,
            messageRetry: l10n.retry,
            onRetry: () => fp.loadThreeMonths(force: true),
          );
        }

        final model = fp.forecastThreeMonthModel!;
        final now = DateTime.now();
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 3, 0);

        final startDate = DateUtil.formatDate(start);
        final endDate = DateUtil.formatDate(end);

        // --- Analyzed period (Month1, Month2, Month3) ---
        final m1 = addMonths(now.month, 0);
        final m2 = addMonths(now.month, 1);
        final m3 = addMonths(now.month, 2);

        final analyzedPeriod =
            '${monthFull[m1 - 1]}, ${monthFull[m2 - 1]}, ${monthFull[m3 - 1]}';

        // --- Localize decennial categories (e.g. "1\nJan") using your i18n ---
        List<String> localizeDecennialCategories(List<String> categories) {
          return List.generate(categories.length, (i) {
            final raw = categories[i]; // e.g. "1\nJan"
            final parts = raw.split('\n');
            final decennial = parts.isNotEmpty ? parts[0] : raw;

            // 0..2 -> monthOffset 0, 3..5 -> 1, 6..8 -> 2
            final monthOffset = i ~/ 3;
            final monthNum = addMonths(now.month, monthOffset);
            final short = monthShort[monthNum - 1];

            return '$decennial\n$short';
          });
        }

        final rainCards = _buildRainCards(model, l10n);
        final tempCards = _buildTempCards(model, l10n);
        final humidityCards = _buildHumidityCards(model, l10n);
        final soilCards = _buildSoilCards(model, l10n);

        final pCats = localizeDecennialCategories(
          model.charts.precipitation.categories,
        );
        final tCats = localizeDecennialCategories(
          model.charts.temperature.categories,
        );
        final stCats = localizeDecennialCategories(
          model.charts.soilTemperature.categories,
        );
        final smCats = localizeDecennialCategories(
          model.charts.soilMoisture.categories,
        );

        final String nameFarm = fp.farm?.name ?? "";
        return CustomScrollView(
          slivers: [
            // Info Card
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
                    style: AppTextStyles.bodyMedium(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoRow(
                          label: '${l10n.forecastScreenNameFarm}:',
                          value: nameFarm,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _infoRow(
                          label: '${l10n.forecastScreenAnalyzedPeriod}:',
                          value: analyzedPeriod,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _infoRow(
                          label: '${l10n.forecastScreenStartDate}:',
                          value: startDate,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _infoRow(
                          label: '${l10n.forecastScreenEndDate}:',
                          value: endDate,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),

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
              sliver: SliverToBoxAdapter(
                child: _responsiveCardsGrid(rainCards),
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
              sliver: SliverToBoxAdapter(
                child: _responsiveCardsGrid(tempCards),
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
              sliver: SliverToBoxAdapter(
                child: _responsiveCardsGrid(humidityCards),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: _sectionHeader(
                  context,
                  iconPath: AppSvg.temperature,
                  title: l10n.forecastScreenTenScreenSoil,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.all(AppSpacing.listViewVerticalPadding),
              sliver: SliverToBoxAdapter(
                child: _responsiveCardsGrid(soilCards),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

            // --- CHARTS ---
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: _buildCharts(
                  model,
                  l10n,
                  precipitationCategories: pCats,
                  temperatureCategories: tCats,
                  soilTemperatureCategories: stCats,
                  soilMoistureCategories: smCats,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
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
    return Row(
      children: [
        SvgPicture.asset(iconPath, width: 18, height: 18),
        const SizedBox(width: AppSpacing.sm),
        Text(title, style: AppTextStyles.bodyMedium()),
      ],
    );
  }

  Widget _responsiveCardsGrid(List<ClimateCardModel> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        const spacing = 10.0;
        const columns = 3;

        final tileWidth = (width - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: tileWidth,
                child: ClimateInfoCardWidget(item: item),
              ),
          ],
        );
      },
    );
  }

  static Widget _infoRow({required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label ', style: AppTextStyles.bodyMediumBold()),
        Expanded(child: Text(value, style: AppTextStyles.bodyMedium())),
      ],
    );
  }

  List<ClimateCardModel> _buildRainCards(
    ForecastThreeMonthModel model,
    AppLocalizations l10n,
  ) {
    return [
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsRainAccumulated,
        value: '${toTwoDecimalsNoRound(model.rain.accumulated)} mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsRainMin,
        value: '${toTwoDecimalsNoRound(model.rain.minPerMonth)} mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsRainMax,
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
        title: l10n.forecastScreenThreeMonthsTemperatureAverage,
        value: '${toTwoDecimalsNoRound(model.temperature.mean)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsTemperatureMin,
        value: '${toTwoDecimalsNoRound(model.temperature.min)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsTemperatureMax,
        value: '${toTwoDecimalsNoRound(model.temperature.max)}°C',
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
        title: l10n.forecastScreenThreeMonthsRelativeHumidityAvg,
        value: '${toTwoDecimalsNoRound(model.humidity.mean)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsRelativeHumidityMin,
        value: '${toTwoDecimalsNoRound(model.humidity.min)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsRelativeHumidityMax,
        value: '${toTwoDecimalsNoRound(model.humidity.max)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
    ];
  }

  List<ClimateCardModel> _buildSoilCards(
    ForecastThreeMonthModel model,
    AppLocalizations l10n,
  ) {
    return [
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsSoilTemperatureAvg,
        value: '${toTwoDecimalsNoRound(model.temperature.soilMean)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsSoilTemperatureMin,
        value: '${toTwoDecimalsNoRound(model.temperature.soilMin)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsSoilTemperatureMax,
        value: '${toTwoDecimalsNoRound(model.temperature.soilMax)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsSoilHumidityAvg,
        value: '${toTwoDecimalsNoRound(model.humidity.soilMean)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsSoilHumidityMin,
        value: '${toTwoDecimalsNoRound(model.humidity.soilMin)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenThreeMonthsSoilHumidityMax,
        value: '${toTwoDecimalsNoRound(model.humidity.soilMax)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
    ];
  }

  Widget _buildCharts(
    ForecastThreeMonthModel model,
    AppLocalizations l10n, {
    required List<String> precipitationCategories,
    required List<String> temperatureCategories,
    required List<String> soilTemperatureCategories,
    required List<String> soilMoistureCategories,
  }) {
    final p = model.charts.precipitation;
    final t = model.charts.temperature;
    final soilT = model.charts.soilTemperature;
    final soilM = model.charts.soilMoisture;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Precipitation (BAR)
        SizedBox(
          height: 350,
          child: AppBarChart(
            title: l10n.forecastScreenCharPrecipitationTitle,
            unitLabel: l10n.forecastScreenCharPrecipitationUnit,
            legend: l10n.forecastScreenCharPrecipitationLegend,
            categories: precipitationCategories,
            values: p.series.first.values,
            xAxisLabel: l10n.forecastScreenCharPrecipitationLabel,
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Temperature (LINE)
        SizedBox(
          height: 350,
          child: AppLineChart(
            title: l10n.forecastScreenCharTemperatureTitle,
            unitLabel: l10n.forecastScreenCharTemperatureUnit,
            xAxisLabel: l10n.forecastScreenCharTemperatureLabel,
            categories: temperatureCategories,
            series: t.series
                .map(
                  (s) => LineSeriesInputModel(name: s.name, values: s.values),
                )
                .toList(),
            showDots: true,
            lineColors: const [Colors.green],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Soil Temperature (LINE)
        SizedBox(
          height: 350,
          child: AppLineChart(
            title: l10n.forecastScreenCharSoilTemperatureTitle,
            unitLabel: l10n.forecastScreenCharSoilTemperatureUnit,
            xAxisLabel: l10n.forecastScreenCharSoilTemperatureLabel,
            categories: soilTemperatureCategories,
            series: soilT.series
                .map(
                  (s) => LineSeriesInputModel(name: s.name, values: s.values),
                )
                .toList(),
            showDots: true,
            lineColors: const [Colors.blueGrey],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Soil Moisture (BAR)
        SizedBox(
          height: 350,
          child: AppBarChart(
            title: l10n.forecastScreenCharSoilMoistureTitle,
            unitLabel: l10n.forecastScreenCharSoilMoistureUnit,
            legend: l10n.forecastScreenCharSoilMoistureLegend,
            categories: soilMoistureCategories,
            values: soilM.series.first.values,
            xAxisLabel: l10n.forecastScreenCharSoilMoistureLabel,
          ),
        ),
      ],
    );
  }
}
