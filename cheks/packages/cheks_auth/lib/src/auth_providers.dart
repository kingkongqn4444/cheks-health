import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cheks_api/cheks_api.dart';
import 'auth_service.dart';
import 'auth_state.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(apiClient: ref.read(apiClientProvider));
});

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState()) {
    _checkAuth();
  }

  void _checkAuth() {
    if (_authService.isFirebaseAuthenticated) {
      state = state.copyWith(status: AuthStatus.authenticated);
    } else {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    await _authService.sendOtp(
      phoneNumber: phoneNumber,
      onCodeSent: (id) {
        state = state.copyWith(isLoading: false);
        onCodeSent(id);
      },
      onError: (error) {
        state = state.copyWith(isLoading: false, error: error);
      },
    );
  }

  Future<bool> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.verifyOtp(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Invalid OTP');
      return false;
    }
  }

  Future<void> register({
    required String fullName,
    required String phone,
    String? dateOfBirth,
    String? gender,
    String? province,
    String? district,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _authService.register(
        fullName: fullName,
        phone: phone,
        dateOfBirth: dateOfBirth,
        gender: gender,
        province: province,
        district: district,
      );
      state = state.copyWith(
        status: AuthStatus.authenticated,
        userId: result['userId'] as String,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> login() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _authService.login();
      state = state.copyWith(
        status: AuthStatus.authenticated,
        userId: result['userId'] as String,
        isLoading: false,
      );
    } catch (e) {
      // User verified via Firebase but not registered on backend
      state = state.copyWith(
        status: AuthStatus.needsProfile,
        isLoading: false,
      );
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
