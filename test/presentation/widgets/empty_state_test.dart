import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dafatirpro/presentation/widgets/empty_state.dart';

Widget createMaterialApp(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    home: Material(child: child),
  );
}

void main() {
  group('EmptyState', () {
    testWidgets('renders message and icon', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        const EmptyState(
          icon: Icons.inbox_rounded,
          message: 'No items',
        ),
      ));
      expect(find.text('No items'), findsOneWidget);
      expect(find.byIcon(Icons.inbox_rounded), findsOneWidget);
    });

    testWidgets('renders subtitle when provided', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        const EmptyState(
          icon: Icons.search_off,
          message: 'Nothing found',
          subtitle: 'Try another search',
        ),
      ));
      expect(find.text('Nothing found'), findsOneWidget);
      expect(find.text('Try another search'), findsOneWidget);
    });

    testWidgets('shows retry button and calls onRetry', (tester) async {
      bool retried = false;
      await tester.pumpWidget(createMaterialApp(
        EmptyState(
          icon: Icons.error_outline,
          message: 'Error',
          onRetry: () => retried = true,
        ),
      ));
      expect(find.text('Error'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retried, true);
    });
  });
}
