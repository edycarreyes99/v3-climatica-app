import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:v3_climatica_app/presentation/shared/models/climatica_card_model.dart';

class ClimateInfoCardWidget extends StatelessWidget {
  final ClimateCardModel item;

  const ClimateInfoCardWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final hasTitle = item.title.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: hasTitle ? const Color(0xFFE9ECEF) : Colors.white, // gris suave
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Título
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFB45309), // naranja
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),

          // Unidad / valor
          if (item.value != null)
            Text(
              item.value!,
              style: const TextStyle(
                fontSize: 14,
                height: 1.2,
                color: Color(0xFF2F2F2F),
              ),
            ),

          // Icono svg por path
          if (item.iconPath != null)
            SizedBox(
              height: 25,
              width: 25,
              child: SvgPicture.asset(
                item.iconPath!,
                // si tus svgs ya vienen naranjas, no pongas colorFilter
                // si vienen negros y quieres teñirlos:
                // colorFilter: const ColorFilter.mode(Color(0xFFB45309), BlendMode.srcIn),
                fit: BoxFit.contain,
              ),
            ),

          // Subtítulo
          if (item.subTitle != null)
            Text(
              item.subTitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
            ),
        ],
      ),
    );
  }
}
