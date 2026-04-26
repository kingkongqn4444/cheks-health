import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_ui/cheks_ui.dart';

class ShortcutGrid extends StatelessWidget {
  const ShortcutGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final shortcuts = [
      _Shortcut(Icons.science_outlined, 'Đặt lịch\nxét nghiệm', () => context.push('/packages')),
      _Shortcut(Icons.description_outlined, 'Lịch hẹn\ncủa tôi', () => context.push('/bookings')),
      _Shortcut(Icons.add_chart, 'Thêm\nchỉ số', () => context.push('/add-metric')),
      _Shortcut(Icons.family_restroom, 'Hồ sơ\ngia đình', () => context.push('/family')),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.85,
        crossAxisSpacing: 8,
      ),
      itemCount: shortcuts.length,
      itemBuilder: (_, i) {
        final s = shortcuts[i];
        return InkWell(
          onTap: s.onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: CheksColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(s.icon, color: CheksColors.primary, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                s.label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, height: 1.3),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Shortcut {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Shortcut(this.icon, this.label, this.onTap);
}
