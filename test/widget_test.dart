import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_disease_app/core/routing.dart';
import 'package:leaf_disease_app/main.dart';

void main() {
  group('LeafDiseaseApp', () {
    testWidgets(
      'renders the LeafCare AI dashboard route on startup',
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
        expect(find.text('Start New Scan'), findsOneWidget);
        expect(find.text('View All History'), findsOneWidget);
      },
    );
  });
}
