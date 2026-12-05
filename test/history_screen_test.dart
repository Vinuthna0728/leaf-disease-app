import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_disease_app/bridges/bridge_providers.dart';
import 'package:leaf_disease_app/bridges/diagnosis_repository_interface.dart';
import 'package:leaf_disease_app/bridges/sample_diagnosis_repository.dart';
import 'package:leaf_disease_app/core/routing.dart';
import 'package:leaf_disease_app/main.dart';
import 'package:leaf_disease_app/shared/models/diagnosis_result.dart';

class _FailingDiagnosisRepository implements DiagnosisRepositoryInterface {
  @override
  bool get isDemoImplementation => true;

  @override
  Future<bool> deleteScan(String scanId) async => false;

  @override
  Future<List<DiagnosisResult>> getAllScans() async {
    throw StateError('Simulated storage read failure');
  }

  @override
  Future<List<DiagnosisResult>> getRecentScans({int limit = 5}) async {
    throw StateError('Simulated storage read failure');
  }

  @override
  Future<DiagnosisResult?> getScanById(String scanId) async => null;

  @override
  Future<void> saveDiagnosis(DiagnosisResult result) async {}
}

void main() {
  group('HistoryScreen', () {
    testWidgets('renders all sample scans and navigates to Results on tap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: LeafDiseaseApp(
            router: createAppRouter(initialLocation: AppRoutes.history),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Scan History'), findsOneWidget);
      expect(find.text('Apple Scab'), findsOneWidget);
      expect(find.text('Tomato Early Blight'), findsOneWidget);
      expect(find.text('Grape Black Rot'), findsOneWidget);
      expect(find.text('Healthy Leaf'), findsOneWidget);

      await tester.tap(find.text('Grape Black Rot'));
      await tester.pumpAndSettle();

      expect(find.text('Diagnosis Result'), findsOneWidget);
      expect(find.text('Grape Black Rot'), findsOneWidget);
      expect(find.text('95%'), findsOneWidget);
    });

    testWidgets('renders empty history state when no scans exist',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            diagnosisRepositoryProvider.overrideWithValue(
              SampleDiagnosisRepository(seedWithSampleData: false),
            ),
          ],
          child: LeafDiseaseApp(
            router: createAppRouter(initialLocation: AppRoutes.history),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No scan history yet'), findsOneWidget);
      expect(find.text('Start New Scan'), findsOneWidget);
    });

    testWidgets('renders error state when repository throws',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            diagnosisRepositoryProvider.overrideWithValue(
              _FailingDiagnosisRepository(),
            ),
          ],
          child: LeafDiseaseApp(
            router: createAppRouter(initialLocation: AppRoutes.history),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Could not load scan history'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('removes scan when delete button is tapped',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: LeafDiseaseApp(
            router: createAppRouter(initialLocation: AppRoutes.history),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Apple Scab'), findsOneWidget);
      await tester.tap(find.byTooltip('Delete scan').first);
      await tester.pumpAndSettle();

      expect(find.text('Apple Scab'), findsNothing);
      expect(find.text('Tomato Early Blight'), findsOneWidget);
    });
  });
}
