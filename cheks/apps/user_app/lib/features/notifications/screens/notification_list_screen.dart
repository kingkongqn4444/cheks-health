import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

final notificationsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.read(apiClientProvider);
  final response = await api.getNotifications();
  return response;
});

class NotificationListScreen extends ConsumerWidget {
  const NotificationListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          TextButton(
            onPressed: () async {
              final api = ref.read(apiClientProvider);
              await api.markAllNotificationsRead();
              ref.invalidate(notificationsProvider);
            },
            child: const Text('Đọc tất cả'),
          ),
        ],
      ),
      body: notifAsync.when(
        data: (data) {
          final items = data['items'] as List<dynamic>? ?? [];
          final unread = data['unreadCount'] as int? ?? 0;

          if (items.isEmpty) {
            return const Center(child: Text('Chưa có thông báo'));
          }

          return Column(
            children: [
              if (unread > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: CheksColors.primary.withValues(alpha: 0.05),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active, size: 16, color: CheksColors.primary),
                      const SizedBox(width: 8),
                      Text('$unread thông báo chưa đọc', style: const TextStyle(color: CheksColors.primary)),
                    ],
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => ref.invalidate(notificationsProvider),
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final item = items[i] as Map<String, dynamic>;
                      final isRead = item['isRead'] as bool? ?? false;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isRead
                              ? CheksColors.border
                              : CheksColors.primary.withValues(alpha: 0.1),
                          child: Icon(
                            _iconForType(item['type'] as String? ?? ''),
                            color: isRead ? CheksColors.textSecondary : CheksColors.primary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          item['titleVi'] as String? ?? '',
                          style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.w600),
                        ),
                        subtitle: Text(item['bodyVi'] as String? ?? ''),
                        tileColor: isRead ? null : CheksColors.primary.withValues(alpha: 0.02),
                        onTap: () async {
                          if (!isRead) {
                            final api = ref.read(apiClientProvider);
                            await api.markNotificationRead(item['id'] as String);
                            ref.invalidate(notificationsProvider);
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Lỗi: $e')),
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'booking_status': return Icons.calendar_today;
      case 'health_alert': return Icons.warning_amber;
      case 'reminder': return Icons.alarm;
      case 'result_ready': return Icons.description;
      default: return Icons.notifications;
    }
  }
}
