import 'package:go_router/go_router.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../features/history/history_screen.dart';
import '../features/results/results_screen.dart';
import '../features/scanner/scanner_screen.dart';
import '../shared/models/diagnosis_result.dart';

/// Centralized application route paths.
class AppRoutes {
  static const String home = '/home';
  static const String scan = '/scan';
  static const String result = '/result';
  static const String history = '/history';
}

/// Creates a configured [GoRouter] instance.
///
/// Used by [appRouter] in production and by widget tests to start from any
/// route with clean navigation history.
GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.scan,
        builder: (context, state) => const ScannerScreen(),
      ),
      GoRoute(
        path: AppRoutes.result,
        builder: (context, state) {
          final DiagnosisResult? diagnosis =
              state.extra is DiagnosisResult ? state.extra! as DiagnosisResult : null;
          final String? scanId = state.uri.queryParameters['scanId'];
          return ResultsScreen(
            diagnosis: diagnosis,
            scanId: scanId,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.history,
        builder: (context, state) => const HistoryScreen(),
      ),
    ],
  );
}

/// Centralized GoRouter configuration.
final GoRouter appRouter = createAppRouter();
