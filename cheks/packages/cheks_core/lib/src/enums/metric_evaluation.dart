import 'package:flutter/material.dart' show Color, Colors;

enum MetricEvaluation {
  good('good', 'Tốt'),
  warning('warning', 'Cảnh báo'),
  danger('danger', 'Nguy hiểm');

  const MetricEvaluation(this.apiValue, this.labelVi);

  final String apiValue;
  final String labelVi;

  static MetricEvaluation fromApi(String value) {
    return MetricEvaluation.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => MetricEvaluation.good,
    );
  }

  Color get color {
    switch (this) {
      case MetricEvaluation.good:
        return const Color(0xFF4CAF50);
      case MetricEvaluation.warning:
        return const Color(0xFFFFC107);
      case MetricEvaluation.danger:
        return const Color(0xFFF44336);
    }
  }
}
