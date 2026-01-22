import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/shared/models/line_series_input_model.dart';

class AppLineChart extends StatefulWidget {
  final String title;
  final String unitLabel;

  final List<String> categories;
  final List<LineSeriesInputModel> series;

  final double? minYOverride;
  final double? maxYOverride;

  final bool showDots;
  final List<Color>? lineColors;
  final String? xAxisLabel;

  const AppLineChart({
    super.key,
    required this.title,
    required this.unitLabel,
    required this.categories,
    required this.series,
    this.minYOverride,
    this.maxYOverride,
    this.showDots = true,
    this.lineColors,
    this.xAxisLabel,
  });

  @override
  State<AppLineChart> createState() => _AppLineChartState();
}

class _AppLineChartState extends State<AppLineChart> {
  late List<bool> _enabled;

  @override
  void initState() {
    super.initState();
    _enabled = List<bool>.filled(widget.series.length, true);
  }

  @override
  void didUpdateWidget(covariant AppLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.series.length != widget.series.length) {
      _enabled = List<bool>.filled(widget.series.length, true);
    }
  }

  double _niceStep(double raw) {
    if (raw <= 0) return 1;
    final exp = pow(10, (log(raw) / ln10).floor()).toDouble();
    final f = raw / exp;

    double nf;
    if (f <= 1) {
      nf = 1;
    } else if (f <= 2) {
      nf = 2;
    } else if (f <= 5) {
      nf = 5;
    } else {
      nf = 10;
    }

    return nf * exp;
  }

  double _floorTo(double v, double step) => (v / step).floorToDouble() * step;
  double _ceilTo(double v, double step) => (v / step).ceilToDouble() * step;

  @override
  Widget build(BuildContext context) {
    final int minLenBySeries = widget.series.isEmpty
        ? 0
        : widget.series.map((s) => s.values.length).reduce(min);

    final int len = min(widget.categories.length, minLenBySeries);
    final xCats = widget.categories.take(len).toList();

    final visible = <double>[];
    for (int i = 0; i < widget.series.length; i++) {
      if (!_enabled[i]) continue;
      visible.addAll(
        widget.series[i].values.take(len).map((e) => e.toDouble()),
      );
    }

    final bool hasVisible = visible.isNotEmpty;

    final double dataMin = hasVisible ? visible.reduce(min) : 0.0;
    final double dataMax = hasVisible ? visible.reduce(max) : 1.0;

    final double range = (dataMax - dataMin).abs();
    final double safeRange = range < 1 ? 1 : range;

    final double pad = max(1.0, safeRange * 0.10);

    double minY = widget.minYOverride ?? (dataMin - pad);
    double maxY = widget.maxYOverride ?? (dataMax + pad);

    final bool isPercent = widget.unitLabel.contains('%');
    if (isPercent) {
      minY = minY.clamp(0.0, 100.0);
      maxY = maxY.clamp(0.0, 100.0);
    }

    final double targetSteps = 5;
    final double rawStep = (maxY - minY) / targetSteps;
    final double step = _niceStep(rawStep);

    minY = _floorTo(minY, step);
    maxY = _ceilTo(maxY, step);

    if ((maxY - minY) < step) {
      maxY = minY + step;
    }

    final defaultColors = <Color>[
      Colors.orange,
      Colors.green,
      Colors.blueGrey,
      Colors.purple,
      Colors.teal,
    ];
    final colors = widget.lineColors ?? defaultColors;

    final lines = <LineChartBarData>[];
    for (int si = 0; si < widget.series.length; si++) {
      final s = widget.series[si];
      final vals = s.values.take(len).map((e) => e.toDouble()).toList();
      final baseColor = colors[si % colors.length];
      final isOn = _enabled[si];

      lines.add(
        LineChartBarData(
          isCurved: true,
          barWidth: 2,
          color: isOn ? baseColor : baseColor.withAlpha(0),
          dotData: FlDotData(
            show: widget.showDots && isOn,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 3.2,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: baseColor,
              );
            },
          ),
          belowBarData: BarAreaData(show: false),
          spots: List.generate(len, (i) => FlSpot(i.toDouble(), vals[i])),
        ),
      );
    }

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
        const SizedBox(height: 10),

        AspectRatio(
          aspectRatio: 1.9,
          child: LineChart(
            LineChartData(
              minY: minY,
              maxY: maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: step,
                getDrawingHorizontalLine: (value) =>
                    FlLine(color: Colors.grey.shade300, strokeWidth: 1),
              ),

              borderData: FlBorderData(
                show: true,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade400, width: 1),
                ),
              ),

              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    interval: step,
                    getTitlesWidget: (value, meta) {
                      final isInt =
                          (value - value.roundToDouble()).abs() < 0.0001;
                      final txt = isInt
                          ? value.toInt().toString()
                          : value.toStringAsFixed(1);

                      return Text(
                        txt,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      if (i < 0 || i >= xCats.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          xCats[i],
                          style: const TextStyle(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
              ),

              lineBarsData: lines,
              lineTouchData: LineTouchData(
                enabled: true,
                handleBuiltInTouches: true,
                touchTooltipData: LineTouchTooltipData(
                  tooltipBgColor: Colors.white, // ✅ white background
                  tooltipRoundedRadius: 8,
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  tooltipMargin: 12,
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final value = spot.y.toStringAsFixed(
                        0,
                      ); 
                      return LineTooltipItem(
                        value,
                        const TextStyle(
                          color: Colors.black, 
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        ),

        if ((widget.xAxisLabel ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Center(
            child: Text(
              widget.xAxisLabel!,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
          ),
        ],

        const SizedBox(height: 10),

        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: List.generate(widget.series.length, (i) {
            final s = widget.series[i];
            final c = colors[i % colors.length];
            final isOn = _enabled[i];

            return InkWell(
              onTap: () => setState(() => _enabled[i] = !_enabled[i]),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: isOn ? 1 : 0.45,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _legendIcon(c),
                    const SizedBox(width: 6),
                    Text(s.name, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _legendIcon(Color color, {double lineW = 26}) {
    return SizedBox(
      width: lineW,
      height: 14,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.center,
              child: Container(height: 2, color: color),
            ),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: color, width: 2),
            ),
          ),
        ],
      ),
    );
  }
}
