import '../enums/metric_type.dart';
import '../enums/metric_evaluation.dart';

class HealthMetricModel {
  final String id;
  final String userId;
  final MetricType metricType;
  final Map<String, dynamic> value;
  final MetricEvaluation? evaluation;
  final String? note;
  final List<String> tags;
  final DateTime measuredAt;

  const HealthMetricModel({
    required this.id,
    required this.userId,
    required this.metricType,
    required this.value,
    this.evaluation,
    this.note,
    this.tags = const [],
    required this.measuredAt,
  });

  factory HealthMetricModel.fromJson(Map<String, dynamic> json) {
    return HealthMetricModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      metricType: MetricType.fromApi(json['metricType'] as String),
      value: Map<String, dynamic>.from(json['value'] as Map),
      evaluation: json['evaluation'] != null
          ? MetricEvaluation.fromApi(json['evaluation'] as String)
          : null,
      note: json['note'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      measuredAt: DateTime.parse(json['measuredAt'] as String),
    );
  }

  /// Display value as formatted string
  String get displayValue {
    if (metricType.isCompound) {
      final sys = value['systolic'];
      final dia = value['diastolic'];
      return '$sys/$dia';
    }
    final val = value['value'];
    if (val is double) return val.toStringAsFixed(1);
    return val.toString();
  }

  /// Display value with unit
  String get displayWithUnit => '$displayValue ${metricType.unit}';
}
