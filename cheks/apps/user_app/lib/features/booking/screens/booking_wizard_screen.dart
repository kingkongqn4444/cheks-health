import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_core/cheks_core.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

class BookingWizardScreen extends ConsumerStatefulWidget {
  final ServicePackageModel package;
  const BookingWizardScreen({super.key, required this.package});

  @override
  ConsumerState<BookingWizardScreen> createState() => _BookingWizardScreenState();
}

class _BookingWizardScreenState extends ConsumerState<BookingWizardScreen> {
  int _step = 0; // 0=address, 1=date/slot, 2=confirm
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedSlot;
  List<String> _availableSlots = [];
  bool _isSubmitting = false;
  bool _isLoadingSlots = false;

  @override
  void dispose() {
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadSlots() async {
    if (_selectedDate == null) return;
    setState(() => _isLoadingSlots = true);
    try {
      final api = ref.read(apiClientProvider);
      final dateStr = _selectedDate!.toIso8601String().split('T').first;
      _availableSlots = await api.getAvailableSlots(dateStr);
    } catch (e) {
      _availableSlots = [];
    }
    setState(() => _isLoadingSlots = false);
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    try {
      final api = ref.read(apiClientProvider);
      await api.createBooking({
        'packageId': widget.package.id,
        'addressLine': _addressController.text.trim(),
        'scheduledDate': _selectedDate!.toIso8601String().split('T').first,
        'timeSlot': _selectedSlot,
        if (_noteController.text.trim().isNotEmpty) 'noteForTechnician': _noteController.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đặt lịch thành công!')),
        );
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Đặt lịch - ${widget.package.nameVi}')),
      body: Stepper(
        currentStep: _step,
        onStepContinue: () {
          if (_step == 0 && _addressController.text.trim().isEmpty) return;
          if (_step == 1 && (_selectedDate == null || _selectedSlot == null)) return;
          if (_step < 2) {
            setState(() => _step++);
          } else {
            _submit();
          }
        },
        onStepCancel: () {
          if (_step > 0) setState(() => _step--);
        },
        controlsBuilder: (_, details) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            children: [
              Expanded(
                child: CheksButton(
                  label: _step == 2 ? 'Xác nhận đặt lịch' : 'Tiếp tục',
                  isLoading: _isSubmitting,
                  onPressed: details.onStepContinue,
                ),
              ),
              if (_step > 0) ...[
                const SizedBox(width: 12),
                TextButton(onPressed: details.onStepCancel, child: const Text('Quay lại')),
              ],
            ],
          ),
        ),
        steps: [
          Step(
            title: const Text('Địa chỉ'),
            isActive: _step >= 0,
            content: CheksTextField(
              label: 'Địa chỉ lấy mẫu',
              hint: '123 Nguyễn Huệ, Quận 1, TP.HCM',
              controller: _addressController,
              maxLines: 2,
            ),
          ),
          Step(
            title: const Text('Thời gian'),
            isActive: _step >= 1,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheksButton(
                  label: _selectedDate != null
                      ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                      : 'Chọn ngày',
                  icon: Icons.calendar_today,
                  isOutlined: true,
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) {
                      _selectedDate = picked;
                      _selectedSlot = null;
                      await _loadSlots();
                    }
                  },
                ),
                if (_isLoadingSlots) const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
                if (_availableSlots.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Chọn khung giờ', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _availableSlots.map((slot) => ChoiceChip(
                      label: Text(slot),
                      selected: _selectedSlot == slot,
                      onSelected: (_) => setState(() => _selectedSlot = slot),
                      selectedColor: CheksColors.primary.withValues(alpha: 0.2),
                    )).toList(),
                  ),
                ],
              ],
            ),
          ),
          Step(
            title: const Text('Xác nhận'),
            isActive: _step >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ConfirmRow('Gói', widget.package.nameVi),
                _ConfirmRow('Giá', widget.package.formattedPrice),
                _ConfirmRow('Địa chỉ', _addressController.text),
                if (_selectedDate != null)
                  _ConfirmRow('Ngày', '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'),
                if (_selectedSlot != null) _ConfirmRow('Giờ', _selectedSlot!),
                const SizedBox(height: 12),
                CheksTextField(
                  label: 'Ghi chú cho kỹ thuật viên (tùy chọn)',
                  hint: 'VD: Vui lòng gọi trước 15 phút',
                  maxLines: 2,
                  controller: _noteController,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final String label;
  final String value;
  const _ConfirmRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.titleMedium)),
        ],
      ),
    );
  }
}
