import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/farm_weather_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 130,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: farms.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, index) {
              final farm = farms[index];
              final weather = weatherByFarmId[farm.farmId];
              final location = departamentName(farm, weather);

              final valueText = (weather != null)
                  ? '${weather.temperature.toStringAsFixed(1)}°C'
                  : '— °C';

              return _ClimateCard(
                farmName: farm.name,
                location: (location != null && location.trim().isNotEmpty)
                    ? location
                    : null,
                iconUrl: weather?.icon,
                valueText: valueText,
                accionText: accionText,
                onTap: () => onTapForecast(farm),
              );
            },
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
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 170,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        farmName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                      if (location != null) ...[
                        const SizedBox(height: 2),
                        SizedBox(
                          child: Text(
                            location!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall!.copyWith(
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  children: [
                    _WeatherIconOrSpace(iconUrl: iconUrl),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            valueText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.displayMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            accionText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall!.copyWith(
                              color: AppColors.orange,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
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
    const size = 60.0;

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
