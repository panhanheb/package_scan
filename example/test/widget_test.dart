import 'package:mobileapp_scanner_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('lists the scanner integration examples', (tester) async {
    await tester.pumpWidget(const FlexibleScannerExampleApp());

    expect(find.text('Default scanner'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Headless integration'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Headless integration'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Theme playground'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Theme playground'), findsOneWidget);
  });
}
