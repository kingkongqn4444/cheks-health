import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cheks_core/cheks_core.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';
import '../widgets/technician_booking_card.dart';

final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final techBookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  final api = ref.read(apiClientProvider);
  final date = ref.watch(selectedDateProvider);
  final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  return api.getTechnicianBookings(dateStr);
});

class TechnicianHomeScreen extends ConsumerWidget {
  const TechnicianHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final bookingsAsync = ref.watch(techBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch hẹn hôm nay'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 7)),
                lastDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (picked != null) ref.read(selectedDateProvider.notifier).state = picked;
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Date display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: CheksColors.primary.withValues(alpha: 0.05),
            child: Row(
              children: [
                const Icon(Icons.calendar_month, size: 20, color: CheksColors.primary),
                const SizedBox(width: 8),
                Text(
                  '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          // Bookings list
          Expanded(
            child: bookingsAsync.when(
              data: (bookings) {
                if (bookings.isEmpty) {
                  return const Center(child: Text('Không có lịch hẹn nào'));
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(techBookingsProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookings.length,
                    itemBuilder: (_, i) => TechnicianBookingCard(
                      booking: bookings[i],
                      onStatusUpdated: () => ref.invalidate(techBookingsProvider),
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Lỗi: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
