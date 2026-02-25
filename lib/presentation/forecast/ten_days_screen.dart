import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/utils/date_util.dart';
import 'package:v3_climatica_app/domain/models/forecast_ten_day_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/no_data_widget.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';
import 'package:v3_climatica_app/presentation/shared/models/line_series_input_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_line_chart_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/climatica_card_info_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_bar_chart_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/wind_gust_chart_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class TenDaysScreen extends StatefulWidget {
  const TenDaysScreen({super.key});

  @override
  State<TenDaysScreen> createState() => _TenDaysScreenState();
}

class _TenDaysScreenState extends State<TenDaysScreen> {
  late final ForecastProvider fp;

  @override
  void initState() {
    super.initState();
    fp = locator<ForecastProvider>();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final now = DateTime.now();
    final end = now.add(const Duration(days: 9));

    final String startDate = DateUtil.formatDate(now);
    final String endDate = DateUtil.formatDate(end);

    return AnimatedBuilder(
      animation: fp,
      builder: (_, __) {
        if (fp.tenDaysLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (fp.tenDaysStatus == ForecastStatus.noData ||
            fp.tenDaysStatus == ForecastStatus.noInternet ||
            fp.forecastTenDayModel == null) {
          return NoDataWidget(
            title: l10n.forecastNoDataTitle,
            message: l10n.forecastNoDataMessage,
            messageRetry: l10n.retry,
            onRetry: () => fp.loadTenDays(force: true),
          );
        }

        final rainCards = _buildRainCards(l10n);
        final tempCards = _buildTempCards(l10n);
        final soilCards = _buildSoilCards(l10n);
        final humidityCards = _buildHumidityCards(l10n);

        final String location = fp.departmentModel != null
            ? fp.departmentModel!.name
            : "";
        final String nameFarm = fp.farm?.name ?? "";

        return CustomScrollView(
          slivers: [
            // Info card
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardColor,
                    borderRadius: BorderRadius.circular(AppDimens.radius),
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
                          label: '${l10n.forecastScreenLocation}:',
                          value: location,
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

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: _buildCharts(fp.forecastTenDayModel!, l10n),
              ),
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
    return Row(
      children: [
        SvgPicture.asset(iconPath, width: 18, height: 18),
        const SizedBox(width: AppSpacing.sm),
        Text(title, style: AppTextStyles.bodyMediumBold()),
      ],
    );
  }

  Widget _infoRow({required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label ', style: AppTextStyles.bodyMediumBold()),
        Text(value, style: AppTextStyles.bodyMedium()),
      ],
    );
  }

  String toTwoDecimalsNoRound(num value) {
    final s = value.toString();
    if (!s.contains('.')) return '$s.00';

    final parts = s.split('.');
    final decimals = parts[1].padRight(2, '0');

    return '${parts[0]}.${decimals.substring(0, 2)}';
  }

  //build rain cards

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

  List<ClimateCardModel> _buildRainCards(AppLocalizations l10n) {
    return [
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenRainAccumulated,
        value:
            '${toTwoDecimalsNoRound(fp.forecastTenDayModel!.rain.accumulated)} mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenRainMin,
        value: '${toTwoDecimalsNoRound(fp.forecastTenDayModel!.rain.min)} mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenRainMax,
        value: '${toTwoDecimalsNoRound(fp.forecastTenDayModel!.rain.max)} mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
    ];
  }

  //build temp cards
  List<ClimateCardModel> _buildTempCards(AppLocalizations l10n) {
    return [
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenTemperatureAverage,
        value:
            '${toTwoDecimalsNoRound(fp.forecastTenDayModel!.temperature.mean)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenTemperatureMin,
        value:
            '${toTwoDecimalsNoRound(fp.forecastTenDayModel!.temperature.min)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenTemperatureMax,
        value:
            '${toTwoDecimalsNoRound(fp.forecastTenDayModel!.temperature.max)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
    ];
  }

  //build  soil cards
  List<ClimateCardModel> _buildSoilCards(AppLocalizations l10n) {
    return [
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenAvgDewPoint,
        value:
            '${toTwoDecimalsNoRound(fp.forecastTenDayModel!.temperature.dewPoint)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenAvgSoilTemperature,
        value:
            '${toTwoDecimalsNoRound(fp.forecastTenDayModel!.temperature.soil)}°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenAvgSoilHumidity,
        value: '${toTwoDecimalsNoRound(fp.forecastTenDayModel!.temperature.soil)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
    ];
  }

  //build humitity card
  List<ClimateCardModel> _buildHumidityCards(AppLocalizations l10n) {
    final humidity = fp.forecastTenDayModel!.humidity;

    return [
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenRelativeHumidityAvg,
        value: '${toTwoDecimalsNoRound(humidity.mean)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenRelativeHumidityMin,
        value: '${toTwoDecimalsNoRound(humidity.min)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
      ClimateCardModel(
        title: l10n.forecastScreenTeenScreenRelativeHumidityMax,
        value: '${toTwoDecimalsNoRound(humidity.max)} %',
        subTitle: l10n.forecastScreenPercentage,
      ),
    ];
  }

  //build charts
  Widget _buildCharts(ForecastTenDayModel model, AppLocalizations l10n) {
    final chart = model.charts.precipitationAccumulated;
    final prob = model.charts.precipitationProbability;
    final t = model.charts.temperature;
    final h = model.charts.humidity;
    final soilT = model.charts.soilTemperature;
    final soil = model.charts.soilMoisture;
    final wg = model.charts.windGust;

    final windRose = {
      'S': l10n.windCardinalS,
      'SS': l10n.windCardinalSS,
      'SSE': l10n.windCardinalSSE,
      'SSO': l10n.windCardinalSSO,
      'SO': l10n.windCardinalSO,
      'OSO': l10n.windCardinalOSO,
      'O': l10n.windCardinalO,
      'ONO': l10n.windCardinalONO,
      'NO': l10n.windCardinalNO,
      'NNO': l10n.windCardinalNNO,
      'N': l10n.windCardinalN,
      'NNE': l10n.windCardinalNNE,
      'NE': l10n.windCardinalNE,
      'ENE': l10n.windCardinalENE,
      'E': l10n.windCardinalE,
      'ESE': l10n.windCardinalESE,
      'SE': l10n.windCardinalSE,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //  Precipitation
        AppBarChart(
          title: l10n.forecastScreenCharPrecipitationTitle,
          unitLabel: l10n.forecastScreenCharPrecipitationUnit,
          legend: l10n.forecastScreenCharPrecipitationLegend,
          categories: chart.categories,
          values: chart.series.first.values,
          xAxisLabel: l10n.forecastScreenCharPrecipitationLabel,
        ),
        const SizedBox(height: AppSpacing.md),

        // Probality Precipitation
        AppLineChart(
          title: l10n.forecastScreenCharPrecipitationProbabilityTitle,
          unitLabel: l10n.forecastScreenCharPrecipitationProbabilityUnit,
          xAxisLabel: l10n.forecastScreenCharPrecipitationProbabilityLabel,
          categories: prob.categories,
          series: [
            LineSeriesInputModel(
              name: l10n.forecastScreenCharPrecipitationProbabilityLegend,
              values: prob.series.first.values,
            ),
          ],
          showDots: true,
          lineColors: const [Colors.green],
        ),
        const SizedBox(height: AppSpacing.md),

        // Temp
        AppLineChart(
          title: l10n.forecastScreenCharTemperatureTitle,
          unitLabel: l10n.forecastScreenCharTemperatureUnit,
          xAxisLabel: l10n.forecastScreenCharTemperatureLabel,
          categories: t.categories,
          series: h.series
              .map(
                (s) => LineSeriesInputModel(
                  name: _translateSeriesName(l10n, s.name),
                  values: s.values,
                ),
              )
              .toList(),
          showDots: true,
          lineColors: const [
            Colors.orange, // Max
            Colors.green, // Mean
            Colors.blueGrey, // Min
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // (WIND/GUST)
        AppWindGustChartWidget(
          title: l10n.forecastScreenCharWindTitle,
          unitLabel: l10n.forecastScreenCharWindUnit,
          yAxisLabel: l10n.forecastScreenCharWindYAxisLabel,
          categories: wg.categories,
          wind: wg.wind
              .map((e) => WindPoint(name: e.name, value: e.value))
              .toList(),
          gust: wg.gust
              .map((e) => WindPoint(name: e.name, value: e.value))
              .toList(),
          gustLegend: l10n.forecastScreenCharWindLegendGust,
          windLegend: l10n.forecastScreenCharWindLegendWind,
          windRose: windRose,
        ),
        const SizedBox(height: AppSpacing.md),

        // Humidiy
        AppLineChart(
          title: l10n.forecastScreenCharRelativeHumidityTitle,
          unitLabel: l10n.forecastScreenCharRelativeHumidityUnit,
          xAxisLabel: l10n.forecastScreenCharRelativeHumidityLabel,
          categories: h.categories,
          series: h.series
              .map(
                (s) => LineSeriesInputModel(
                  name: _translateSeriesName(l10n, s.name),
                  values: s.values,
                ),
              )
              .toList(),
          showDots: true,
          lineColors: const [
            Colors.orange, // Max
            Colors.green, // Mean
            Colors.blueGrey, // Min
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Temp Soil
        AppLineChart(
          title: l10n.forecastScreenCharSoilTemperatureTitle,
          unitLabel: l10n.forecastScreenCharSoilTemperatureUnit,
          xAxisLabel: l10n.forecastScreenCharSoilTemperatureLabel,
          categories: soilT.categories,
          series: [
            LineSeriesInputModel(
              name: l10n.forecastScreenCharSoilTemperatureLegend,
              values: soilT.series.first.values,
            ),
          ],
          showDots: true,
          lineColors: const [Colors.blueGrey],
        ),
        const SizedBox(height: AppSpacing.md),

        // Humidity Soil
        AppBarChart(
          title: l10n.forecastScreenCharSoilMoistureTitle,
          unitLabel: l10n.forecastScreenCharSoilMoistureUnit,
          legend: l10n.forecastScreenCharSoilMoistureLegend,
          categories: soil.categories,
          values: soil.series.first.values,
          xAxisLabel: l10n.forecastScreenCharSoilMoistureLabel,
        ),
      ],
    );
  }

  String _translateSeriesName(AppLocalizations l10n, String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'mean':
        return l10n.forecastScreenSeriesMean;
      case 'min':
        return l10n.forecastScreenSeriesMin;
      case 'max':
        return l10n.forecastScreenSeriesMax;
      case 'probability':
        return l10n.forecastScreenSeriesProbability;
      default:
        return raw;
    }
  }
}
