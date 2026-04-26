import 'package:flutter/material.dart';
import 'package:cheks_core/cheks_core.dart';
import 'package:cheks_ui/cheks_ui.dart';
import 'package:cheks_health_charts/cheks_health_charts.dart';

class MetricCard extends StatelessWidget {
  final HealthMetricModel metric;

  const MetricCard({super.key, required this.metric});

  @override
  Widget build(BuildContext context) {
    return CheksCard(
      onTap: () {
        // TODO: navigate to metric detail
      },
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(_iconForType(metric.metricType), size: 20, color: CheksColors.primary),
              if (metric.evaluation != null)
                MetricBadge(evaluation: metric.evaluation!, showLabel: false),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            metric.metricType.labelVi,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            metric.displayWithUnit,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: metric.evaluation?.color,
            ),
          ),
          const Spacer(),
          // Sparkline placeholder — needs history data
          SizedBox(
            height: 30,
            child: MetricSparkline(
              metrics: [metric], // Single point, will show empty
              field: metric.metricType.fields.first,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForType(MetricType type) {
    switch (type) {
      case MetricType.bloodPressure: return Icons.speed;
      case MetricType.heartRate: return Icons.monitor_heart;
      case MetricType.bloodGlucose: return Icons.water_drop;
      case MetricType.bmi: return Icons.accessibility_new;
      case MetricType.cholesterol: return Icons.science;
      case MetricType.temperature: return Icons.thermostat;
    }
  }
}
