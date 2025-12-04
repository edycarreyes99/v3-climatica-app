import 'package:flutter_dotenv/flutter_dotenv.dart';

String buildMeteoblueHtmlUtil({
  required double lat,
  required double lng,
}) {
  final inventoryUrl = '${dotenv.env['BASE_URL'] ?? ''}meteoblue/inventory';
  final apiKey = dotenv.env['METEOBLUE_API_KEY']  ?? '';
  return """
      <html>
      <meta name='viewport' content='width=device-width, initial-scale=1.0'>
      <body style='background-color: white'>
      
      <script
      src="https://static.meteoblue.com/cdn/mapbox-gl-js/v1.11.1/mapbox-gl.js"
      integrity="sha512-v5PfWsWi47/AZBVL7WMNqdbM1OMggp9Ce408yX/X9wg87Kjzb1xqpO2Ul0Oue8Vl9kKOcwPM2MWWkTbUjRxZOg=="
      crossorigin="anonymous"
      ></script>
      
      <link
      rel="stylesheet"
      href="https://static.meteoblue.com/cdn/mapbox-gl-js/v1.11.1/mapbox-gl.css"
      integrity="sha512-xY1TAM00L9X8Su9zNuJ8nBZsGQ8IklX703iq4gWnsw6xCg+McrHXEwbBkNaWFHSqmf6e7BpxD6aJQLKAcsGSdA=="
      crossorigin="anonymous"
      >
      
      <script src="https://static.meteoblue.com/lib/maps-plugin/v0.x/maps-plugin.js"></script>
      
      <style>
      #mapContainer {
        height: 100%;
        width: 100%;
      }
      .logo-link {
        display: block;
        cursor: pointer;
      }
      .logo {
        width: 200px;
        opacity: 1;
        pointer-events: initial;
        transition: opacity 200ms;
      }
      .logo:hover {
        opacity: 1;
      }
      </style>
      
      <div id="mapContainer"></div>
      
      <script>
      const mapboxMap = new mapboxgl.Map({
        container: "mapContainer",
        center: [$lng, $lat],
        zoom: 15,
        minZoom: 0,
        language:"es",
        maxZoom: 10,
        hash: false,
        attributionControl: false,
        keyboard: false,
      });
      
      const getLogo = () => {
        const link = document.createElement('a');
        link.classList.add('logo-link', 'mbHideTooltip');
        mapboxMap.on('idle', function() {
          link.href = ""
        });
      
        const logo = document.createElement('img');
        logo.classList.add('logo');
        logo.src = 'https://farm.agroclimatica.com/vectors/logotipoClimatica.svg';
        link.appendChild(logo);
      
        return link;
      }
      
      const apiKey = "$apiKey";
      const inventoryUrl = "$inventoryUrl";
      
      new meteoblueMapsPlugin({
        mapboxMap: mapboxMap,
        inventory: inventoryUrl,
        apiKey: apiKey,
        canUseRestricted: true,
        content: { top: getLogo() },
      });
      </script>
      
      </body>
      </html>
      """;
}
