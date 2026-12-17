import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

/// A [ScannerEngine] that records calls and emits captures on demand.
///
/// It implements only the base interface, which keeps it a regression test for
/// the promise that an existing engine keeps compiling after the motion APIs
/// were added.
class FakeScannerEngine implements ScannerEngine {
  final ValueNotifier<ScannerEngineState> _state =
      ValueNotifier<ScannerEngineState>(const ScannerEngineState());
  final StreamController<ScannerEngineCapture> _captures =
      StreamController<ScannerEngineCapture>.broadcast();

  int disposeCount = 0;
  int startCount = 0;
  int stopCount = 0;

  @override
  ValueListenable<ScannerEngineState> get state => _state;

  @override
  Stream<ScannerEngineCapture> get captures => _captures.stream;

  /// Push a capture through the engine's stream.
  void emit(
    List<ScannerEngineBarcode> barcodes, {
    Size imageSize = Size.zero,
  }) => _captures.add(ScannerEngineCapture(barcodes, imageSize: imageSize));

  /// Replace the engine's reported state.
  void setState(ScannerEngineState state) => _state.value = state;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> start() async {
    startCount++;
    _state.value = const ScannerEngineState(
      isInitialized: true,
      isRunning: true,
      permission: ScannerPermissionStatus.granted,
    );
  }

  @override
  Future<void> stop() async {
    stopCount++;
    _state.value = const ScannerEngineState(isInitialized: true);
  }

  @override
  Future<void> pause() async {
    _state.value = const ScannerEngineState(isInitialized: true);
  }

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

  @override
  Future<void> dispose() {
    disposeCount++;
    unawaited(_captures.close());
    _state.dispose();
    return SynchronousFuture<void>(null);
  }
}

/// A fake engine that also implements the optional focus capability.
class FocusCapableFakeEngine extends FakeScannerEngine
    implements ScannerFocusCapableEngine {
  final List<Offset> focusPoints = <Offset>[];

  @override
  Future<void> setFocusPoint(Offset position) async =>
      focusPoints.add(position);
}
