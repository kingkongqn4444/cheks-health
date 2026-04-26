import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedGender;
  DateTime? _dateOfBirth;
  String? _province;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(authStateProvider.notifier).register(
      fullName: _nameController.text.trim(),
      phone: '', // Already set from Firebase
      dateOfBirth: _dateOfBirth?.toIso8601String().split('T').first,
      gender: _selectedGender,
      province: _province,
    );

    if (!mounted) return;
    final state = ref.read(authStateProvider);
    if (state.status == AuthStatus.authenticated) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Thông tin cá nhân')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hoàn thiện hồ sơ', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 24),
              CheksTextField(
                label: 'Họ và tên *',
                hint: 'Nguyễn Văn A',
                controller: _nameController,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập họ tên' : null,
              ),
              const SizedBox(height: 16),
              // Gender
              Text('Giới tính', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'male', label: Text('Nam')),
                  ButtonSegment(value: 'female', label: Text('Nữ')),
                  ButtonSegment(value: 'other', label: Text('Khác')),
                ],
                selected: _selectedGender != null ? {_selectedGender!} : {},
                onSelectionChanged: (v) => setState(() => _selectedGender = v.first),
                emptySelectionAllowed: true,
              ),
              const SizedBox(height: 16),
              // Date of birth
              Text('Ngày sinh', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _dateOfBirth != null
                        ? '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}'
                        : 'Chọn ngày sinh',
                    style: TextStyle(
                      color: _dateOfBirth != null
                          ? CheksColors.textPrimary
                          : CheksColors.textSecondary,
                    ),
                  ),
                ),
              ),
              if (authState.error != null) ...[
                const SizedBox(height: 12),
                Text(authState.error!, style: const TextStyle(color: CheksColors.danger)),
              ],
              const SizedBox(height: 32),
              CheksButton(
                label: 'Hoàn tất',
                isLoading: authState.isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
