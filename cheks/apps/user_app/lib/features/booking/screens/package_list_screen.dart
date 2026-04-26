import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cheks_core/cheks_core.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';
import 'booking_wizard_screen.dart';

final packagesProvider = FutureProvider<List<ServicePackageModel>>((ref) async {
  final api = ref.read(apiClientProvider);
  return api.getServicePackages();
});

class PackageListScreen extends ConsumerWidget {
  const PackageListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packagesAsync = ref.watch(packagesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gói xét nghiệm')),
      body: packagesAsync.when(
        data: (packages) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: packages.length,
          itemBuilder: (_, i) => _PackageCard(package: packages[i]),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Lỗi: $e')),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  final ServicePackageModel package;
  const _PackageCard({required this.package});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CheksCard(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BookingWizardScreen(package: package)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(package.nameVi, style: Theme.of(context).textTheme.titleMedium)),
                Text(package.formattedPrice,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: CheksColors.primary)),
              ],
            ),
            if (package.descriptionVi != null) ...[
              const SizedBox(height: 4),
              Text(package.descriptionVi!, style: Theme.of(context).textTheme.bodyMedium),
            ],
            const SizedBox(height: 8),
            Text('${package.tests.length} xét nghiệm · ${package.durationMinutes} phút',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
