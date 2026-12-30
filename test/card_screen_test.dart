import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'support/fake_engine.dart';

class _Engine extends FakeScannerEngine {
  int torchToggles = 0;
  final List<String> paths = <String>[];

  void report({
    bool torch = false,
    bool available = true,
    bool images = true,
  }) => setState(
    ScannerEngineState(
      isInitialized: true,
      isRunning: true,
      permission: ScannerPermissionStatus.granted,
      torchAvailable: available,
      torchEnabled: torch,
      supportsImageAnalysis: images,
    ),
  );

  @override
  Future<void> toggleTorch() async => torchToggles++;

  @override
  Future<ScannerEngineCapture?> scanImage(String path) async {
    paths.add(path);
    return null;
  }
}

void main() {
  const text = ScannerLocalization();
  late _Engine engine;
  late FlexibleScannerController controller;

  Future<void> show(
    WidgetTester tester, {
    bool picker = true,
    VoidCallback? onClose,
  }) async {
    engine = _Engine();
    controller = FlexibleScannerController(
      engine: engine,
      config: ScannerConfig(
        overlay: ScannerCardScreen.defaultOverlay,
        imagePicker: picker ? () async => 'picked.png' : null,
      ),
    );
    // Not awaited: disposal cannot complete under the fake clock.
    addTearDown(() => unawaited(controller.dispose()));
    await tester.pumpWidget(
      MaterialApp(
        home: ScannerCardScreen(
          controller: controller,
          title: 'My scan',
          onClose: onClose,
        ),
      ),
    );
    await tester.pump();
    engine.report();
    await tester.pump();
  }

  testWidgets('button labels use the application font', (tester) async {
    engine = _Engine()..report();
    controller = FlexibleScannerController(engine: engine);
    addTearDown(() => unawaited(controller.dispose()));
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'AppFont'),
        home: ScannerCardScreen(controller: controller),
      ),
    );
    await tester.pump();
    final label = tester.widget<RichText>(
      find.descendant(
        of: find.text(text.flashButton),
        matching: find.byType(RichText),
      ),
    );
    expect(label.text.style?.fontFamily, 'AppFont');
  });

  testWidgets('shows the title and closes', (tester) async {
    var closed = 0;
    await show(tester, onClose: () => closed++);
    expect(find.text('My scan'), findsOneWidget);
    await tester.tap(find.byTooltip(text.close));
    expect(closed, 1);
  });

  testWidgets('toggles the flash and reports its state', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    await tester.tap(find.text(text.flashButton));
    await tester.pump();
    expect(engine.torchToggles, 1);

    engine.report(torch: true);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text(text.flashButton)),
      isSemantics(isToggled: true, isButton: true),
    );
    semantics.dispose();
  });

  testWidgets('disables the flash without a torch', (tester) async {
    await show(tester);
    engine.report(available: false);
    await tester.pump();
    await tester.tap(find.text(text.flashButton));
    await tester.pump();
    expect(engine.torchToggles, 0);
  });

  testWidgets('scans an uploaded image and reports an empty one', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.text(text.uploadImage));
    await tester.pumpAndSettle();
    expect(engine.paths, <String>['picked.png']);
    expect(find.text(text.emptyResult), findsOneWidget);
  });

  testWidgets('hides upload when it cannot work', (tester) async {
    await show(tester, picker: false);
    expect(find.text(text.uploadImage), findsNothing);

    await show(tester);
    engine.report(images: false);
    await tester.pump();
    expect(find.text(text.uploadImage), findsNothing);
  });

  testWidgets('fits a narrow screen with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await show(tester);
    expect(tester.takeException(), isNull);
  });

  test('rounded corners are opt-in and part of equality', () {
    const square = ScannerOverlayConfig();
    final rounded = square.copyWith(roundedCorners: true);
    expect(square.roundedCorners, isFalse);
    expect(rounded, isNot(square));
    expect(rounded.copyWith(), rounded);
    expect(
      ScannerOverlayConfig.lerp(square, rounded, 0.75).roundedCorners,
      isTrue,
    );
  });

  test('rounded corner marks leave the sharp corner empty', () {
    const size = Size(300, 300);
    const config = ScannerCardScreen.defaultOverlay;
    final corner = ScannerOverlayPainter.scanRectFor(config, size).topLeft;
    final arcs = <Path>[];
    ScannerOverlayPainter(config: config).paint(_PathRecorder(arcs), size);
    final marks = arcs.skip(1).toList();
    expect(marks, hasLength(4));
    final metric = marks.first.computeMetrics().single;
    for (var d = 0.0; d <= metric.length; d += 1) {
      final point = metric.getTangentForOffset(d)!.position;
      expect((point - corner).distance, greaterThan(8));
    }
  });
}

/// Records drawn paths; every other canvas call is ignored.
class _PathRecorder implements Canvas {
  _PathRecorder(this.paths);

  final List<Path> paths;

  @override
  void drawPath(Path path, Paint paint) => paths.add(path);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
