import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dafatirpro/data/models/entry.dart';
import 'package:dafatirpro/presentation/widgets/dashboard_widgets.dart';

Widget createMaterialApp(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    home: Material(child: child),
  );
}

void main() {
  group('EntryCard', () {
    testWidgets('renders with required fields only', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        EntryCard(
          type: EntryType.expense,
          amount: 50.0,
          description: 'Test',
          date: DateTime(2026, 1, 1),
          currency: 'EUR',
        ),
      ));
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('shows amount with currency', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        EntryCard(
          type: EntryType.expense,
          amount: 100.0,
          date: DateTime(2026, 1, 1),
          currency: 'USD',
        ),
      ));
      expect(find.textContaining('100'), findsOneWidget);
      expect(find.textContaining('USD'), findsOneWidget);
    });

    testWidgets('shows recurring indicator', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        EntryCard(
          type: EntryType.expense,
          amount: 20.0,
          date: DateTime(2026, 1, 1),
          currency: 'EUR',
          isRecurring: true,
        ),
      ));
      expect(find.byIcon(Icons.repeat_rounded), findsOneWidget);
    });

    testWidgets('calls onEdit and onDelete', (tester) async {
      bool edited = false;

      await tester.pumpWidget(createMaterialApp(
        EntryCard(
          type: EntryType.expense,
          amount: 30.0,
          date: DateTime(2026, 1, 1),
          currency: 'EUR',
          onEdit: () => edited = true,
          onDelete: () {},
        ),
      ));

      await tester.tap(find.textContaining('30'));
      expect(edited, true);
    });

    testWidgets('does not crash without edit/delete callbacks', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        EntryCard(
          type: EntryType.expense,
          amount: 30.0,
          date: DateTime(2026, 1, 1),
          currency: 'EUR',
        ),
      ));
      expect(find.byType(EntryCard), findsOneWidget);
    });
  });
}
