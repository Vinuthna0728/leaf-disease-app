import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Clearly marks sample/placeholder diagnosis data so users and reviewers
/// never confuse Dev 2's demo records with real TFLite inference output.
class DemoDataBadge extends StatelessWidget {
  const DemoDataBadge({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: AppTheme.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.warning.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.science_outlined,
            size: compact ? 12 : 14,
            color: const Color(0xFFB25900),
          ),
          const SizedBox(width: 4),
          Text(
            'DEMO DATA',
            style: TextStyle(
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: const Color(0xFFB25900),
            ),
          ),
        ],
      ),
    );
  }
}
