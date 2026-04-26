import 'package:dio/dio.dart';
import 'package:cheks_core/cheks_core.dart';
import 'auth_interceptor.dart';
import 'token_storage.dart';

class ApiClient {
  late final Dio _dio;
  final TokenStorage tokenStorage;

  ApiClient({
    String? baseUrl,
    TokenStorage? tokenStorage,
  }) : tokenStorage = tokenStorage ?? TokenStorage() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl ?? AppConstants.apiBaseUrl,
      connectTimeout: AppConstants.apiTimeout,
      receiveTimeout: AppConstants.apiTimeout,
      headers: {'Content-Type': 'application/json'},
    ));
    _dio.interceptors.add(AuthInterceptor(this.tokenStorage, _dio));
  }

  // --- Auth ---

  Future<Map<String, dynamic>> register({
    required String firebaseToken,
    required String phone,
    required String fullName,
    String? dateOfBirth,
    String? gender,
    String? province,
    String? district,
    String? email,
  }) async {
    final response = await _dio.post('/auth/register', data: {
      'firebaseToken': firebaseToken,
      'phone': phone,
      'fullName': fullName,
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
      if (gender != null) 'gender': gender,
      if (province != null) 'province': province,
      if (district != null) 'district': district,
      if (email != null) 'email': email,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login(String firebaseToken) async {
    final response = await _dio.post('/auth/login', data: {
      'firebaseToken': firebaseToken,
    });
    return response.data as Map<String, dynamic>;
  }

  // --- Users ---

  Future<UserModel> getProfile() async {
    final response = await _dio.get('/users/me');
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    final response = await _dio.patch('/users/me', data: data);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Health Metrics ---

  Future<Map<String, dynamic>> createHealthMetric({
    required String metricType,
    required Map<String, num> value,
    String? note,
    List<String>? tags,
    String? measuredAt,
  }) async {
    final response = await _dio.post('/health-metrics', data: {
      'metricType': metricType,
      'value': value,
      if (note != null) 'note': note,
      if (tags != null) 'tags': tags,
      if (measuredAt != null) 'measuredAt': measuredAt,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<List<HealthMetricModel>> getLatestMetrics() async {
    final response = await _dio.get('/health-metrics/latest');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => HealthMetricModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> queryHealthMetrics({
    String? metricType,
    String? from,
    String? to,
    List<String>? tags,
    int? limit,
    int? offset,
  }) async {
    final response = await _dio.get('/health-metrics', queryParameters: {
      if (metricType != null) 'metricType': metricType,
      if (from != null) 'from': from,
      if (to != null) 'to': to,
      if (tags != null) 'tags': tags,
      if (limit != null) 'limit': limit,
      if (offset != null) 'offset': offset,
    });
    return response.data as Map<String, dynamic>;
  }
}
