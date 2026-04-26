import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_core/cheks_core.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';
import '../../dashboard/providers/dashboard_providers.dart';

class AddMetricScreen extends ConsumerStatefulWidget {
  const AddMetricScreen({super.key});

  @override
  ConsumerState<AddMetricScreen> createState() => _AddMetricScreenState();
}

class _AddMetricScreenState extends ConsumerState<AddMetricScreen> {
  MetricType _selectedType = MetricType.bloodPressure;
  final _controllers = <String, TextEditingController>{};
  final _noteController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    // Dispose old controllers before clearing to prevent memory leak
    for (final c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();
    for (final field in _selectedType.fields) {
      _controllers[field] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final value = <String, num>{};
      for (final entry in _controllers.entries) {
        value[entry.key] = double.parse(entry.value.text);
      }

      final apiClient = ref.read(apiClientProvider);
      await apiClient.createHealthMetric(
        metricType: _selectedType.apiValue,
        value: value,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      );

      ref.invalidate(latestMetricsProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm chỉ số')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Metric type selector
              Text('Loại chỉ số', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MetricType.values.map((type) {
                  final selected = type == _selectedType;
                  return ChoiceChip(
                    label: Text(type.labelVi),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selectedType = type;
                        _initControllers();
                      });
                    },
                    selectedColor: CheksColors.primary.withValues(alpha: 0.2),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Value inputs
              ..._selectedType.fields.map((field) {
                final label = _selectedType.fieldLabelsVi[field] ?? field;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: CheksTextField(
                    label: '$label (${_selectedType.unit})',
                    hint: '0',
                    controller: _controllers[field],
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                    ],
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Vui lòng nhập giá trị';
                      if (double.tryParse(v) == null) return 'Giá trị không hợp lệ';
                      return null;
                    },
                  ),
                );
              }),

              // Note
              CheksTextField(
                label: 'Ghi chú (tùy chọn)',
                hint: 'VD: Đo sau khi ăn sáng',
                controller: _noteController,
                maxLines: 2,
                maxLength: 500,
              ),
              const SizedBox(height: 24),

              CheksButton(
                label: 'Lưu',
                icon: Icons.save,
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
