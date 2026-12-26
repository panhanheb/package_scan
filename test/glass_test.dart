import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'support/fake_engine.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.dark}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GlassTheme', () {
    test('presets differ in blur and opacity', () {
      expect(const GlassTheme.performance().blur, 0);
      expect(
        const GlassTheme.light().opacity,
        greaterThan(const GlassTheme.dark().opacity),
      );
    });

    test('copyWith replaces only what it is given', () {
      const theme = GlassTheme(blur: 10, opacity: 0.3);
      final copy = theme.copyWith(blur: 4);
      expect(copy.blur, 4);
      expect(copy.opacity, 0.3);
    });

    test('equality covers the gradient list by value', () {
      const a = GlassTheme(borderGradient: <Color>[Color(0xFF000000)]);
      const b = GlassTheme(borderGradient: <Color>[Color(0xFF000000)]);
      const c = GlassTheme(borderGradient: <Color>[Color(0xFFFFFFFF)]);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });

    test('rejects out-of-range values', () {
      expect(() => GlassTheme(blur: -1), throwsAssertionError);
      expect(() => GlassTheme(opacity: 1.2), throwsAssertionError);
      expect(() => GlassTheme(pressScale: 0), throwsAssertionError);
    });

    testWidgets('system brightness follows the ambient theme', (tester) async {
      const theme = GlassTheme(brightness: GlassBrightness.system);
      late GlassColors dark;
      late GlassColors light;

      Widget probe(ThemeData data, void Function(GlassColors) sink) =>
          MaterialApp(
            home: Theme(
              data: data,
              child: Builder(
                builder: (context) {
                  sink(theme.resolve(context));
                  return const SizedBox.shrink();
                },
              ),
            ),
          );

      await tester.pumpWidget(probe(ThemeData.dark(), (c) => dark = c));
      await tester.pumpWidget(probe(ThemeData.light(), (c) => light = c));

      expect(dark.foreground, isNot(light.foreground));
      expect(dark.tint, isNot(light.tint));
    });
  });

  group('GlassContainer', () {
    testWidgets('blurs the backdrop when blur is positive', (tester) async {
      await tester.pumpWidget(
        _host(
          const GlassContainer(theme: GlassTheme(blur: 12), child: Text('x')),
        ),
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('skips the backdrop filter when blur is zero', (tester) async {
      await tester.pumpWidget(
        _host(
          const GlassContainer(
            theme: GlassTheme.performance(),
            child: Text('x'),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('isolates repaints', (tester) async {
      await tester.pumpWidget(_host(const GlassContainer(child: Text('x'))));
      expect(
        find.ancestor(
          of: find.byType(ClipRRect),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
    });
  });

  group('GlassButton', () {
    testWidgets('reports taps and exposes a button semantic', (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(GlassButton(label: 'Scan', onPressed: () => taps++)),
      );

      await tester.tap(find.text('Scan'));
      expect(taps, 1);

      final SemanticsNode node = tester.getSemantics(find.byType(GlassButton));
      expect(node.label, 'Scan');
    });

    testWidgets('is inert without a callback', (tester) async {
      await tester.pumpWidget(_host(const GlassButton(label: 'Scan')));
      await tester.tap(find.text('Scan'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('springs while held, then settles back', (tester) async {
      await tester.pumpWidget(
        _host(GlassButton(label: 'Scan', onPressed: () {})),
      );
      // The tree holds unrelated transforms, so look for one scaled into the
      // band a press produces rather than inspecting a fixed index.
      bool isPressed() => tester
          .widgetList<Transform>(find.byType(Transform))
          .map((t) => t.transform.storage[0])
          .any((s) => s > 0.9 && s < 1);

      expect(isPressed(), isFalse);

      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Scan')),
      );
      // One frame lets the tap-down deadline fire, the next drives the ticker.
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 160));
      expect(isPressed(), isTrue);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(isPressed(), isFalse);
    });

    testWidgets('does not animate when motion is reduced', (tester) async {
      await tester.pumpWidget(
        _host(
          GlassButton(label: 'Scan', reducedMotion: true, onPressed: () {}),
        ),
      );
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Scan')),
      );
      await tester.pump(const Duration(milliseconds: 150));

      expect(
        find.ancestor(of: find.text('Scan'), matching: find.byType(Transform)),
        findsNothing,
      );
      await gesture.up();
    });
  });

  group('GlassIconButton', () {
    testWidgets('labels itself for screen readers', (tester) async {
      await tester.pumpWidget(
        _host(
          GlassIconButton(
            icon: Icons.flashlight_on,
            semanticLabel: 'Torch',
            onPressed: () {},
          ),
        ),
      );
      expect(tester.getSemantics(find.byType(GlassIconButton)).label, 'Torch');
    });
  });

  testWidgets('GlassToolbar separates its children', (tester) async {
    await tester.pumpWidget(
      _host(
        const GlassToolbar(
          spacing: 10,
          children: <Widget>[Text('a'), Text('b')],
        ),
      ),
    );
    expect(find.text('a'), findsOneWidget);
    expect(find.text('b'), findsOneWidget);
    expect(
      tester
          .widgetList<SizedBox>(find.byType(SizedBox))
          .where((box) => box.width == 10),
      hasLength(1),
    );
  });

  testWidgets('GlassLoadingIndicator shows progress and a label', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const GlassLoadingIndicator(label: 'Starting…')),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Starting…'), findsOneWidget);
  });

  group('scanner integration', () {
    testWidgets('stays flat by default, so upgrades change nothing', (
      tester,
    ) async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(
        config: const ScannerConfig(autoStart: false),
        engine: engine,
      );

      expect(const ScannerThemeData().glass, isNull);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: FlexibleScannerView(controller: controller)),
        ),
      );
      await tester.pump();

      expect(find.byType(GlassContainer), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(controller.dispose);
    });

    testWidgets('renders glass chrome once a GlassTheme is set', (
      tester,
    ) async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(
        config: const ScannerConfig(autoStart: false),
        engine: engine,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlexibleScannerView(
              controller: controller,
              theme: const ScannerThemeData(glass: GlassTheme()),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(GlassContainer), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(controller.dispose);
    });

    testWidgets('gives glass surfaces a real text style', (tester) async {
      // A glass surface is not Material, so it installs no DefaultTextStyle of
      // its own. Without one, any text that does not set a size falls back to
      // DefaultTextStyle.fallback and paints oversized glyphs under a yellow
      // double underline.
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(
        config: const ScannerConfig(autoStart: false),
        engine: engine,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlexibleScannerView(
              controller: controller,
              theme: const ScannerThemeData(glass: GlassTheme()),
            ),
          ),
        ),
      );
      await tester.pump();

      final Iterable<DefaultTextStyle> styles = tester
          .widgetList<DefaultTextStyle>(
            find.descendant(
              of: find.byType(GlassContainer).first,
              matching: find.byType(DefaultTextStyle),
            ),
          );

      expect(styles, isNotEmpty);
      final DefaultTextStyle style = styles.first;
      expect(style.style.fontSize, isNotNull);
      expect(style.style.color, isNotNull);
      expect(
        style.style.decoration ?? TextDecoration.none,
        TextDecoration.none,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(controller.dispose);
    });
  });
}
