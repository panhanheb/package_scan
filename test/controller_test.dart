import 'dart:async';

import 'package:mobileapp_scanner/mobileapp_scanner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FlexibleScannerController', () {
    test('emits multiple barcodes and suppresses duplicates', () async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(
        engine: engine,
        config: const ScannerConfig(
          mode: ScannerMode.continuous,
          duplicateWindow: Duration(seconds: 60),
        ),
      );
      final values = <String>[];
      final subscription = controller.results.listen((result) {
        values.add(result.value);
      });

      await controller.start();
      engine.emit(<ScannerEngineBarcode>[_barcode('one'), _barcode('two')]);
      engine.emit(<ScannerEngineBarcode>[_barcode('one')]);
      await Future<void>.delayed(Duration.zero);

      expect(values, <String>['one', 'two']);
      expect(controller.state.value, ScannerState.scanning);
      await subscription.cancel();
      await controller.dispose();
      expect(engine.disposeCount, 1);
    });

    test(
      'prevents concurrent async validators from duplicating a result',
      () async {
        final validator = Completer<bool>();
        final engine = FakeScannerEngine();
        final controller = FlexibleScannerController(
          engine: engine,
          config: ScannerConfig(
            mode: ScannerMode.continuous,
            validator: (_) => validator.future,
          ),
        );
        final values = <String>[];
        final subscription = controller.results.listen((result) {
          values.add(result.value);
        });

        await controller.start();
        engine.emit(<ScannerEngineBarcode>[_barcode('same')]);
        engine.emit(<ScannerEngineBarcode>[_barcode('same')]);
        validator.complete(true);
        await Future<void>.delayed(Duration.zero);

        expect(values, <String>['same']);
        await subscription.cancel();
        await controller.dispose();
      },
    );

    test('single mode stops after the first valid result', () async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(engine: engine);
      final values = <String>[];
      final subscription = controller.results.listen((result) {
        values.add(result.value);
      });

      await controller.start();
      engine.emit(<ScannerEngineBarcode>[
        _barcode('first'),
        _barcode('second'),
      ]);
      await controller.stop();

      expect(values, <String>['first']);
      expect(engine.stopCount, greaterThanOrEqualTo(1));
      await subscription.cancel();
      await controller.dispose();
    });

    test('an invalid result is emitted and scanning continues', () async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(
        engine: engine,
        config: ScannerConfig(validator: (_) async => false),
      );
      final results = <ScannerResult>[];
      final subscription = controller.results.listen(results.add);

      await controller.start();
      engine.emit(<ScannerEngineBarcode>[_barcode('rejected')]);
      await Future<void>.delayed(Duration.zero);

      expect(results.single.isValid, isFalse);
      expect(engine.stopCount, 0);
      expect(controller.state.value, ScannerState.scanning);
      await subscription.cancel();
      await controller.dispose();
    });

    test('denied permission stops before starting the camera', () async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(
        engine: engine,
        config: const ScannerConfig(permissionHandler: DenyPermission()),
      );

      await controller.start();

      expect(controller.state.value, ScannerState.permissionDenied);
      expect(controller.permission, ScannerPermissionStatus.denied);
      expect(engine.startCount, 0);
      await controller.dispose();
    });

    test('surfaces engine start failures as scanner errors', () async {
      final engine = FakeScannerEngine()..failStart = true;
      final controller = FlexibleScannerController(engine: engine);

      await expectLater(controller.start(), throwsStateError);
      expect(controller.state.value, ScannerState.error);
      expect(controller.snapshot.value.error?.code, 'engine_error');
      await controller.dispose();
    });

    test('pauses in background and resumes only the active scanner', () async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(engine: engine);

      await controller.start();
      controller.didChangeAppLifecycleState(AppLifecycleState.paused);
      await Future<void>.delayed(const Duration(milliseconds: 1));

      expect(controller.state.value, ScannerState.paused);
      expect(engine.state.value.isRunning, isFalse);

      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await Future<void>.delayed(const Duration(milliseconds: 1));

      expect(controller.state.value, ScannerState.scanning);
      expect(engine.state.value.isRunning, isTrue);
      await controller.dispose();
    });

    test('dispose is idempotent and prevents later operations', () async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(engine: engine);

      await Future.wait<void>(<Future<void>>[
        controller.dispose(),
        controller.dispose(),
      ]);

      expect(engine.disposeCount, 1);
      await expectLater(controller.start(), throwsStateError);
    });
  });
}

ScannerEngineBarcode _barcode(String value) =>
    ScannerEngineBarcode(value: value, format: ScannerBarcodeFormat.qrCode);

class DenyPermission implements ScannerPermissionHandler {
  const DenyPermission();

  @override
  Future<ScannerPermissionStatus> requestCameraPermission() async =>
      ScannerPermissionStatus.denied;
}

class FakeScannerEngine implements ScannerEngine {
  final ValueNotifier<ScannerEngineState> _state =
      ValueNotifier<ScannerEngineState>(
        const ScannerEngineState(
          supportsZoom: true,
          supportsImageAnalysis: true,
          supportsScanWindow: true,
        ),
      );
  final StreamController<ScannerEngineCapture> _captures =
      StreamController<ScannerEngineCapture>.broadcast(sync: true);
  bool failStart = false;
  int startCount = 0;
  int stopCount = 0;
  int disposeCount = 0;

  @override
  ValueListenable<ScannerEngineState> get state => _state;

  @override
  Stream<ScannerEngineCapture> get captures => _captures.stream;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> start() async {
    startCount++;
    if (failStart) throw StateError('engine start failed');
    _state.value = const ScannerEngineState(
      permission: ScannerPermissionStatus.granted,
      isInitialized: true,
      isRunning: true,
      supportsZoom: true,
      supportsImageAnalysis: true,
      supportsScanWindow: true,
    );
  }

  @override
  Future<void> stop() async {
    stopCount++;
    _state.value = const ScannerEngineState(
      permission: ScannerPermissionStatus.granted,
      isInitialized: true,
      supportsZoom: true,
      supportsImageAnalysis: true,
      supportsScanWindow: true,
    );
  }

  @override
  Future<void> pause() async => stop();

  @override
  Future<void> resume() => start();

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

  void emit(List<ScannerEngineBarcode> barcodes) {
    _captures.add(ScannerEngineCapture(barcodes));
  }

  @override
  Future<void> dispose() async {
    disposeCount++;
    await _captures.close();
    _state.dispose();
  }
}
