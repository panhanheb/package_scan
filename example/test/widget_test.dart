import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner_example/main.dart';
import 'package:mobileapp_scanner_example/src/catalog.dart';

void main() {
  testWidgets('lists every scanner demo', (tester) async {
    await tester.pumpWidget(const ScannerExampleApp());

    expect(find.text(ScannerDemo.premium.title), findsOneWidget);
    for (final demo in <ScannerDemo>[
      ScannerDemo.headless,
      ScannerDemo.playground,
      ScannerDemo.reducedMotion,
    ]) {
      await tester.scrollUntilVisible(
        find.text(demo.title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(demo.title), findsOneWidget);
    }
  });

  testWidgets('toggles between the light and dark theme', (tester) async {
    await tester.pumpWidget(const ScannerExampleApp());

    expect(find.byIcon(Icons.light_mode), findsOneWidget);
    await tester.tap(find.byIcon(Icons.light_mode));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.light,
    );
  });

  test('every demo builds a usable configuration', () {
    for (final demo in ScannerDemo.values) {
      final config = demo.buildConfig();
      expect(config.overlay.enabled, !demo.isCustomLayout);
      if (demo == ScannerDemo.reducedMotion) {
        expect(config.motion.enabled, isFalse);
      }
    }
  });
}
