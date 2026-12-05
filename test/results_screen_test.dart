import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_disease_app/bridges/sample_diagnosis_repository.dart';
import 'package:leaf_disease_app/core/theme.dart';
import 'package:leaf_disease_app/features/results/results_screen.dart';
import 'package:leaf_disease_app/shared/models/diagnosis_result.dart';

void main() {
  group('ResultsScreen', () {
    testWidgets(
      'renders disease details, DEMO DATA indicator, confidence, and expandable remedies',
      (WidgetTester tester) async {
        final DiagnosisResult sample =
            SampleDiagnosisRepository.defaultSampleRecords.first;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: ResultsScreen(diagnosis: sample),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Diagnosis Result'), findsOneWidget);
        expect(find.text('Apple Scab'), findsOneWidget);
        expect(find.text('DEMO DATA'), findsOneWidget);
        expect(find.text('92%'), findsOneWidget);
        expect(find.text('Description'), findsOneWidget);
        expect(find.textContaining('Venturia inaequalis'), findsOneWidget);

        // Organic remedies is expanded by default.
        expect(find.text('Organic Remedies'), findsOneWidget);
        expect(find.textContaining('wettable sulfur'), findsOneWidget);

        // Expand Chemical Remedies and verify remedy text appears.
        final Finder chemicalHeader = find.text('Chemical Remedies');
        expect(chemicalHeader, findsOneWidget);
        await tester.ensureVisible(chemicalHeader);
        await tester.tap(chemicalHeader);
        await tester.pumpAndSettle();

        expect(find.textContaining('captan'), findsOneWidget);

        // Verify action buttons are present.
        expect(find.text('New Scan'), findsOneWidget);
        expect(find.text('Back to Dashboard'), findsOneWidget);
      },
    );

    testWidgets('renders fallback empty state when no diagnosis is provided',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ResultsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No diagnosis selected'), findsOneWidget);
      expect(find.text('Start New Scan'), findsOneWidget);
    });
  });
}
