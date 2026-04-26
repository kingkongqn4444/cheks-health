class AppConstants {
  AppConstants._();

  static const String appName = 'Cheks';
  static const String appVersion = '0.1.0';

  // API
  static const String apiBaseUrl = 'http://localhost:3000/api/v1';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Pagination
  static const int defaultPageSize = 20;

  // Limits
  static const int maxFamilyMembers = 10;
  static const int maxTagsPerMetric = 5;
  static const int maxNoteLength = 500;
}
