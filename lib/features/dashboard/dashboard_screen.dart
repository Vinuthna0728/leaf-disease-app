import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../bridges/bridge_providers.dart';
import '../../core/routing.dart';
import '../../core/theme.dart';
import '../../shared/models/diagnosis_result.dart';
import '../../shared/widgets/widgets.dart';

/// Main dashboard for the LeafCare AI (Leaf Disease Detection) application.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const Color primaryGreen = AppTheme.primaryGreen;
  static const Color backgroundColor = Color(0xFFF5F8F2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<DiagnosisResult>> recentScansAsync =
        ref.watch(recentScansProvider);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Header
                  Row(
                    children: <Widget>[
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0EEDC),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.eco_rounded,
                          color: primaryGreen,
                          size: 29,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'LeafCare AI',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF203326),
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Smart plant health assistant',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person_outline_rounded,
                          color: primaryGreen,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Welcome section
                  const Text(
                    'Hello, Plant Lover! 🌱',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF203326),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Let’s keep your plants healthy and thriving.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Leaf scanning card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: primaryGreen,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.document_scanner_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Detect leaf diseases',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Scan a plant leaf to check its health '
                          'and get helpful care recommendations.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              context.push(AppRoutes.scan);
                            },
                            icon: const Icon(Icons.camera_alt_rounded),
                            label: const Text('Start New Scan'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: primaryGreen,
                              padding: const EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Plant care information
                  const SectionHeader(title: 'Your plant care'),
                  const SizedBox(height: 14),

                  const Row(
                    children: <Widget>[
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.health_and_safety_outlined,
                          title: 'Early detection',
                          subtitle: 'Spot symptoms sooner',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.spa_outlined,
                          title: 'Better care',
                          subtitle: 'Learn how to help',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Recent scans section
                  SectionHeader(
                    title: 'Recent scans',
                    actionLabel: 'View All History',
                    onActionTap: () {
                      context.push(AppRoutes.history);
                    },
                  ),
                  const SizedBox(height: 12),

                  recentScansAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (Object error, StackTrace stackTrace) => ErrorState(
                      title: 'Could not load scans',
                      message: '$error',
                      onRetry: () {
                        ref.read(scanHistoryProvider.notifier).refresh();
                      },
                    ),
                    data: (List<DiagnosisResult> scans) {
                      if (scans.isEmpty) {
                        return const EmptyState(
                          icon: Icons.history_rounded,
                          title: 'No scans yet',
                          subtitle:
                              'Your previous plant diagnoses will appear here.',
                        );
                      }

                      return Column(
                        children: <Widget>[
                          for (int i = 0; i < scans.length; i++) ...<Widget>[
                            DiagnosisCard(
                              diagnosis: scans[i],
                              onTap: () {
                                context.push(
                                  AppRoutes.result,
                                  extra: scans[i],
                                );
                              },
                            ),
                            if (i < scans.length - 1)
                              const SizedBox(height: 10),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable plant-care information card.
class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            icon,
            color: DashboardScreen.primaryGreen,
            size: 27,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
