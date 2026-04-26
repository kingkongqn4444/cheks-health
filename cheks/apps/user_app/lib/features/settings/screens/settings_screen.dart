import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

/// Theme mode preference stored locally
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        children: [
          // Theme section
          _SectionHeader('Giao diện'),
          ListTile(
            leading: const Icon(Icons.brightness_6),
            title: const Text('Chế độ hiển thị'),
            subtitle: Text(_themeModeLabel(themeMode)),
            onTap: () => _showThemeDialog(context, ref),
          ),

          _SectionHeader('Tài khoản'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Thông tin cá nhân'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Bảo mật'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          _SectionHeader('Thông tin'),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Chính sách quyền riêng tư'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Điều khoản dịch vụ'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Liên hệ hỗ trợ'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          _SectionHeader(''),
          // Sign out
          ListTile(
            leading: const Icon(Icons.logout, color: CheksColors.danger),
            title: const Text('Đăng xuất', style: TextStyle(color: CheksColors.danger)),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Đăng xuất?'),
                  content: const Text('Bạn có chắc muốn đăng xuất?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Đăng xuất')),
                  ],
                ),
              );
              if (confirmed == true) {
                await ref.read(authStateProvider.notifier).signOut();
                if (context.mounted) context.go('/onboarding');
              }
            },
          ),
          // Delete account
          ListTile(
            leading: const Icon(Icons.delete_forever, color: CheksColors.danger),
            title: const Text('Xóa tài khoản', style: TextStyle(color: CheksColors.danger)),
            subtitle: const Text('Dữ liệu sẽ bị xóa sau 30 ngày'),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Xóa tài khoản?'),
                  content: const Text('Tài khoản sẽ bị vô hiệu hóa ngay và xóa vĩnh viễn sau 30 ngày. Bạn có thể hủy trong thời gian này.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Xóa tài khoản', style: TextStyle(color: CheksColors.danger)),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                try {
                  final api = ref.read(apiClientProvider);
                  await api.deleteAccount();
                  await ref.read(authStateProvider.notifier).signOut();
                  if (context.mounted) context.go('/onboarding');
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                  }
                }
              }
            },
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('Cheks v0.1.0', style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Chế độ hiển thị'),
        children: ThemeMode.values.map((mode) {
          return SimpleDialogOption(
            onPressed: () {
              ref.read(themeModeProvider.notifier).state = mode;
              Navigator.pop(context);
            },
            child: Text(_themeModeLabel(mode)),
          );
        }).toList(),
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system: return 'Theo hệ thống';
      case ThemeMode.light: return 'Sáng';
      case ThemeMode.dark: return 'Tối';
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    if (title.isEmpty) return const Divider();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(title, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: CheksColors.textSecondary)),
    );
  }
}
