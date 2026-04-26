enum MetricType {
  bloodPressure('blood_pressure', 'Huyết áp', 'mmHg'),
  heartRate('heart_rate', 'Nhịp tim', 'bpm'),
  bloodGlucose('blood_glucose', 'Đường huyết', 'mg/dL'),
  bmi('bmi', 'BMI', 'kg/m²'),
  cholesterol('cholesterol', 'Cholesterol', 'mg/dL'),
  temperature('temperature', 'Nhiệt độ', '°C');

  const MetricType(this.apiValue, this.labelVi, this.unit);

  final String apiValue;
  final String labelVi;
  final String unit;

  static MetricType fromApi(String value) {
    return MetricType.values.firstWhere((e) => e.apiValue == value);
  }

  /// Whether this metric has compound values (e.g., systolic/diastolic)
  bool get isCompound => this == MetricType.bloodPressure;

  /// Field names for the value JSON
  List<String> get fields {
    if (this == MetricType.bloodPressure) return ['systolic', 'diastolic'];
    return ['value'];
  }

  /// Vietnamese field labels
  Map<String, String> get fieldLabelsVi {
    if (this == MetricType.bloodPressure) {
      return {'systolic': 'Tâm thu', 'diastolic': 'Tâm trương'};
    }
    return {'value': labelVi};
  }
}
