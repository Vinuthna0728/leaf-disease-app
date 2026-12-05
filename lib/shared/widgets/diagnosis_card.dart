import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../models/diagnosis_result.dart';
import '../utils/date_formatter.dart';
import 'demo_data_badge.dart';
import 'leaf_thumbnail.dart';

/// Reusable card displaying a summary of a [DiagnosisResult] for the
/// Dashboard recent-scans preview and the History gallery.
class DiagnosisCard extends StatelessWidget {
  const DiagnosisCard({
    super.key,
    required this.diagnosis,
    required this.onTap,
    this.onDelete,
  });

  final DiagnosisResult diagnosis;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final bool isHealthy = diagnosis.isHealthy;
    final Color confidenceColor =
        isHealthy ? AppTheme.primaryGreen : const Color(0xFF2E5D34);

    return Card(
      elevation: 0,
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        side: const BorderSide(color: Color(0xFFE4ECE4)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              LeafThumbnail(
                diagnosis: diagnosis,
                width: 68,
                height: 68,
                borderRadius: AppTheme.radiusMedium,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            diagnosis.diseaseName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.lightGreen,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${diagnosis.confidencePercent}%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: confidenceColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormatter.formatScanDateTime(diagnosis.timestamp),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    if (diagnosis.isDemoData) ...<Widget>[
                      const SizedBox(height: 6),
                      const DemoDataBadge(compact: true),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Delete scan',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
