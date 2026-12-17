import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart' as mobile;

import 'config.dart';
import 'models.dart';

/// Camera and decoding interface used by [FlexibleScannerController].
/// Implement this interface to connect a different scanner engine.
abstract interface class ScannerEngine {
  ValueListenable<ScannerEngineState> get state;
  Stream<ScannerEngineCapture> get captures;

  Future<void> initialize();
  Future<void> start();
  Future<void> stop();
  Future<void> pause();
  Future<void> resume();
  Future<void> toggleTorch();
  Future<void> switchCamera();
  Future<void> setZoom(double zoom);
  Future<void> resetZoom();
  Future<ScannerEngineCapture?> scanImage(String path);
  Widget buildCameraView({Rect? scanWindow, BoxFit fit = BoxFit.cover});
  Future<void> dispose();
}

/// [ScannerEngine] implementation backed by `mobile_scanner`.
class MobileScannerEngine implements ScannerEngine, ScannerFocusCapableEngine {
  MobileScannerEngine({ScannerConfig config = const ScannerConfig()})
    : _config = config,
      _controller = mobile.MobileScannerController(
        autoStart: false,
        facing: _toMobileFacing(config.initialFacing),
        formats: config.formats.map(_toMobileFormat).toList(growable: false),
        detectionSpeed: mobile.DetectionSpeed.normal,
        detectionTimeoutMs: config.detectionTimeout.inMilliseconds,
        initialZoom: config.initialZoom,
      ) {
    _controller.addListener(_syncState);
    _captureSubscription = _controller.barcodes.listen(
      (capture) => _captures.add(_mapCapture(capture)),
      onError: (Object error, StackTrace stackTrace) =>
          _captures.addError(_mapException(error), stackTrace),
    );
    _syncState();
  }

  final ScannerConfig _config;
  final mobile.MobileScannerController _controller;
  final ValueNotifier<ScannerEngineState> _state =
      ValueNotifier<ScannerEngineState>(const ScannerEngineState());
  final StreamController<ScannerEngineCapture> _captures =
      StreamController<ScannerEngineCapture>.broadcast();
  late final StreamSubscription<mobile.BarcodeCapture> _captureSubscription;
  bool _disposed = false;

  @override
  ValueListenable<ScannerEngineState> get state => _state;

  @override
  Stream<ScannerEngineCapture> get captures => _captures.stream;

  @override
  Future<void> initialize() async {
    if (_disposed) throw StateError('Scanner engine has been disposed.');
  }

  @override
  Future<void> start() => _controller.start();

  @override
  Future<void> stop() => _controller.stop();

  @override
  Future<void> pause() => _controller.pause();

  @override
  Future<void> resume() => _controller.start();

  @override
  Future<void> toggleTorch() => _controller.toggleTorch();

  @override
  Future<void> switchCamera() => _controller.switchCamera();

  @override
  Future<void> setZoom(double zoom) =>
      _controller.setZoomScale(zoom.clamp(0, 1).toDouble());

  @override
  Future<void> resetZoom() => _controller.resetZoomScale();

  /// Move the camera focus point. Does nothing on platforms that
  /// `mobile_scanner` does not implement a focus point for.
  @override
  Future<void> setFocusPoint(Offset position) async {
    if (!_supportsFocusPoint) return;
    await _controller.setFocusPoint(position);
  }

  @override
  Future<ScannerEngineCapture?> scanImage(String path) async {
    final capture = await _controller.analyzeImage(
      path,
      formats: _config.formats.map(_toMobileFormat).toList(growable: false),
    );
    return capture == null ? null : _mapCapture(capture);
  }

  @override
  Widget buildCameraView({Rect? scanWindow, BoxFit fit = BoxFit.cover}) =>
      mobile.MobileScanner(
        controller: _controller,
        fit: fit,
        scanWindow: scanWindow,
        useAppLifecycleState: false,
      );

