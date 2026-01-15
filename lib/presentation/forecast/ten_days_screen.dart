import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/domain/helpers/date_helper.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/forecast/forecast_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/climatica_card_info_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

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
    // Si querés disparar carga acá (si no se hace al cambiar de tab):
    // WidgetsBinding.instance.addPostFrameCallback((_) => fp.loadTenDays());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final String location = fp.departmentModel != null
        ? fp.departmentModel!.name
        : "";
    final now = DateTime.now();
    final end = now.add(const Duration(days: 9));

    final String startDate = DateHelper().formatDate(now);
    final String endDate = DateHelper().formatDate(end);

    final rainCards = _buildRainCards(l10n);
    final tempCards = _buildTempCards(l10n);

    return AnimatedBuilder(
      animation: fp,
      builder: (_, __) {
        if (fp.tenDaysLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (fp.tenDaysError != null) {
          return Center(child: Text('${fp.tenDaysError}'));
        }
        if (fp.tenDaysData == null) {
          return const SizedBox.shrink();
        }

        return CustomScrollView(
          slivers: [
            // Header spacing
            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

            // Info card (Ubicación + fechas)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingBody),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DefaultTextStyle(
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: colorScheme.onSurface,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoRow(
                          label: '${l10n.forecastScreenLocation}:',
                          value: location,
                          theme: theme,
                          colorScheme: colorScheme,
                        ),
                        const SizedBox(height: 6),
                        _infoRow(
                          label: '${l10n.forecastScreenStartDate}:',
                          value: startDate,
                          theme: theme,
                          colorScheme: colorScheme,
                        ),
                        const SizedBox(height: 6),
                        _infoRow(
                          label: '${l10n.forecastScreenEndDate}:',
                          value: endDate,
                          theme: theme,
                          colorScheme: colorScheme,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),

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
                  childAspectRatio: 0.70,
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),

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
                  childAspectRatio: 0.70,
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),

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
                      ClimateInfoCardWidget(item: tempCards[index]),
                  childCount: tempCards.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.70,
                ),
              ),
            ),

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
        SvgPicture.asset(
          iconPath,
          width: 18,
          height: 18,
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          title,
          style: theme.textTheme.titleMedium
        ),
      ],
    );
  }

  Widget _infoRow({
    required String label,
    required String value,
    required ThemeData theme,
    required ColorScheme colorScheme,
  }) {
    return RichText(
      text: TextSpan(
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
        children: [
          TextSpan(
            text: '$label ',
            style: theme.textTheme.bodyMedium,
          ),
          TextSpan(
            text: value,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  // Cards de lluvia (texto/unidades igual a tu estilo de Today)
  List<ClimateCardModel> _buildRainCards(AppLocalizations l10n) {
    return [
      ClimateCardModel(
        title: l10n
            .forecastScreenAccumulatedPrecipitation, // si no existe, cambiá por string
        value: '10 mm', 
        subTitle: l10n.forecastScreenMillimeters,
      ),
      ClimateCardModel(
        title: l10n
            .forecastScreenMinPrecipitation, // si no existe, cambiá por string
        value: '20 mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
      ClimateCardModel(
        title: l10n
            .forecastScreenMaxPrecipitation,
        value: '80 mm',
        subTitle: l10n.forecastScreenMillimeters,
      ),
    ];
  }

  List<ClimateCardModel> _buildTempCards(AppLocalizations l10n) {
    return [
      ClimateCardModel(
        title: l10n
            .forecastScreenAverageTemperature, 
        value: '°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n
            .forecastScreenMinTemperature, 
        value: '°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n
            .forecastScreenMaxTemperature,
        value: '°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title:
            l10n.forecastScreenAvgDewPoint, 
        value: '°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      ),
      ClimateCardModel(
        title: l10n
            .forecastScreenAvgSoilTemperature, 
        value: '°C',
        subTitle: l10n.forecastScreenDegreesCentigrade,
      )
    ];
  }
}
