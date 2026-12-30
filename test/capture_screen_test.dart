import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'support/fake_engine.dart';

class _Engine extends FakeScannerEngine {
  int torchToggles = 0;
  final List<double> zooms = <double>[];
  final List<String> paths = <String>[];

  void report({bool torch = false, bool available = true, double zoom = 0}) =>
      setState(
        ScannerEngineState(
          isInitialized: true,
          isRunning: true,
          permission: ScannerPermissionStatus.granted,
          torchAvailable: available,
          torchEnabled: torch,
          zoom: zoom,
          supportsZoom: true,
          supportsImageAnalysis: true,
        ),
      );

  void see(String value) => emit(<ScannerEngineBarcode>[
    ScannerEngineBarcode(value: value, format: ScannerBarcodeFormat.qrCode),
  ]);

  @override
  Future<void> toggleTorch() async => torchToggles++;

  @override
  Future<void> setZoom(double zoom) async => zooms.add(zoom);

  @override
  Future<ScannerEngineCapture?> scanImage(String path) async {
    paths.add(path);
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const text = ScannerLocalization();
  late _Engine engine;
  late FlexibleScannerController controller;
  late List<String> scanned;

  Future<void> show(
    WidgetTester tester, {
    ScannerConfig config = ScannerCaptureScreen.defaultConfig,
    VoidCallback? onClose,
  }) async {
    engine = _Engine();
    scanned = <String>[];
    controller = FlexibleScannerController(engine: engine, config: config);
    final subscription = controller.results.listen(
      (result) => scanned.add(result.value),
    );
    // Not awaited: disposal cannot complete under the fake clock.
    addTearDown(() {
      unawaited(subscription.cancel());
      unawaited(controller.dispose());
    });
    await tester.pumpWidget(
      MaterialApp(
        home: ScannerCaptureScreen(
          controller: controller,
          title: 'My scan',
          reducedMotion: true,
          onClose: onClose,
        ),
      ),
    );
    await tester.pump();
    engine.report();
    await tester.pump();
  }

  final shutter = find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == text.capture,
  );
  final continuous = ScannerCaptureScreen.defaultConfig.copyWith(
    mode: ScannerMode.continuous,
  );

  testWidgets('accepts a code only when the shutter is pressed', (
    tester,
  ) async {
    await show(tester);
    engine.see('one');
    await tester.pump();
    expect(scanned, isEmpty);

    await tester.tap(shutter);
    await tester.pump();
    expect(scanned, <String>['one']);
  });

  testWidgets('accepts the same code on every press', (tester) async {
    await show(tester, config: continuous);
    engine.see('one');
    await tester.pump();
    await tester.tap(shutter);
    await tester.pump();
    await tester.tap(shutter);
    await tester.pump();
    expect(scanned, <String>['one', 'one']);
  });

  testWidgets('says briefly when no code is in view', (tester) async {
    await show(tester);
    await tester.tap(shutter);
    await tester.pump();
    expect(find.text(text.captureEmpty), findsOneWidget);
    expect(scanned, isEmpty);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(text.captureEmpty), findsNothing);
  });

  testWidgets('does not accept a code that has left the view', (tester) async {
    await show(tester);
    engine.see('one');
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1200)),
    );
    await tester.tap(shutter);
    await tester.pump();
    expect(scanned, isEmpty);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('forgets the code in view when paused', (tester) async {
    await show(tester, config: continuous);
    engine.see('one');
    await tester.pump();
    await controller.pause();
    expect(await controller.capture(), isEmpty);
  });

  testWidgets('scans on sight and hides the shutter without manual capture', (
    tester,
  ) async {
    await show(
      tester,
      config: const ScannerConfig(overlay: ScannerCaptureScreen.defaultOverlay),
    );
    expect(shutter, findsNothing);
    engine.see('one');
    await tester.pump();
    expect(scanned, <String>['one']);
  });

  testWidgets('switches the flash on and off', (tester) async {
    await show(tester);
    await tester.tap(find.text(text.flashOff));
    await tester.pump();
    expect(engine.torchToggles, 0, reason: 'already off');
    await tester.tap(find.text(text.flashOn));
    await tester.pump();
    expect(engine.torchToggles, 1);

    engine.report(available: false);
    await tester.pump();
    await tester.tap(find.text(text.flashOn));
    await tester.pump();
    expect(engine.torchToggles, 1);
  });

  testWidgets('sets the zoom and marks the current one', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    await tester.tap(find.text(text.zoomClose));
    await tester.pump();
    expect(engine.zooms, <double>[0.3]);

    engine.report(zoom: 0.3);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text(text.zoomClose)),
      isSemantics(isSelected: true, isButton: true),
    );
    semantics.dispose();
  });

  testWidgets('imports an image and enters a code by hand', (tester) async {
    await show(
      tester,
      config: continuous.copyWith(imagePicker: () async => 'picked.png'),
    );
    await tester.tap(find.text(text.importImage));
    await tester.pumpAndSettle();
    expect(engine.paths, <String>['picked.png']);

    await tester.tap(find.text(text.enterCode));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'typed');
    await tester.tap(find.text(text.submit));
    await tester.pumpAndSettle();
    expect(scanned, <String>['typed']);
  });

  testWidgets('hides import without a picker, and closes', (tester) async {
    var closed = 0;
    await show(tester, onClose: () => closed++);
    expect(find.text(text.importImage), findsNothing);
    expect(find.text('My scan'), findsOneWidget);
    await tester.tap(find.byTooltip(text.close));
    expect(closed, 1);
  });

  for (final (name, size) in <(String, Size)>[
    ('a small phone', const Size(320, 568)),
    ('a phone held sideways', const Size(720, 340)),
    ('a tall phone', const Size(360, 800)),
  ]) {
    testWidgets('fits $name with large text', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await show(
        tester,
        config: continuous.copyWith(imagePicker: () async => null),
      );
      expect(tester.takeException(), isNull);
      expect(shutter.hitTestable(), findsOneWidget);
    });
  }
}