  void _syncState() {
    if (_disposed) return;
    final value = _controller.value;
    final exception = value.error;
    final denied =
        exception?.errorCode == mobile.MobileScannerErrorCode.permissionDenied;
    _state.value = ScannerEngineState(
      permission: denied
          ? ScannerPermissionStatus.denied
          : value.hasCameraPermission
          ? ScannerPermissionStatus.granted
          : ScannerPermissionStatus.unknown,
      torchAvailable: value.torchState != mobile.TorchState.unavailable,
      torchEnabled: value.torchState == mobile.TorchState.on,
      cameraFacing: switch (value.cameraDirection) {
        mobile.CameraFacing.front => ScannerCameraFacing.front,
        mobile.CameraFacing.back => ScannerCameraFacing.back,
        mobile.CameraFacing.external => ScannerCameraFacing.external,
        mobile.CameraFacing.unknown => ScannerCameraFacing.unknown,
      },
      availableCameras: value.availableCameras,
      zoom: value.zoomScale,
      isInitialized: value.isInitialized,
      isRunning: value.isRunning,
      isStarting: value.isStarting,
      supportsZoom: _supportsNativeCameraFeatures,
      supportsImageAnalysis: _supportsNativeCameraFeatures,
      supportsScanWindow: !kIsWeb,
      supportsFocusPoint: _supportsFocusPoint,
      error: exception == null
          ? null
          : ScannerError(
              code: exception.errorCode.name,
              message: denied
                  ? 'Camera permission was denied.'
                  : 'Scanner engine error.',
              cause: exception,
            ),
    );
  }

  static ScannerEngineCapture _mapCapture(mobile.BarcodeCapture capture) {
    final barcodes = <ScannerEngineBarcode>[];
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue ?? barcode.displayValue;
      if (value == null) continue;
      barcodes.add(
        ScannerEngineBarcode(
          value: value,
          format: scannerFormatFromName(barcode.format.name),
          rawBytes: switch (barcode.rawDecodedBytes) {
            mobile.DecodedBarcodeBytes(:final bytes) => bytes,
            mobile.DecodedVisionBarcodeBytes(:final bytes) => bytes,
            _ => null,
          },
          corners: List<Offset>.unmodifiable(barcode.corners),
        ),
      );
    }
    return ScannerEngineCapture(
      List.unmodifiable(barcodes),
      imageSize: capture.size,
    );
  }

  static ScannerError _mapException(Object error) => ScannerError(
    code: error is mobile.MobileScannerException
        ? error.errorCode.name
        : 'engine_error',
    message: 'Scanner engine error.',
    cause: error,
  );

  /// Only Android and iOS implement a focus point in `mobile_scanner`.
  static bool get _supportsFocusPoint =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool get _supportsNativeCameraFeatures =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static mobile.CameraFacing _toMobileFacing(ScannerCameraFacing facing) =>
      switch (facing) {
        ScannerCameraFacing.front => mobile.CameraFacing.front,
        ScannerCameraFacing.external => mobile.CameraFacing.external,
        ScannerCameraFacing.back ||
        ScannerCameraFacing.unknown => mobile.CameraFacing.back,
      };

  static mobile.BarcodeFormat _toMobileFormat(ScannerBarcodeFormat format) =>
      switch (format) {
        ScannerBarcodeFormat.unknown => mobile.BarcodeFormat.unknown,
        ScannerBarcodeFormat.qrCode => mobile.BarcodeFormat.qrCode,
        ScannerBarcodeFormat.microQrCode => mobile.BarcodeFormat.microQrCode,
        ScannerBarcodeFormat.code128 => mobile.BarcodeFormat.code128,
        ScannerBarcodeFormat.code39 => mobile.BarcodeFormat.code39,
        ScannerBarcodeFormat.code93 => mobile.BarcodeFormat.code93,
        ScannerBarcodeFormat.codabar => mobile.BarcodeFormat.codabar,
        ScannerBarcodeFormat.dataMatrix => mobile.BarcodeFormat.dataMatrix,
        ScannerBarcodeFormat.ean8 => mobile.BarcodeFormat.ean8,
        ScannerBarcodeFormat.ean13 => mobile.BarcodeFormat.ean13,
        ScannerBarcodeFormat.upcA => mobile.BarcodeFormat.upcA,
        ScannerBarcodeFormat.upcE => mobile.BarcodeFormat.upcE,
        ScannerBarcodeFormat.itf => mobile.BarcodeFormat.itf14,
        ScannerBarcodeFormat.pdf417 => mobile.BarcodeFormat.pdf417,
        ScannerBarcodeFormat.aztec => mobile.BarcodeFormat.aztec,
        ScannerBarcodeFormat.maxiCode => mobile.BarcodeFormat.maxiCode,
        ScannerBarcodeFormat.dataBar => mobile.BarcodeFormat.dataBar,
        ScannerBarcodeFormat.dataBarExpanded =>
          mobile.BarcodeFormat.dataBarExpanded,
        ScannerBarcodeFormat.dataBarLimited =>
          mobile.BarcodeFormat.dataBarLimited,
      };

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _controller.removeListener(_syncState);
    await _captureSubscription.cancel();
    unawaited(_captures.close());
    await _controller.dispose();
    _state.dispose();
  }
}
