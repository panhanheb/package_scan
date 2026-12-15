import 'package:flexible_scanner_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('lists the scanner integration examples', (tester) async {
    await tester.pumpWidget(const FlexibleScannerExampleApp());

    expect(find.text('Default scanner'), findsOneWidget);
    expect(find.text('Headless integration'), findsOneWidget);
    expect(find.text('Theme playground'), findsOneWidget);
  });
}
