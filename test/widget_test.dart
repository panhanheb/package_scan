import 'dart:async';

import 'package:flexible_scanner/flexible_scanner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('camera builder replaces the default engine preview', (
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
            showControls: false,
            showInstructions: false,
            builders: ScannerBuilders(
              cameraBuilder: (context, engine, controller, constraints) =>
                  const ColoredBox(
                    key: Key('custom-camera'),
                    color: Color(0xFF123456),
                  ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('custom-camera')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(controller.dispose);
  });

  testWidgets('layout builder replaces the complete default scanner UI', (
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
            builders: ScannerBuilders(
              layoutBuilder: (context, controller, state) =>
                  const Center(child: Text('replacement layout')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('replacement layout'), findsOneWidget);
    expect(find.byType(ScannerOverlay), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(controller.dispose);
  });

  testWidgets('result builder replaces the default result panel', (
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
            showControls: false,
            showInstructions: false,
            builders: ScannerBuilders(
              resultBuilder: (context, controller, result) =>
                  Text('custom result: ${result.value}'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await controller.submitCode('example');
    await tester.pump();

    expect(find.text('custom result: example'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(controller.dispose);
  });
}

class FakeScannerEngine implements ScannerEngine {
  final ValueNotifier<ScannerEngineState> _state =
      ValueNotifier<ScannerEngineState>(const ScannerEngineState());
  final StreamController<ScannerEngineCapture> _captures =
      StreamController<ScannerEngineCapture>.broadcast();

  @override
  ValueListenable<ScannerEngineState> get state => _state;

  @override
  Stream<ScannerEngineCapture> get captures => _captures.stream;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> toggleTorch() async {}

  @override
  Future<void> switchCamera() async {}

  @override
  Future<void> setZoom(double zoom) async {}

  @override
  Future<void> resetZoom() async {}

  @override
  Future<ScannerEngineCapture?> scanImage(String path) async => null;

  @override
  Widget buildCameraView({Rect? scanWindow, BoxFit fit = BoxFit.cover}) =>
      const ColoredBox(color: Color(0xFF000000));

  @override
  Future<void> dispose() {
    unawaited(_captures.close());
    _state.dispose();
    return SynchronousFuture<void>(null);
  }
}
