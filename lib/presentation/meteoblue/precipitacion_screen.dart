import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class PrecipitationMap extends StatelessWidget {
  final double lat;
  final double lon;

  const PrecipitationMap({super.key, required this.lat, required this.lon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mapa de Precipitación")),
      body: FlutterMap(
        options: MapOptions(
          center: LatLng(lat, lon),
          zoom: 10,
          maxZoom: 6,
          minZoom: 1,
        ),
        children: [
          // 🌍 Mapa base OSM
          TileLayer(
            urlTemplate: "http://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: 'com.climatica.app',
          ),

          // 🌧️ Capa Meteoblue precipitation XYZ
          TileLayer(
            urlTemplate:
                "http://192.168.1.7:3000/meteoblue/tiles/precipitation/{z}/{x}/{y}.png",
            tileProvider: NetworkTileProvider(),
          ),
        ],
      ),
    );
  }
}
