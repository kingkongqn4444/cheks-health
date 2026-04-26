import 'package:flutter/material.dart';
import 'package:cheks_core/cheks_core.dart';

class MetricBadge extends StatelessWidget {
  final MetricEvaluation evaluation;
  final bool showLabel;

  const MetricBadge({
    super.key,
    required this.evaluation,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: evaluation.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _icon,
            size: 14,
            color: evaluation.color,
          ),
          if (showLabel) ...[
            const SizedBox(width: 4),
            Text(
              evaluation.labelVi,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: evaluation.color,
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData get _icon {
    switch (evaluation) {
      case MetricEvaluation.good:
        return Icons.check_circle_outline;
      case MetricEvaluation.warning:
        return Icons.warning_amber_rounded;
      case MetricEvaluation.danger:
        return Icons.error_outline;
    }
  }
}
