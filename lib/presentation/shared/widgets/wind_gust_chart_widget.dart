import 'dart:math';
import 'package:flutter/material.dart';

class WindPoint {
  final String name; // cardinal (ej: "SSO", "S", "E", "OSO")
  final num value;
  const WindPoint({required this.name, required this.value});
}

/// Normaliza cardinal: trim + uppercase.
/// (✅ ya NO reemplaza W->O)
String _normalizeCardinal(String c) => c.trim().toUpperCase();

/// Construye el subtítulo tipo:
/// "SSO: Sur suroeste, SO: Suroeste, OSO: Oeste suroeste"
///
/// ✅ Ahora recibe windRose como parámetro
/// ✅ Y también cuántos items máximo querés mostrar
String buildWindSubtitleFromSeries({
  required List<WindPoint> wind,
  required List<WindPoint> gust,
  required Map<String, String> windRose,
  int maxItems = 3,
}) {
  final freq = <String, int>{};

  void addCard(String raw) {
    final c = _normalizeCardinal(raw);
    if (c.isEmpty) return;
    freq[c] = (freq[c] ?? 0) + 1;
  }

  for (final p in wind) addCard(p.name);
  for (final p in gust) addCard(p.name);

  // Ordenar por frecuencia desc
  final sorted = freq.keys.toList()
    ..sort((a, b) => (freq[b] ?? 0).compareTo(freq[a] ?? 0));

  // Tomar top N
  final selected = sorted.take(maxItems).toList();

  return selected
      .map((c) {
        final desc = windRose[c];
        if (desc == null || desc.trim().isEmpty) return '';
        return '$c: $desc';
      })
      .where((s) => s.isNotEmpty)
      .join(', ');
}

class AppWindGustChartWidget extends StatefulWidget {
  final String title;       // "Winds" / "Vientos"
  final String unitLabel;   // "Kilometers per hour (km/h)"
  final String yAxisLabel;  // "Decennial dates" / "Fechas de la decena"

  final List<String> categories; // ["19","20"...]
  final List<WindPoint> wind;    // valores + cardinal por día
  final List<WindPoint> gust;    // valores + cardinal por día

  /// ✅ Nuevo: diccionario cardinal -> descripción
  /// Ej: {"SSO":"Sur suroeste", "S":"Sur", ...}
  final Map<String, String> windRose;

  /// ✅ Nuevo: cuántos elementos mostrar en el subtítulo
  final int subtitleMaxItems;

  final Color gustColor;
  final Color windColor;

  final String gustLegend; // "Gust" / "Ráfaga"
  final String windLegend; // "Wind" / "Viento"

  const AppWindGustChartWidget({
    super.key,
    required this.title,
    required this.unitLabel,
    required this.yAxisLabel,
    required this.categories,
    required this.wind,
    required this.gust,
    required this.windRose,
    this.subtitleMaxItems = 3,
    this.gustColor = const Color(0xFFE6953A),
    this.windColor = const Color(0xFF245A63),
    required this.gustLegend,
    required this.windLegend,
  });

  @override
  State<AppWindGustChartWidget> createState() => _AppWindGustChartWidgetState();
}

class _AppWindGustChartWidgetState extends State<AppWindGustChartWidget> {
  bool showGust = true;
  bool showWind = true;

  @override
  Widget build(BuildContext context) {
    final len = [
      widget.categories.length,
      widget.wind.length,
      widget.gust.length,
    ].reduce(min);

    final cats = widget.categories.take(len).toList();
    final wind = widget.wind.take(len).toList();
    final gust = widget.gust.take(len).toList();

    final nothingSelected = !showWind && !showGust;

    final subtitle = buildWindSubtitleFromSeries(
      wind: showWind ? wind : const [],
      gust: showGust ? gust : const [],
      windRose: widget.windRose,
      maxItems: widget.subtitleMaxItems,
    );

    double maxVal = 1.0;
    for (int i = 0; i < len; i++) {
      final a = showWind ? wind[i].value.toDouble() : 0.0;
      final b = showGust ? gust[i].value.toDouble() : 0.0;
      final m = max(a, b);
      if (m > maxVal) maxVal = m;
    }
    maxVal = max(maxVal, 1.0);
    final maxX = maxVal * 1.35;

    const rowHeight = 30.0;
    const rowPadding = 12.0;
    final chartRowsHeight = len * (rowHeight + rowPadding);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          widget.unitLabel,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],

