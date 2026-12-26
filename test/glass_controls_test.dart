import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('GlassSegmentedControl', () {
    testWidgets('renders every item and reports taps', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        _host(
          GlassSegmentedControl(
            items: const <String>['Barcode', 'Product', 'Label'],
            selectedIndex: 1,
            onChanged: (int index) => tapped = index,
          ),
        ),
      );

      expect(find.text('Barcode'), findsOneWidget);
      expect(find.text('Product'), findsOneWidget);
      expect(find.text('Label'), findsOneWidget);

      await tester.tap(find.text('Label'));
      await tester.pump();
      expect(tapped, 2);
    });

    testWidgets('marks only the selected item as selected', (tester) async {
      await tester.pumpWidget(
        _host(
          const GlassSegmentedControl(
            items: <String>['One', 'Two'],
            selectedIndex: 0,
          ),
        ),
      );

      final Iterable<Semantics> flagged = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .where((Semantics node) => node.properties.selected != null);

      expect(flagged.map((Semantics node) => node.properties.label), <String>[
        'One',
        'Two',
      ]);
      expect(flagged.map((Semantics node) => node.properties.selected), <bool>[
        true,
        false,
      ]);
    });

    testWidgets('gives the selected label full opacity', (tester) async {
      await tester.pumpWidget(
        _host(
          const GlassSegmentedControl(
            items: <String>['One', 'Two'],
            selectedIndex: 0,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      double alphaOf(String label) {
        final DefaultTextStyle style = tester.widget<DefaultTextStyle>(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(DefaultTextStyle),
              )
              .first,
        );
        return style.style.color!.a;
      }

      expect(alphaOf('One'), greaterThan(alphaOf('Two')));
    });

    testWidgets('rejects a negative selection', (tester) async {
      expect(
        () => GlassSegmentedControl(
          items: const <String>['One'],
          selectedIndex: -1,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('stays const constructible', (tester) async {
      // Asserts that read items.length or compare Durations would silently
      // cost this, and with it the rebuild skipping a const widget buys.
      const GlassSegmentedControl control = GlassSegmentedControl(
        items: <String>['One'],
        selectedIndex: 0,
      );
      await tester.pumpWidget(_host(control));
      expect(find.text('One'), findsOneWidget);
    });
  });

  group('GlassShutterButton', () {
    testWidgets('fires its callback and carries a label', (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          GlassShutterButton(onPressed: () => taps++, semanticLabel: 'Capture'),
        ),
      );

      await tester.tap(find.byType(GlassShutterButton));
      await tester.pump();
      expect(taps, 1);
      expect(find.bySemanticsLabel('Capture'), findsOneWidget);
    });

    testWidgets('does nothing without a callback', (tester) async {
      await tester.pumpWidget(_host(const GlassShutterButton()));
      await tester.tap(find.byType(GlassShutterButton));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('GlassCaptureBar', () {
    testWidgets('centres the shutter between both actions', (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 360,
            child: GlassCaptureBar(
              onCapture: () {},
              leading: const Icon(Icons.photo_library_outlined),
              trailing: const Icon(Icons.qr_code_2),
            ),
          ),
        ),
      );

      final double barCentre = tester
          .getCenter(find.byType(GlassCaptureBar))
          .dx;
      final double shutterCentre = tester
          .getCenter(find.byType(GlassShutterButton))
          .dx;
      expect((shutterCentre - barCentre).abs(), lessThan(1));
      expect(find.byIcon(Icons.photo_library_outlined), findsOneWidget);
      expect(find.byIcon(Icons.qr_code_2), findsOneWidget);
    });

    testWidgets('drops the blur on the nested shutter', (tester) async {
      await tester.pumpWidget(_host(GlassCaptureBar(onCapture: () {})));

      final GlassShutterButton shutter = tester.widget<GlassShutterButton>(
        find.byType(GlassShutterButton),
      );
      // A BackdropFilter inside a BackdropFilter rasterizes the same pixels
      // twice for no visible gain.
      expect(shutter.theme.blur, 0);
    });
  });

  group('dashed scan frame', () {
    test('defaults to a solid line', () {
      expect(const ScannerOverlayConfig().dashLength, 0);
    });

    test('carries the dash through copyWith, equality and lerp', () {
      const ScannerOverlayConfig solid = ScannerOverlayConfig();
      final ScannerOverlayConfig dashed = solid.copyWith(
        dashLength: 10,
        dashGap: 7,
      );

      expect(dashed.dashLength, 10);
      expect(dashed.dashGap, 7);
      expect(dashed, isNot(solid));
      expect(dashed.hashCode, isNot(solid.hashCode));
      expect(dashed, solid.copyWith(dashLength: 10, dashGap: 7));

      final ScannerOverlayConfig middle = ScannerOverlayConfig.lerp(
        solid,
        dashed,
        0.5,
      );
      expect(middle.dashLength, 5);
    });

    testWidgets('paints a dashed frame without throwing', (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 300,
            child: CustomPaint(
              painter: ScannerOverlayPainter(
                config: const ScannerOverlayConfig(
                  dashLength: 9,
                  dashGap: 6,
                  cornerLength: 30,
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
