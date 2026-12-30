import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner_example/main.dart';
import 'package:mobileapp_scanner_example/src/catalog.dart';

void main() {
  testWidgets('lists every scanner demo', (tester) async {
    // Tall enough to lay out every row at once.
    tester.view
      ..physicalSize = const Size(600, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ScannerExampleApp());

    for (final demo in ScannerDemo.values) {
      expect(find.text(demo.title), findsOneWidget, reason: demo.name);
    }
  });

  testWidgets('starts dark and switches to the light theme', (tester) async {
    await tester.pumpWidget(const ScannerExampleApp());
    ThemeData theme() => Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme().brightness, Brightness.dark);

    await tester.tap(find.byTooltip('Switch to light theme'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(theme().brightness, Brightness.light);
    expect(find.byTooltip('Switch to dark theme'), findsOneWidget);
  });

  test('every demo has its own icon', () {
    final icons = ScannerDemo.values.map((demo) => demo.icon).toSet();
    expect(icons, hasLength(ScannerDemo.values.length));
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
