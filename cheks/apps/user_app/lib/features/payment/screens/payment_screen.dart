import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final String bookingId;
  final double amount;

  const PaymentScreen({super.key, required this.bookingId, required this.amount});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String _selectedMethod = 'vietqr';
  bool _isProcessing = false;
  String? _qrCodeUrl;

  String get _formattedAmount {
    return widget.amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Future<void> _pay() async {
    setState(() => _isProcessing = true);
    try {
      final api = ref.read(apiClientProvider);

      if (_selectedMethod == 'vietqr') {
        final result = await api.createPayment('vietqr', widget.bookingId);
        setState(() => _qrCodeUrl = result['qrCodeUrl'] as String?);
      } else if (_selectedMethod == 'momo') {
        final result = await api.createPayment('momo', widget.bookingId);
        final payUrl = result['payUrl'] as String?;
        if (payUrl != null && mounted) {
          // In production: launch MoMo via url_launcher
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đang chuyển đến MoMo...')),
          );
        }
      } else {
        // COD
        await api.createPayment('cod', widget.bookingId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đặt lịch thành công! Thanh toán khi kỹ thuật viên đến.')),
          );
          context.go('/dashboard');
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount display
            CheksCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tổng thanh toán', style: Theme.of(context).textTheme.titleMedium),
                  Text('${_formattedAmount}đ',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: CheksColors.primary)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text('Phương thức thanh toán', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),

            _PaymentMethodTile(
              icon: Icons.qr_code_2,
              label: 'VietQR (Chuyển khoản)',
              subtitle: 'Quét QR để thanh toán qua ngân hàng',
              selected: _selectedMethod == 'vietqr',
              onTap: () => setState(() { _selectedMethod = 'vietqr'; _qrCodeUrl = null; }),
            ),
            const SizedBox(height: 8),
            _PaymentMethodTile(
              icon: Icons.account_balance_wallet,
              label: 'Ví MoMo',
              subtitle: 'Thanh toán qua ví điện tử MoMo',
              selected: _selectedMethod == 'momo',
              onTap: () => setState(() { _selectedMethod = 'momo'; _qrCodeUrl = null; }),
            ),
            const SizedBox(height: 8),
            _PaymentMethodTile(
              icon: Icons.payments_outlined,
              label: 'Thanh toán khi nhận (COD)',
              subtitle: 'Trả tiền mặt cho kỹ thuật viên',
              selected: _selectedMethod == 'cod',
              onTap: () => setState(() { _selectedMethod = 'cod'; _qrCodeUrl = null; }),
            ),

            // QR Code display
            if (_qrCodeUrl != null) ...[
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    Text('Quét mã QR để thanh toán', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: CheksColors.border),
                      ),
                      child: Image.network(_qrCodeUrl!, width: 200, height: 200),
                    ),
                    const SizedBox(height: 8),
                    Text('Số tiền: ${_formattedAmount}đ', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],

            const Spacer(),
            CheksButton(
              label: _qrCodeUrl != null ? 'Tôi đã thanh toán' : 'Thanh toán',
              isLoading: _isProcessing,
              onPressed: _qrCodeUrl != null ? () => context.go('/dashboard') : _pay,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? CheksColors.primary : CheksColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? CheksColors.primary : CheksColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.titleMedium),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check_circle, color: CheksColors.primary),
          ],
        ),
      ),
    );
  }
}
