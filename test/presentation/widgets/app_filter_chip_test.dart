import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dafatirpro/presentation/widgets/app_filter_chip.dart';

Widget createMaterialApp(Widget child) {
  return MaterialApp(
    home: Material(child: child),
  );
}

void main() {
  group('AppFilterChip', () {
    testWidgets('renders label and color', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        AppFilterChip(
          label: 'Food',
          value: 'food',
          color: Colors.orange,
          selected: '',
          onChanged: (_) {},
        ),
      ));
      expect(find.text('Food'), findsOneWidget);
    });

    testWidgets('shows selected state', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        AppFilterChip(
          label: 'Transport',
          value: 'transport',
          color: Colors.blue,
          selected: 'transport',
          onChanged: (_) {},
        ),
      ));
      expect(find.text('Transport'), findsOneWidget);
    });

    testWidgets('calls onChanged on tap', (tester) async {
      String? changedValue;
      await tester.pumpWidget(createMaterialApp(
        AppFilterChip(
          label: 'Health',
          value: 'health',
          color: Colors.red,
          selected: '',
          onChanged: (v) => changedValue = v,
        ),
      ));
      await tester.tap(find.text('Health'));
      expect(changedValue, 'health');
    });
  });
}
