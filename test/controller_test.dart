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

    test('publishes detection outlines for every visible barcode', () async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(
        engine: engine,
        config: const ScannerConfig(
          mode: ScannerMode.continuous,
          duplicateWindow: Duration(seconds: 60),
        ),
      );

      await controller.start();
      expect(controller.detections.value.isEmpty, isTrue);

      engine.emit(<ScannerEngineBarcode>[
        const ScannerEngineBarcode(
          value: 'one',
          format: ScannerBarcodeFormat.qrCode,
          corners: <Offset>[Offset(0, 0), Offset(5, 0), Offset(5, 5)],
        ),
        // Reported without corners, so it cannot be outlined.
        const ScannerEngineBarcode(
          value: 'two',
          format: ScannerBarcodeFormat.qrCode,
        ),
      ], imageSize: const Size(640, 480));
      await Future<void>.delayed(Duration.zero);

      final frame = controller.detections.value;
      expect(frame.detections, hasLength(1));
      expect(frame.detections.single.format, ScannerBarcodeFormat.qrCode);
      expect(frame.imageSize, const Size(640, 480));
      expect(frame.sequence, 1);

      await controller.dispose();
    });

    test(
      'keeps reporting outlines for codes suppressed as duplicates',
      () async {
        final engine = FakeScannerEngine();
        final controller = FlexibleScannerController(
          engine: engine,
          config: const ScannerConfig(
            mode: ScannerMode.continuous,
            duplicateWindow: Duration(seconds: 60),
          ),
        );
        final values = <String>[];
        final subscription = controller.results.listen(
          (r) => values.add(r.value),
        );

        await controller.start();
        for (var i = 0; i < 2; i++) {
          engine.emit(<ScannerEngineBarcode>[
            const ScannerEngineBarcode(
              value: 'same',
              format: ScannerBarcodeFormat.qrCode,
              corners: <Offset>[Offset(0, 0), Offset(5, 0), Offset(5, 5)],
            ),
          ], imageSize: const Size(100, 100));
          await Future<void>.delayed(Duration.zero);
        }

        expect(values, <String>['same'], reason: 'the repeat is suppressed');
        expect(controller.detections.value.detections, hasLength(1));
        expect(controller.detections.value.sequence, 2);

        await subscription.cancel();
        await controller.dispose();
      },
    );

    test('clears detections on stop and on reset', () async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(
        engine: engine,
        config: const ScannerConfig(mode: ScannerMode.continuous),
      );

      await controller.start();
      engine.emit(<ScannerEngineBarcode>[
        const ScannerEngineBarcode(
          value: 'one',
          format: ScannerBarcodeFormat.qrCode,
          corners: <Offset>[Offset(0, 0), Offset(5, 0), Offset(5, 5)],
        ),
      ], imageSize: const Size(100, 100));
      await Future<void>.delayed(Duration.zero);
      expect(controller.detections.value.isEmpty, isFalse);

      await controller.stop();
      expect(controller.detections.value.isEmpty, isTrue);

      await controller.dispose();
    });

    test(
      'setFocusPoint is a no-op for an engine without focus support',
      () async {
        final engine = FakeScannerEngine();
        final controller = FlexibleScannerController(
          engine: engine,
          config: const ScannerConfig(autoStart: false),
        );

        await controller.start();
        expect(controller.supportsFocusPoint, isFalse);
        // Must resolve rather than throw, so a tap handler can call it blindly.
        await controller.setFocusPoint(const Offset(0.5, 0.5));

        await controller.dispose();
      },
    );

    test(
      'setFocusPoint clamps and forwards to a focus-capable engine',
      () async {
        final engine = FocusFakeScannerEngine();
        final controller = FlexibleScannerController(
          engine: engine,
          config: const ScannerConfig(autoStart: false),
        );

        await controller.start();
        await controller.setFocusPoint(const Offset(0.25, 0.75));
        await controller.setFocusPoint(const Offset(-2, 4));

        expect(engine.focusPoints, <Offset>[
          const Offset(0.25, 0.75),
          const Offset(0, 1),
        ]);
        expect(
          () => controller.setFocusPoint(const Offset(double.nan, 0)),
          throwsArgumentError,
        );

        await controller.dispose();
      },
    );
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

/// A fake engine that also reports the optional focus capability.
class FocusFakeScannerEngine extends FakeScannerEngine
    implements ScannerFocusCapableEngine {
  final List<Offset> focusPoints = <Offset>[];

  @override
  Future<void> setFocusPoint(Offset position) async =>
      focusPoints.add(position);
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

  void emit(List<ScannerEngineBarcode> barcodes, {Size imageSize = Size.zero}) {
    _captures.add(ScannerEngineCapture(barcodes, imageSize: imageSize));
  }

  @override
  Future<void> dispose() async {
    disposeCount++;
    await _captures.close();
    _state.dispose();
  }
}
