import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  final String verificationId;

  const OtpVerifyScreen({super.key, required this.verificationId});

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    final code = _otpController.text.trim();
    if (code.length != 6) return;

    final auth = ref.read(authStateProvider.notifier);
    final success = await auth.verifyOtp(
      verificationId: widget.verificationId,
      smsCode: code,
    );

    if (!success || !mounted) return;

    // Try login first; if user doesn't exist backend-side, go to profile setup
    await auth.login();
    if (!mounted) return;

    final state = ref.read(authStateProvider);
    if (state.status == AuthStatus.authenticated) {
      context.go('/dashboard');
    } else {
      context.go('/profile-setup');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Xác thực OTP')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nhập mã OTP', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Mã xác thực 6 số đã được gửi đến điện thoại của bạn',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            CheksTextField(
              label: 'Mã OTP',
              hint: '000000',
              controller: _otpController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
            ),
            if (authState.error != null) ...[
              const SizedBox(height: 12),
              Text(authState.error!, style: const TextStyle(color: CheksColors.danger)),
            ],
            const SizedBox(height: 24),
            CheksButton(
              label: 'Xác nhận',
              isLoading: authState.isLoading,
              onPressed: _verifyOtp,
            ),
          ],
        ),
      ),
    );
  }
}
