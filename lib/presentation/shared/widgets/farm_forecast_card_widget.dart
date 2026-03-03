import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/farm_weather_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class FarmForecastCardWidget extends StatelessWidget {
  final List<FarmModel> farms;
  final Map<int, FarmWeatherModel> weatherByFarmId;
  final String? Function(FarmModel farm, FarmWeatherModel? weather)
  departamentName;

  final void Function(FarmModel farm) onTapForecast;
  final String title;
  final String accionText;

  const FarmForecastCardWidget({
    super.key,
    required this.farms,
    required this.weatherByFarmId,
    required this.departamentName,
    required this.onTapForecast,
    required this.title,
    required this.accionText,
  });

  @override
  Widget build(BuildContext context) {
    if (farms.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingBody,
          ),
          child: Text(title, style: AppTextStyles.bodyMedium()),
        ),
        const SizedBox(height: AppSpacing.xs),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingBody,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(farms.length, (index) {
              final farm = farms[index];
              final weather = weatherByFarmId[farm.farmId];
              final location = departamentName(farm, weather);

              final valueText = (weather != null)
                  ? '${weather.temperature.toStringAsFixed(1)}°C'
                  : '— °C';

              final locationText =
                  (location != null && location.trim().isNotEmpty)
                  ? location.trim()
                  : '${farm.latitude.toStringAsFixed(4)}, ${farm.longitude.toStringAsFixed(4)}';

              return Padding(
                padding: EdgeInsets.only(
                  right: index == farms.length - 1 ? 0 : AppSpacing.xs,
                ),
                child: _ClimateCard(
                  farmName: farm.name,
                  location: locationText,
                  iconUrl: weather?.icon,
                  valueText: valueText,
                  accionText: accionText,
                  onTap: () => onTapForecast(farm),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _ClimateCard extends StatelessWidget {
  final String farmName;
  final String? location;
  final String? iconUrl;
  final String valueText;
  final String accionText;
  final VoidCallback onTap;

  const _ClimateCard({
    required this.farmName,
    required this.location,
    required this.iconUrl,
    required this.valueText,
    required this.accionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radius),
        border: Border.all(color: Colors.black.withAlpha(5), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(1),
            blurRadius: 22,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(4),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 170, maxWidth: 170),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    farmName,
                    softWrap: true,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMediumBold(),
                  ),

                  if (location != null && location!.trim().isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      location!,
                      softWrap: true,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium().copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.xs),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _WeatherIconOrSpace(iconUrl: iconUrl),
                      const SizedBox(width: AppSpacing.xxs),
                      Expanded(
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            valueText,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.displayLarge(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xs),

                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      accionText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium(
                        color: AppColors.orange,
                      ).copyWith(decorationColor: AppColors.orange),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherIconOrSpace extends StatelessWidget {
  final String? iconUrl;

  const _WeatherIconOrSpace({required this.iconUrl});

  @override
  Widget build(BuildContext context) {
    const double size = 44.0;

    if (iconUrl == null || iconUrl!.trim().isEmpty) {
      return const SizedBox(width: size, height: size);
    }

    return SizedBox(
      width: size,
      height: size,
      child: CachedImageWidget(
        path: iconUrl!,
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}
