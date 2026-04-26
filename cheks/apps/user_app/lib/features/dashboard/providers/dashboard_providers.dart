import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cheks_core/cheks_core.dart';
import 'package:cheks_auth/cheks_auth.dart';

final latestMetricsProvider = FutureProvider<List<HealthMetricModel>>((ref) async {
  final apiClient = ref.read(apiClientProvider);
  return apiClient.getLatestMetrics();
});
