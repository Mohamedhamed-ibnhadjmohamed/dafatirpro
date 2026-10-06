import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dafatirpro/presentation/widgets/menu_tile.dart';

Widget createMaterialApp(Widget child) {
  return MaterialApp(
    home: Material(child: child),
  );
}

void main() {
  group('MenuTile', () {
    testWidgets('renders label and icon', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        const MenuTile(
          icon: Icons.settings,
          label: 'Settings',
          cs: ColorScheme.light(),
        ),
      ));
      expect(find.text('Settings'), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(createMaterialApp(
        MenuTile(
          icon: Icons.person,
          label: 'Profile',
          onTap: () => tapped = true,
          cs: ColorScheme.light(),
        ),
      ));
      await tester.tap(find.text('Profile'));
      expect(tapped, true);
    });

    testWidgets('renders trailing widget', (tester) async {
      await tester.pumpWidget(createMaterialApp(
        const MenuTile(
          icon: Icons.logout,
          label: 'Logout',
          trailing: Icon(Icons.arrow_forward),
          cs: ColorScheme.light(),
        ),
      ));
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });
  });
}
