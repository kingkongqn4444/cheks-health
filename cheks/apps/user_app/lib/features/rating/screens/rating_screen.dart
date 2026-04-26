import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_auth/cheks_auth.dart';
import 'package:cheks_ui/cheks_ui.dart';

class RatingScreen extends ConsumerStatefulWidget {
  final String bookingId;
  const RatingScreen({super.key, required this.bookingId});

  @override
  ConsumerState<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends ConsumerState<RatingScreen> {
  int _score = 5;
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    try {
      final api = ref.read(apiClientProvider);
      await api.createRating(
        bookingId: widget.bookingId,
        score: _score,
        comment: _commentController.text.trim().isEmpty ? null : _commentController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cảm ơn bạn đã đánh giá!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đánh giá dịch vụ')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Text('Bạn hài lòng với dịch vụ?', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            // Star rating
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final starIndex = i + 1;
                return IconButton(
                  iconSize: 40,
                  icon: Icon(
                    starIndex <= _score ? Icons.star_rounded : Icons.star_border_rounded,
                    color: starIndex <= _score ? Colors.amber : CheksColors.textSecondary,
                  ),
                  onPressed: () => setState(() => _score = starIndex),
                );
              }),
            ),
            const SizedBox(height: 8),
            Text(
              _scoreLabel,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: _score >= 4 ? CheksColors.good : _score >= 3 ? CheksColors.warning : CheksColors.danger,
              ),
            ),
            const SizedBox(height: 24),
            CheksTextField(
              label: 'Nhận xét (tùy chọn)',
              hint: 'Chia sẻ trải nghiệm của bạn...',
              controller: _commentController,
              maxLines: 3,
              maxLength: 500,
            ),
            const Spacer(),
            CheksButton(label: 'Gửi đánh giá', isLoading: _isSubmitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }

  String get _scoreLabel {
    switch (_score) {
      case 1: return 'Rất không hài lòng';
      case 2: return 'Không hài lòng';
      case 3: return 'Bình thường';
      case 4: return 'Hài lòng';
      case 5: return 'Rất hài lòng';
      default: return '';
    }
  }
}
