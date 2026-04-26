import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:cheks_core/cheks_core.dart';

/// Compact sparkline chart for dashboard metric cards
class MetricSparkline extends StatelessWidget {
  final List<HealthMetricModel> metrics;
  final String field;
  final Color? color;
  final double height;

  const MetricSparkline({
    super.key,
    required this.metrics,
    this.field = 'value',
    this.color,
    this.height = 40,
  });

  @override
  Widget build(BuildContext context) {
    if (metrics.length < 2) {
      return SizedBox(height: height);
    }

    final spots = metrics.reversed.toList().asMap().entries.map((entry) {
      final value = entry.value.value[field];
      return FlSpot(entry.key.toDouble(), (value as num).toDouble());
    }).toList();

    final lineColor = color ?? _colorFromEvaluation(metrics.first.evaluation);

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: lineColor,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: lineColor.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorFromEvaluation(MetricEvaluation? eval) {
    return eval?.color ?? const Color(0xFF2196F3);
  }
}
