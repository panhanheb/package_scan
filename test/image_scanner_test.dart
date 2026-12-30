import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'support/fake_engine.dart';

class _ImageEngine extends FakeScannerEngine {
  _ImageEngine({bool supported = true}) {
    setState(ScannerEngineState(supportsImageAnalysis: supported));
  }

  final List<String> paths = <String>[];
  Future<ScannerEngineCapture?> Function(String path) onScan = (_) async =>
      null;

  @override
  Future<ScannerEngineCapture?> scanImage(String path) {
    paths.add(path);
    return onScan(path);
  }
}

ScannerEngineCapture _capture(List<String> values) =>
    ScannerEngineCapture(<ScannerEngineBarcode>[
      for (final value in values)
        ScannerEngineBarcode(value: value, format: ScannerBarcodeFormat.qrCode),
    ]);

void main() {
  const text = ScannerLocalization();
  late _ImageEngine engine;
  late List<List<ScannerResult>> reported;

  setUp(() {
    engine = _ImageEngine();
    reported = <List<ScannerResult>>[];
  });

  Widget host({
    Future<String?> Function()? picker,
    ScannerConfig config = const ScannerConfig(),
    ScannerThemeData theme = const ScannerThemeData(),
    ScannerImageResultBuilder? resultBuilder,
  }) => MaterialApp(
    home: FlexibleImageScanner(
      engine: engine,
      imagePicker: picker ?? () async => 'picked.png',
      config: config,
      theme: theme,
      resultBuilder: resultBuilder,
      reducedMotion: true,
      onResults: reported.add,
    ),
  );

  Future<void> pick(WidgetTester tester, [String? label]) async {
    await tester.tap(find.text(label ?? text.pickImage));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('lists every code once and never starts the camera', (
    tester,
  ) async {
    engine.onScan = (_) async => _capture(<String>['one', 'two', 'one']);
    await tester.pumpWidget(host());
    expect(find.text(text.imageScanInstruction), findsOneWidget);

    await pick(tester);

    expect(engine.paths, <String>['picked.png']);
    expect(find.text('one'), findsOneWidget);
    expect(find.text('two'), findsOneWidget);
    expect(reported.single.map((r) => r.value), <String>['one', 'two']);
    expect(engine.startCount, 0);
    expect(engine.stopCount, 0);
  });

  testWidgets('scans the same code again from a second pick', (tester) async {
    engine.onScan = (_) async => _capture(<String>['one']);
    await tester.pumpWidget(host());
    await pick(tester);
    // Duplicate suppression compares wall-clock time, which pump() leaves
    // untouched.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await pick(tester, text.pickAnotherImage);

    expect(reported, hasLength(2));
    expect(find.text('one'), findsOneWidget);
  });

  testWidgets('keeps the button in place when results appear', (tester) async {
    engine.onScan = (_) async => _capture(<String>['one']);
    await tester.pumpWidget(host());
    final before = tester.getCenter(find.byIcon(Icons.photo_library_outlined));
    await pick(tester);
    final after = tester.getCenter(find.byIcon(Icons.photo_library_outlined));
    expect(find.text('one'), findsOneWidget);
    expect(after.dy, before.dy);
  });

  testWidgets('reports an image with no code', (tester) async {
    await tester.pumpWidget(host());
    await pick(tester);
    expect(find.text(text.emptyResult), findsOneWidget);
    expect(reported, isEmpty);
  });

  testWidgets('does nothing when picking is cancelled', (tester) async {
    await tester.pumpWidget(host(picker: () async => null));
    await pick(tester);
    expect(engine.paths, isEmpty);
    expect(find.text(text.imageScanInstruction), findsOneWidget);
    expect(find.text(text.pickImage), findsOneWidget);
  });

  testWidgets('recovers after a failed scan', (tester) async {
    engine.onScan = (_) async => throw StateError('decode failed');
    await tester.pumpWidget(host());
    await pick(tester);
    expect(find.text(text.imageScanError), findsOneWidget);

    engine.onScan = (_) async => _capture(<String>['one']);
    await pick(tester, text.pickAnotherImage);
    expect(find.text('one'), findsOneWidget);
    expect(find.text(text.imageScanError), findsNothing);
  });

  testWidgets('shows an error when the picker throws', (tester) async {
    await tester.pumpWidget(host(picker: () async => throw StateError('no')));
    await pick(tester);
    expect(find.text(text.imageScanError), findsOneWidget);
  });

  testWidgets('disables picking where analysis is unsupported', (tester) async {
    engine = _ImageEngine(supported: false);
    var picks = 0;
    await tester.pumpWidget(
      host(
        picker: () async {
          picks++;
          return null;
        },
      ),
    );
    expect(find.text(text.imageScanUnsupported), findsOneWidget);
    await pick(tester);
    expect(picks, 0);
  });

  testWidgets('labels results the validator rejects', (tester) async {
    engine.onScan = (_) async => _capture(<String>['bad']);
    await tester.pumpWidget(
      host(config: ScannerConfig(validator: (_) async => false)),
    );
    await pick(tester);
    expect(find.text(text.invalid), findsOneWidget);
    expect(reported.single.single.isValid, isFalse);
  });

  testWidgets('keeps a running scan when the config changes', (tester) async {
    final pending = Completer<ScannerEngineCapture?>();
    engine.onScan = (_) => pending.future;
    await tester.pumpWidget(host());
    await pick(tester);
    expect(find.text(text.imageScanning), findsOneWidget);

    // A second tap must not start another pick.
    await pick(tester, text.pickAnotherImage);
    expect(engine.paths, hasLength(1));

    await tester.pumpWidget(
      host(config: ScannerConfig(formats: <ScannerBarcodeFormat>[])),
    );
    pending.complete(_capture(<String>['one']));
    await tester.pump();
    await tester.pump();
    expect(find.text('one'), findsOneWidget);
  });

  testWidgets('ignores a scan that ends after removal', (tester) async {
    final pending = Completer<ScannerEngineCapture?>();
    engine.onScan = (_) => pending.future;
    await tester.pumpWidget(host());
    await pick(tester);
    await tester.pumpWidget(const SizedBox());
    pending.complete(_capture(<String>['one']));
    await tester.pump();

    expect(reported, isEmpty);
    expect(engine.disposeCount, 0, reason: 'the caller owns the engine');
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports custom results in a short viewport', (tester) async {
    tester.view
      ..physicalSize = const Size(640, 320)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    engine.onScan = (_) async => _capture(<String>['one', 'two', 'three']);
    await tester.pumpWidget(
      host(resultBuilder: (context, result) => Text('custom ${result.value}')),
    );
    await pick(tester);
    expect(find.text('custom one'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
