import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_ui/cheks_ui.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/metric_card.dart';
import '../widgets/shortcut_grid.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(latestMetricsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cheks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(latestMetricsProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Greeting
            Text(
              'Sức khỏe của bạn',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),

            // Health metric cards
            metricsAsync.when(
              data: (metrics) {
                if (metrics.isEmpty) {
                  return const _EmptyMetricsCard();
                }
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: metrics.length,
                  itemBuilder: (_, i) => MetricCard(metric: metrics[i]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Lỗi: $e')),
            ),
            const SizedBox(height: 24),

            // Shortcuts
            Text('Dịch vụ', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            const ShortcutGrid(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-metric'),
        backgroundColor: CheksColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _EmptyMetricsCard extends StatelessWidget {
  const _EmptyMetricsCard();

  @override
  Widget build(BuildContext context) {
    return CheksCard(
      child: Column(
        children: [
          const Icon(Icons.favorite_border, size: 48, color: CheksColors.textSecondary),
          const SizedBox(height: 12),
          Text(
            'Chưa có chỉ số sức khỏe',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Nhấn + để thêm chỉ số đầu tiên',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
