import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

final labResultsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.read(apiClientProvider);
  return api.getLabResults();
});

class LabResultsScreen extends ConsumerWidget {
  const LabResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(labResultsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kết quả xét nghiệm')),
      body: resultsAsync.when(
        data: (data) {
          final items = data['items'] as List<dynamic>? ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('Chưa có kết quả xét nghiệm'));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(labResultsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (_, i) => _ResultCard(result: items[i] as Map<String, dynamic>),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Lỗi: $e')),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final Map<String, dynamic> result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final analysis = result['analysis'] as Map<String, dynamic>?;
    final status = result['status'] as String? ?? 'uploaded';
    final flags = (analysis?['flags'] as List?)?.cast<String>() ?? [];
    final hasFlags = flags.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CheksCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  result['fileType']?.toString().toUpperCase() ?? 'PDF',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: status == 'analyzed'
                        ? CheksColors.good.withValues(alpha: 0.15)
                        : CheksColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status == 'analyzed' ? 'Đã phân tích' : 'Đã tải lên',
                    style: TextStyle(
                      fontSize: 12,
                      color: status == 'analyzed' ? CheksColors.good : CheksColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            if (analysis != null) ...[
              const SizedBox(height: 8),
              Text(
                analysis['summaryVi'] as String? ?? '',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: hasFlags ? CheksColors.danger : CheksColors.good,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (hasFlags) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.warning_amber, size: 16, color: CheksColors.danger),
                    const SizedBox(width: 4),
                    Text(
                      'Cần khám thêm: ${flags.join(", ")}',
                      style: const TextStyle(color: CheksColors.danger, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ],
            const SizedBox(height: 8),
            Text(
              DateTime.parse(result['createdAt'] as String).toLocal().toString().split('.').first,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
