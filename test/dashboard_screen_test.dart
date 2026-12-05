import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_disease_app/bridges/bridge_providers.dart';
import 'package:leaf_disease_app/bridges/sample_diagnosis_repository.dart';
import 'package:leaf_disease_app/core/routing.dart';
import 'package:leaf_disease_app/main.dart';

void main() {
  group('DashboardScreen', () {
    testWidgets('renders branding, info cards, and sample recent scans',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: LeafDiseaseApp(
            router: createAppRouter(initialLocation: AppRoutes.home),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('LeafCare AI'), findsOneWidget);
      expect(find.text('Detect leaf diseases'), findsOneWidget);
      expect(find.text('Start New Scan'), findsOneWidget);
      expect(find.text('Early detection'), findsOneWidget);
      expect(find.text('Better care'), findsOneWidget);
      expect(find.text('Recent scans'), findsOneWidget);
      expect(find.text('View All History'), findsOneWidget);

      // Shows up to 3 most recent sample scans with DEMO DATA badges.
      expect(find.text('Apple Scab'), findsOneWidget);
      expect(find.text('Tomato Early Blight'), findsOneWidget);
      expect(find.text('Grape Black Rot'), findsOneWidget);
      expect(find.text('DEMO DATA'), findsNWidgets(3));
    });

    testWidgets('renders empty state when repository has no scans',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            diagnosisRepositoryProvider.overrideWithValue(
              SampleDiagnosisRepository(seedWithSampleData: false),
            ),
          ],
          child: LeafDiseaseApp(
            router: createAppRouter(initialLocation: AppRoutes.home),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No scans yet'), findsOneWidget);
      expect(
        find.text('Your previous plant diagnoses will appear here.'),
        findsOneWidget,
      );
    });

    testWidgets('navigates to History screen via View All History',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: LeafDiseaseApp(
            router: createAppRouter(initialLocation: AppRoutes.home),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('View All History'));
      await tester.tap(find.text('View All History'));
      await tester.pumpAndSettle();

      expect(find.text('Scan History'), findsOneWidget);
      expect(find.text('Healthy Leaf'), findsOneWidget);
    });

    testWidgets('navigates to Results screen when tapping a recent scan',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: LeafDiseaseApp(
            router: createAppRouter(initialLocation: AppRoutes.home),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Apple Scab'));
      await tester.tap(find.text('Apple Scab'));
      await tester.pumpAndSettle();

      expect(find.text('Diagnosis Result'), findsOneWidget);
      expect(find.text('Apple Scab'), findsOneWidget);
      expect(find.text('92%'), findsOneWidget);
    });

    testWidgets('navigates to Scanner screen when tapping Start New Scan',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: LeafDiseaseApp(
            router: createAppRouter(initialLocation: AppRoutes.home),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Start New Scan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Scan Leaf'), findsOneWidget);
      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}
