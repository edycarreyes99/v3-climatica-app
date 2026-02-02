import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AppBarChart extends StatefulWidget {
  final String title;
  final String unitLabel;
  final String legend;

  final List<String> categories;
  final List<num> values;

  final String? xAxisLabel;

  final Color barColor;
  final double? maxYOverride;

  const AppBarChart({
    super.key,
    required this.title,
    required this.unitLabel,
    required this.legend,
    required this.categories,
    required this.values,
    this.xAxisLabel,
    this.barColor = Colors.orange,
    this.maxYOverride,
  });

  @override
  State<AppBarChart> createState() => _AppBarChartState();
}

class _AppBarChartState extends State<AppBarChart> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    final v = widget.values.map((e) => e.toDouble()).toList();

    final len = widget.categories.length < v.length
        ? widget.categories.length
        : v.length;

    final xCats = widget.categories.take(len).toList();
    final xVals = v.take(len).toList();

    final maxVal = xVals.isEmpty ? 1.0 : xVals.reduce((a, b) => a > b ? a : b);

    final maxY =
        widget.maxYOverride ?? (maxVal * 1.25).clamp(1.0, double.infinity);

    final displayVals = _enabled
        ? xVals
        : List<double>.filled(xVals.length, 0.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: AppTextStyles.bodyLargeBold(),
        ),
        const SizedBox(height: 2),
        Text(
          widget.unitLabel,
          style: AppTextStyles.bodyMedium(color: AppColors.muted),
        ),
        const SizedBox(height: 10),

        AspectRatio(
          aspectRatio: 1.9,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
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
                    reservedSize: 34,
                    getTitlesWidget: (value, meta) {
                      if (value % 1 != 0) return const SizedBox.shrink();
                      return Text(
                        value.toInt().toString(),
                        style: AppTextStyles.bodyMedium(),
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
                          style: AppTextStyles.bodyMedium(),
                        ),
                      );
                    },
                  ),
                ),
              ),

              barTouchData: BarTouchData(
                enabled: true,
                handleBuiltInTouches: true,
                touchTooltipData: BarTouchTooltipData(
                  tooltipBgColor: Colors.white,
                  tooltipRoundedRadius: 8,
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  tooltipMargin: 12,
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipItem:
                      (
                        BarChartGroupData group,
                        int groupIndex,
                        BarChartRodData rod,
                        int rodIndex,
                      ) {
                        return BarTooltipItem(
                          rod.toY.toStringAsFixed(0),
                          const TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            shadows: [
                              Shadow(
                                blurRadius: 2,
                                color: Colors.black26,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        );
                      },
                ),
              ),

              barGroups: List.generate(displayVals.length, (i) {
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: displayVals[i],
                      width: 12,
                      borderRadius: BorderRadius.zero,
                      color: _enabled
                          ? widget.barColor
                          : widget.barColor.withAlpha(0),
                    ),
                  ],
                );
              }),
            ),
            swapAnimationDuration: const Duration(milliseconds: 220),
            swapAnimationCurve: Curves.easeOut,
          ),
        ),

        if (widget.xAxisLabel != null &&
            widget.xAxisLabel!.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Center(
            child: Text(
              widget.xAxisLabel!,
              style: AppTextStyles.bodyMedium(),
            ),
          ),
        ],
        const SizedBox(height: 10),
        InkWell(
          onTap: () => setState(() => _enabled = !_enabled),
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: _enabled ? 1 : 0.45,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 14,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _enabled ? widget.barColor : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(widget.legend, style: AppTextStyles.bodyMedium()),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
