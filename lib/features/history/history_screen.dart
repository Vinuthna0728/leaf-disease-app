import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../bridges/bridge_providers.dart';
import '../../bridges/diagnosis_repository_interface.dart';
import '../../core/routing.dart';
import '../../core/theme.dart';
import '../../shared/models/diagnosis_result.dart';
import '../../shared/widgets/widgets.dart';

/// Displays previously completed disease scans behind
/// [DiagnosisRepositoryInterface] so Dev 4 can swap in SQLite without
/// redesigning this screen.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<DiagnosisResult>> historyAsync =
        ref.watch(scanHistoryProvider);
    final DiagnosisRepositoryInterface repository =
        ref.watch(diagnosisRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan History'),
        actions: <Widget>[
          IconButton(
            tooltip: 'New Scan',
            onPressed: () => context.push(AppRoutes.scan),
            icon: const Icon(Icons.camera_alt_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: historyAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (Object error, StackTrace stackTrace) => ErrorState(
            title: 'Could not load scan history',
            message: '$error',
            onRetry: () {
              ref.read(scanHistoryProvider.notifier).refresh();
            },
          ),
          data: (List<DiagnosisResult> scans) {
            if (scans.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(AppTheme.spacingLarge),
                child: Center(
                  child: EmptyState(
                    icon: Icons.history_rounded,
                    title: 'No scan history yet',
                    subtitle:
                        'Scan a plant leaf to save your diagnosis and '
                        'revisit treatment recommendations anytime.',
                    actionLabel: 'Start New Scan',
                    actionIcon: Icons.camera_alt_rounded,
                    onAction: () => context.push(AppRoutes.scan),
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(scanHistoryProvider.notifier).refresh(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    itemCount:
                        scans.length + (repository.isDemoImplementation ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      if (repository.isDemoImplementation && index == 0) {
                        return _DemoRepositoryBanner(scanCount: scans.length);
                      }

                      final int scanIndex =
                          repository.isDemoImplementation ? index - 1 : index;
                      final DiagnosisResult item = scans[scanIndex];

                      return DiagnosisCard(
                        diagnosis: item,
                        onTap: () {
                          context.push(AppRoutes.result, extra: item);
                        },
                        onDelete: () async {
                          await ref
                              .read(scanHistoryProvider.notifier)
                              .deleteScan(item.scanId);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DemoRepositoryBanner extends StatelessWidget {
  const _DemoRepositoryBanner({required this.scanCount});

  final int scanCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: <Widget>[
          const DemoDataBadge(),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Showing $scanCount sample record(s) from the in-memory demo '
              'repository.',
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF7A3E00),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
