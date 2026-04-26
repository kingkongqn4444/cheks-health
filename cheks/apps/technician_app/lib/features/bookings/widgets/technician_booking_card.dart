import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cheks_core/cheks_core.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

class TechnicianBookingCard extends ConsumerStatefulWidget {
  final BookingModel booking;
  final VoidCallback onStatusUpdated;

  const TechnicianBookingCard({
    super.key,
    required this.booking,
    required this.onStatusUpdated,
  });

  @override
  ConsumerState<TechnicianBookingCard> createState() => _TechnicianBookingCardState();
}

class _TechnicianBookingCardState extends ConsumerState<TechnicianBookingCard> {
  bool _isUpdating = false;

  BookingStatus? get _nextStatus {
    switch (widget.booking.status) {
      case BookingStatus.confirmed: return BookingStatus.arriving;
      case BookingStatus.arriving: return BookingStatus.sampling;
      case BookingStatus.sampling: return BookingStatus.completed;
      default: return null;
    }
  }

  Future<void> _updateStatus() async {
    final next = _nextStatus;
    if (next == null) return;

    setState(() => _isUpdating = true);
    try {
      final api = ref.read(apiClientProvider);
      await api.updateBookingStatus(widget.booking.id, next.apiValue);
      widget.onStatusUpdated();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final next = _nextStatus;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CheksCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(b.timeSlot, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: CheksColors.primary)),
                _StatusBadge(status: b.status),
              ],
            ),
            const SizedBox(height: 12),
            // Package
            Text(b.package?.nameVi ?? 'Gói xét nghiệm', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            // Address
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: CheksColors.textSecondary),
                const SizedBox(width: 4),
                Expanded(child: Text(b.addressDisplay, style: Theme.of(context).textTheme.bodyMedium)),
              ],
            ),
            // Patient info
            if (b.familyMember != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 16, color: CheksColors.textSecondary),
                  const SizedBox(width: 4),
                  Text('Bệnh nhân: ${b.familyMember!.fullName}', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ],
            if (b.noteForTechnician != null && b.noteForTechnician!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.note_outlined, size: 16, color: CheksColors.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(child: Text(b.noteForTechnician!, style: Theme.of(context).textTheme.bodyMedium)),
                ],
              ),
            ],
            // Action button
            if (next != null) ...[
              const SizedBox(height: 16),
              CheksButton(
                label: _buttonLabel(next),
                icon: _buttonIcon(next),
                isLoading: _isUpdating,
                onPressed: _updateStatus,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _buttonLabel(BookingStatus next) {
    switch (next) {
      case BookingStatus.arriving: return 'Bắt đầu di chuyển';
      case BookingStatus.sampling: return 'Bắt đầu lấy mẫu';
      case BookingStatus.completed: return 'Hoàn thành';
      default: return next.labelVi;
    }
  }

  IconData _buttonIcon(BookingStatus next) {
    switch (next) {
      case BookingStatus.arriving: return Icons.directions_car;
      case BookingStatus.sampling: return Icons.science;
      case BookingStatus.completed: return Icons.check_circle;
      default: return Icons.arrow_forward;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final BookingStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BookingStatus.completed => CheksColors.good,
      BookingStatus.cancelled => CheksColors.danger,
      BookingStatus.arriving || BookingStatus.sampling => CheksColors.warning,
      _ => CheksColors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(status.labelVi, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
