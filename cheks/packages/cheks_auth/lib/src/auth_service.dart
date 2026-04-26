import 'package:firebase_auth/firebase_auth.dart';
import 'package:cheks_api/cheks_api.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth;
  final ApiClient _apiClient;

  AuthService({
    FirebaseAuth? firebaseAuth,
    required ApiClient apiClient,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _apiClient = apiClient;

  /// Send OTP to phone number
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
  }) async {
    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (_) {},
      verificationFailed: (e) => onError(e.message ?? 'Verification failed'),
      codeSent: (verificationId, _) => onCodeSent(verificationId),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  /// Verify OTP and get Firebase credential
  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _firebaseAuth.signInWithCredential(credential);
  }

  /// Register with backend after Firebase auth
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String phone,
    String? dateOfBirth,
    String? gender,
    String? province,
    String? district,
    String? email,
  }) async {
    final idToken = await _firebaseAuth.currentUser?.getIdToken();
    if (idToken == null) throw Exception('No Firebase user');

    final result = await _apiClient.register(
      firebaseToken: idToken,
      phone: phone,
      fullName: fullName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      province: province,
      district: district,
      email: email,
    );

    await _apiClient.tokenStorage.saveTokens(
      accessToken: result['accessToken'] as String,
      refreshToken: result['refreshToken'] as String,
    );

    return result;
  }

  /// Login with existing account
  Future<Map<String, dynamic>> login() async {
    final idToken = await _firebaseAuth.currentUser?.getIdToken();
    if (idToken == null) throw Exception('No Firebase user');

    final result = await _apiClient.login(idToken);

    await _apiClient.tokenStorage.saveTokens(
      accessToken: result['accessToken'] as String,
      refreshToken: result['refreshToken'] as String,
    );

    return result;
  }

  /// Sign out from both Firebase and backend
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _apiClient.tokenStorage.clearTokens(),
    ]);
  }

  /// Check if user has active Firebase session
  bool get isFirebaseAuthenticated => _firebaseAuth.currentUser != null;
}
