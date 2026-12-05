import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../models/diagnosis_result.dart';

/// Displays a captured leaf image if [diagnosis.imagePath] exists on disk, or
/// a clean disease-themed botanical placeholder for sample/demo records.
class LeafThumbnail extends StatelessWidget {
  const LeafThumbnail({
    super.key,
    required this.diagnosis,
    this.width,
    this.height = 72,
    this.borderRadius = AppTheme.radiusMedium,
    this.showLabelOverlay = false,
  });

  final DiagnosisResult diagnosis;
  final double? width;
  final double height;
  final double borderRadius;
  final bool showLabelOverlay;

  @override
  Widget build(BuildContext context) {
    final String? path = diagnosis.imagePath;
    final bool hasLocalFile =
        path != null && path.isNotEmpty && File(path).existsSync();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: hasLocalFile
            ? Image.file(
                File(path),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _buildPlaceholder(),
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    final _LeafVisualStyle style = _styleForDisease(diagnosis.diseaseName);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[style.startColor, style.endColor],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Icon(
            style.icon,
            size: height >= 140 ? 64 : 32,
            color: Colors.white.withValues(alpha: 0.92),
          ),
          if (showLabelOverlay)
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      diagnosis.isDemoData
                          ? 'Sample Leaf Preview (DEMO DATA)'
                          : 'Captured Leaf Preview',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  _LeafVisualStyle _styleForDisease(String diseaseName) {
    final String lower = diseaseName.toLowerCase();
    if (lower.contains('healthy')) {
      return const _LeafVisualStyle(
        startColor: Color(0xFF2E7D32),
        endColor: Color(0xFF66BB6A),
        icon: Icons.eco_rounded,
      );
    }
    if (lower.contains('apple') || lower.contains('scab')) {
      return const _LeafVisualStyle(
        startColor: Color(0xFF3E6B38),
        endColor: Color(0xFF7B8E4E),
        icon: Icons.energy_savings_leaf_rounded,
      );
    }
    if (lower.contains('tomato') || lower.contains('blight')) {
      return const _LeafVisualStyle(
        startColor: Color(0xFF5D6D37),
        endColor: Color(0xFFA0783C),
        icon: Icons.spa_rounded,
      );
    }
    if (lower.contains('grape') || lower.contains('rot')) {
      return const _LeafVisualStyle(
        startColor: Color(0xFF4A4E3A),
        endColor: Color(0xFF7C5A4B),
        icon: Icons.local_florist_rounded,
      );
    }
    return const _LeafVisualStyle(
      startColor: AppTheme.darkGreen,
      endColor: AppTheme.primaryGreen,
      icon: Icons.eco_outlined,
    );
  }
}

class _LeafVisualStyle {
  const _LeafVisualStyle({
    required this.startColor,
    required this.endColor,
    required this.icon,
  });

  final Color startColor;
  final Color endColor;
  final IconData icon;
}
