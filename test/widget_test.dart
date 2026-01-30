// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:file_vault/app.dart';

void main() {
  testWidgets('HonoursVault app builds without crashing', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const HonoursVaultApp());

    // Verify that the home screen title is present
    expect(find.text('HONOURS VAULT'), findsOneWidget);
    expect(find.text('Research Terminal'), findsOneWidget);
  });
}

