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

  // --- Family Members ---

  Future<List<FamilyMemberModel>> getFamilyMembers() async {
    final response = await _dio.get('/family-members');
    return (response.data as List).map((e) => FamilyMemberModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<FamilyMemberModel> createFamilyMember(Map<String, dynamic> data) async {
    final response = await _dio.post('/family-members', data: data);
    return FamilyMemberModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<FamilyMemberModel> updateFamilyMember(String id, Map<String, dynamic> data) async {
    final response = await _dio.patch('/family-members/$id', data: data);
    return FamilyMemberModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteFamilyMember(String id) async {
    await _dio.delete('/family-members/$id');
  }

  // --- Service Packages ---

  Future<List<ServicePackageModel>> getServicePackages() async {
    final response = await _dio.get('/service-packages');
    return (response.data as List).map((e) => ServicePackageModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ServicePackageModel> getServicePackage(String id) async {
    final response = await _dio.get('/service-packages/$id');
    return ServicePackageModel.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Addresses ---

  Future<List<Map<String, dynamic>>> getAddresses() async {
    final response = await _dio.get('/addresses');
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createAddress(Map<String, dynamic> data) async {
    final response = await _dio.post('/addresses', data: data);
    return response.data as Map<String, dynamic>;
  }

  // --- Bookings ---

  Future<BookingModel> createBooking(Map<String, dynamic> data) async {
    final response = await _dio.post('/bookings', data: data);
    return BookingModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getBookings({int page = 1, int limit = 10}) async {
    final response = await _dio.get('/bookings', queryParameters: {'page': page, 'limit': limit});
    return response.data as Map<String, dynamic>;
  }

  Future<BookingModel> getBooking(String id) async {
    final response = await _dio.get('/bookings/$id');
    return BookingModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<String>> getAvailableSlots(String date) async {
    final response = await _dio.get('/bookings/available-slots', queryParameters: {'date': date});
    return (response.data as List).cast<String>();
  }

  Future<void> cancelBooking(String id, {String? reason}) async {
    await _dio.patch('/bookings/$id/cancel', data: {'reason': reason});
  }

  // --- Technician ---

  Future<List<BookingModel>> getTechnicianBookings(String date) async {
    final response = await _dio.get('/technician/bookings', queryParameters: {'date': date});
    return (response.data as List).map((e) => BookingModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> updateBookingStatus(String bookingId, String status, {String? note}) async {
    await _dio.patch('/technician/bookings/$bookingId/status', data: {'status': status, if (note != null) 'note': note});
  }

  // --- Payments ---

  Future<Map<String, dynamic>> createPayment(String method, String bookingId) async {
    final response = await _dio.post('/payments/$method', data: {'bookingId': bookingId});
    return response.data as Map<String, dynamic>;
  }

  // --- Notifications ---

  Future<Map<String, dynamic>> getNotifications({int page = 1, int limit = 20}) async {
    final response = await _dio.get('/notifications', queryParameters: {'page': page, 'limit': limit});
    return response.data as Map<String, dynamic>;
  }

  Future<void> markNotificationRead(String id) async {
    await _dio.patch('/notifications/$id/read');
  }

  Future<void> markAllNotificationsRead() async {
    await _dio.patch('/notifications/read-all');
  }

  Future<void> registerDevice(String fcmToken, {String? platform}) async {
    await _dio.post('/notifications/devices', data: {'fcmToken': fcmToken, if (platform != null) 'platform': platform});
  }

  // --- Lab Results ---

  Future<Map<String, dynamic>> getLabResults({int page = 1, int limit = 10}) async {
    final response = await _dio.get('/lab-results/me', queryParameters: {'page': page, 'limit': limit});
    return response.data as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getLabResultsByBooking(String bookingId) async {
    final response = await _dio.get('/lab-results/booking/$bookingId');
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  // --- Ratings ---

  Future<void> createRating({required String bookingId, required int score, String? comment}) async {
    await _dio.post('/ratings', data: {'bookingId': bookingId, 'score': score, if (comment != null) 'comment': comment});
  }

  // --- Account ---

  Future<void> deleteAccount() async {
    await _dio.delete('/users/me');
  }
}
