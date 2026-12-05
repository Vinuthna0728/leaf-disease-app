import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Animated visual confidence indicator displaying both a percentage label
/// and a smooth progress bar for confidence values in [0.0, 1.0].
class ConfidenceIndicator extends StatelessWidget {
  const ConfidenceIndicator({
    super.key,
    required this.confidence,
    this.label = 'Confidence Score',
    this.animate = true,
  });

  /// Normalized confidence score between 0.0 and 1.0.
  final double confidence;
  final String label;
  final bool animate;

  Color _barColor(double clamped) {
    if (clamped >= 0.85) return AppTheme.primaryGreen;
    if (clamped >= 0.60) return AppTheme.warning;
    return AppTheme.error;
  }

  String _tierLabel(double clamped) {
    if (clamped >= 0.85) return 'High confidence';
    if (clamped >= 0.60) return 'Moderate confidence';
    return 'Low confidence';
  }

  @override
  Widget build(BuildContext context) {
    final double clamped = confidence.clamp(0.0, 1.0);
    final int percent = (clamped * 100).round();
    final Color color = _barColor(clamped);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            Row(
              children: <Widget>[
                Text(
                  '$percent%',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _tierLabel(clamped),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: animate ? 0.0 : clamped, end: clamped),
            duration: animate
                ? const Duration(milliseconds: 650)
                : Duration.zero,
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double value, Widget? child) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: color.withValues(alpha: 0.16),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              );
            },
          ),
        ),
      ],
    );
  }
}
