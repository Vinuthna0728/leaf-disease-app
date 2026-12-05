import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'primary_button.dart';

/// Reusable error-state view with retry and optional secondary action.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    this.onRetry,
    this.retryLabel = 'Try Again',
    this.secondaryLabel,
    this.onSecondaryAction,
    this.darkSurface = false,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryAction;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final Color titleColor = darkSurface ? Colors.white : AppTheme.textPrimary;
    final Color bodyColor =
        darkSurface ? Colors.white70 : AppTheme.textSecondary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.error_outline_rounded,
              size: 52,
              color: darkSurface ? Colors.orangeAccent : AppTheme.error,
            ),
            const SizedBox(height: AppTheme.spacingMedium),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
            ),
            const SizedBox(height: AppTheme.spacingSmall),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                color: bodyColor,
              ),
            ),
            if (onRetry != null) ...<Widget>[
              const SizedBox(height: AppTheme.spacingLarge),
              PrimaryButton(
                label: retryLabel,
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
            if (secondaryLabel != null && onSecondaryAction != null) ...<Widget>[
              const SizedBox(height: 12),
              PrimaryButton(
                label: secondaryLabel!,
                isOutlined: true,
                foregroundColor: darkSurface ? Colors.white : AppTheme.primaryGreen,
                onPressed: onSecondaryAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
