import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

class AddFamilyMemberScreen extends ConsumerStatefulWidget {
  const AddFamilyMemberScreen({super.key});

  @override
  ConsumerState<AddFamilyMemberScreen> createState() => _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends ConsumerState<AddFamilyMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _relationship = 'spouse';
  String? _gender;
  bool _isSubmitting = false;

  static const _relationships = [
    ('spouse', 'Vợ/Chồng'),
    ('child', 'Con'),
    ('parent', 'Bố/Mẹ'),
    ('sibling', 'Anh/Chị/Em'),
    ('other', 'Khác'),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final api = ref.read(apiClientProvider);
      await api.createFamilyMember({
        'fullName': _nameController.text.trim(),
        'relationship': _relationship,
        if (_gender != null) 'gender': _gender,
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm thành viên')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CheksTextField(
                label: 'Họ và tên *',
                hint: 'Nguyễn Thị B',
                controller: _nameController,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập họ tên' : null,
              ),
              const SizedBox(height: 16),
              Text('Quan hệ', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _relationships.map((r) {
                  return ChoiceChip(
                    label: Text(r.$2),
                    selected: _relationship == r.$1,
                    onSelected: (_) => setState(() => _relationship = r.$1),
                    selectedColor: CheksColors.primary.withValues(alpha: 0.2),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('Giới tính', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'male', label: Text('Nam')),
                  ButtonSegment(value: 'female', label: Text('Nữ')),
                  ButtonSegment(value: 'other', label: Text('Khác')),
                ],
                selected: _gender != null ? {_gender!} : {},
                onSelectionChanged: (v) => setState(() => _gender = v.first),
                emptySelectionAllowed: true,
              ),
              const SizedBox(height: 32),
              CheksButton(label: 'Thêm thành viên', isLoading: _isSubmitting, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
