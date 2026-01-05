import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/farm_weather_model.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class FarmForecastCardWidget extends StatelessWidget {
  final List<FarmModel> farms;
  final Map<int, FarmWeatherModel> weatherByFarmId;
  final String? Function(FarmModel farm, FarmWeatherModel? weather) locationBuilder;
  final void Function(FarmModel farm) onTapForecast;
  final String title;

  const FarmForecastCardWidget({
    super.key,
    required this.farms,
    required this.weatherByFarmId,
    required this.locationBuilder,
    required this.onTapForecast,
    this.title = 'Conoce el pronóstico del clima para tus parcelas',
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
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),

        // ✅ Más alto para que no corte
        SizedBox(
          height: 125,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: farms.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, index) {
              final farm = farms[index];
              final weather = weatherByFarmId[farm.farmId];
              final location = locationBuilder(farm, weather);

              final valueText = (weather != null)
                  ? '${weather.temperature.toStringAsFixed(1)}°C'
                  : '—';

              return _ClimateCard(
                farmName: farm.name,
                location: (location != null && location.trim().isNotEmpty)
                    ? location
                    : null,
                iconUrl: weather?.icon,
                valueText: valueText,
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
  final VoidCallback onTap;

  const _ClimateCard({
    required this.farmName,
    required this.location,
    required this.iconUrl,
    required this.valueText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: Container(
        width: 170, // ✅ igual RN
        height: 118, // ✅ igual RN
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardColor, // tu color final
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ---------- HEADER ----------
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    farmName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  if (location != null) ...[
                    const SizedBox(height: 2),
                    SizedBox(
                      width: 120,
                      child: Text(
                        location!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF2F80ED),
                          fontWeight: FontWeight.w600,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 6),

            // ---------- BODY ----------
            Row(
              children: [
                // Icono EXACTO como RN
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
                        style: const TextStyle(
                          fontSize: 23, // ✅ tamaño correcto
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4F4F4F),
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Ver pronóstico',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFF2994A),
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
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
    );
  }
}

class _WeatherIconOrSpace extends StatelessWidget {
  final String? iconUrl;

  const _WeatherIconOrSpace({required this.iconUrl});

  @override
  Widget build(BuildContext context) {
    const size = 60.0; // ✅ igual RN

    if (iconUrl == null || iconUrl!.trim().isEmpty) {
      return const SizedBox(width: size, height: size);
    }

    return SizedBox(
      width: size,
      height: size,
      child: Image.network(
        iconUrl!,
        fit: BoxFit.contain, // 👈 NO stretch
        errorBuilder: (_, __, ___) => const SizedBox(width: size, height: size),
      ),
    );
  }
}