        const SizedBox(height: 10),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeOut,
          child: Row(
            key: ValueKey('$showWind-$showGust'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 26,
                height: chartRowsHeight.toDouble(),
                child: Center(
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      widget.yAxisLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final width = c.maxWidth;

                    return Column(
                      children: List.generate(len, (idx) {
                        final i = len - 1 - idx; // 28 arriba

                        return _WindGustRow(
                          width: width,
                          maxX: maxX,
                          day: cats[i],

                          showGust: showGust,
                          showWind: showWind,

                          gustCardinal: _normalizeCardinal(gust[i].name),
                          gustValue: gust[i].value.toDouble(),

                          windCardinal: _normalizeCardinal(wind[i].name),
                          windValue: wind[i].value.toDouble(),

                          gustColor: widget.gustColor,
                          windColor: widget.windColor,
                        );
                      }),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),
        Row(
          children: [
            _LegendToggle(
              color: widget.gustColor,
              text: widget.gustLegend,
              enabled: showGust,
              onTap: () => setState(() => showGust = !showGust),
            ),
            const SizedBox(width: 18),
            _LegendToggle(
              color: widget.windColor,
              text: widget.windLegend,
              enabled: showWind,
              onTap: () => setState(() => showWind = !showWind),
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendToggle extends StatelessWidget {
  final Color color;
  final String text;
  final bool enabled;
  final VoidCallback onTap;

  const _LegendToggle({
    required this.color,
    required this.text,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final boxColor = enabled ? color : Colors.grey.shade300;
    final textColor = enabled ? Colors.black : Colors.grey.shade600;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: enabled ? 1 : 0.5,
          child: Row(
            children: [
              Container(
                width: 14,
                height: 10,
                decoration: BoxDecoration(
                  color: boxColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(text, style: TextStyle(fontSize: 12, color: textColor)),
            ],
          ),
        ),
      ),
    );
  }
}

class _WindGustRow extends StatelessWidget {
  final double width;
  final double maxX;
  final String day;

  final bool showGust;
  final bool showWind;

  final String gustCardinal;
  final double gustValue;

  final String windCardinal;
  final double windValue;

  final Color gustColor;
  final Color windColor;

  const _WindGustRow({
    required this.width,
    required this.maxX,
    required this.day,
    required this.showGust,
    required this.showWind,
    required this.gustCardinal,
    required this.gustValue,
    required this.windCardinal,
    required this.windValue,
    required this.gustColor,
    required this.windColor,
  });

  @override
  Widget build(BuildContext context) {
    double toPx(double v) => maxX <= 0 ? 0 : (v / maxX) * width;

    final gustW = toPx(gustValue);
    final windW = toPx(windValue);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              day,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
            ),
          ),
          const SizedBox(width: 10),

          Expanded(
            child: SizedBox(
              height: 30,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _VerticalGridPainter()),
                  ),

                  // Gust (arriba)
                  Positioned(
                    top: 0,
                    left: 0,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      width: showGust ? gustW : 0,
                      height: 12,
                      color: gustColor,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: gustW + 6,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 160),
                      opacity: showGust ? 1 : 0,
                      child: _SmallLabel(
                        value: gustValue.toInt(),
                        cardinal: gustCardinal,
                      ),
                    ),
                  ),

                  // Wind (abajo)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      width: showWind ? windW : 0,
                      height: 12,
                      color: windColor,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: windW + 6,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 160),
                      opacity: showWind ? 1 : 0,
                      child: _SmallLabel(
                        value: windValue.toInt(),
                        cardinal: windCardinal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallLabel extends StatelessWidget {
  final int value;
  final String cardinal;

  const _SmallLabel({required this.value, required this.cardinal});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        ),
        Text(
          cardinal,
          style: const TextStyle(fontSize: 10),
        ),
      ],
    );
  }
}

class _VerticalGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    const divisions = 5;
    for (int i = 1; i <= divisions; i++) {
      final x = (size.width / (divisions + 1)) * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
