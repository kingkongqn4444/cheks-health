import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cheks_core/cheks_core.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';
import 'add_family_member_screen.dart';

final familyMembersProvider = FutureProvider<List<FamilyMemberModel>>((ref) async {
  final api = ref.read(apiClientProvider);
  return api.getFamilyMembers();
});

class FamilyListScreen extends ConsumerWidget {
  const FamilyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(familyMembersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gia đình')),
      body: membersAsync.when(
        data: (members) {
          if (members.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.family_restroom, size: 64, color: CheksColors.textSecondary),
                  const SizedBox(height: 16),
                  Text('Chưa có thành viên nào', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Thêm người thân để quản lý sức khỏe', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: members.length,
            itemBuilder: (_, i) => _MemberCard(member: members[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Lỗi: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddFamilyMemberScreen()));
          ref.invalidate(familyMembersProvider);
        },
        backgroundColor: CheksColors.primary,
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final FamilyMemberModel member;
  const _MemberCard({required this.member});

  @override
  Widget build(BuildContext context) {
    return CheksCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: CheksColors.primary.withValues(alpha: 0.1),
            child: Text(
              member.fullName.isNotEmpty ? member.fullName[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: CheksColors.primary),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.fullName, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(member.relationshipVi, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: CheksColors.textSecondary),
        ],
      ),
    );
  }
}
