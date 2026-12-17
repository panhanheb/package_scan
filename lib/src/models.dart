import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Current high-level lifecycle state of a scanner controller.
enum ScannerState {
  idle,
  initializing,
  scanning,
  paused,
  stopped,
  permissionDenied,
  error,
  disposed,
}

/// Camera permission state reported by the scanner engine.
enum ScannerPermissionStatus { unknown, granted, denied }

/// Camera facing direction, independent of the selected scanner engine.
enum ScannerCameraFacing { front, back, external, unknown }

/// Scan delivery policy.
enum ScannerMode { single, continuous }

/// Common barcode formats. An empty format list in [ScannerConfig] means all.
enum ScannerBarcodeFormat {
  unknown,
  qrCode,
  microQrCode,
  code128,
  code39,
  code93,
  codabar,
  dataMatrix,
  ean8,
  ean13,
  upcA,
  upcE,
  itf,
  pdf417,
  aztec,
  maxiCode,
  dataBar,
  dataBarExpanded,
  dataBarLimited,
}

/// One decoded code. Scanned values are kept in memory only and are never logged.
@immutable
class ScannerResult {
  const ScannerResult({
    required this.value,
    required this.format,
    required this.timestamp,
    this.rawBytes,
    this.isValid = true,
    this.corners = const <Offset>[],
  });

  final String value;
  final ScannerBarcodeFormat format;
  final DateTime timestamp;
  final Uint8List? rawBytes;
  final bool isValid;
  final List<Offset> corners;

  ScannerResult copyWith({bool? isValid}) => ScannerResult(
    value: value,
    format: format,
    timestamp: timestamp,
    rawBytes: rawBytes,
    isValid: isValid ?? this.isValid,
    corners: corners,
  );
}

/// A structured, value-safe scanner failure.
@immutable
class ScannerError {
  const ScannerError({required this.code, required this.message, this.cause});

  final String code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'ScannerError($code: $message)';
}

/// Public snapshot of camera and permission state.
@immutable
class ScannerSnapshot {
  const ScannerSnapshot({
    this.permission = ScannerPermissionStatus.unknown,
    this.torchAvailable = false,
    this.torchEnabled = false,
    this.cameraFacing = ScannerCameraFacing.unknown,
    this.availableCameras,
    this.zoom = 1,
    this.isInitialized = false,
    this.isRunning = false,
    this.supportsZoom = false,
    this.supportsImageAnalysis = false,
    this.supportsFocusPoint = false,
    this.supportsScanWindow = false,
    this.error,
  });

  final ScannerPermissionStatus permission;
  final bool torchAvailable;
  final bool torchEnabled;
  final ScannerCameraFacing cameraFacing;
  final int? availableCameras;
  final double zoom;
  final bool isInitialized;
  final bool isRunning;
  final bool supportsZoom;
  final bool supportsImageAnalysis;
  final bool supportsScanWindow;

  /// Whether the engine can move the camera focus point on this platform.
  final bool supportsFocusPoint;
  final ScannerError? error;

  ScannerSnapshot copyWith({
    ScannerPermissionStatus? permission,
    bool? torchAvailable,
    bool? torchEnabled,
    ScannerCameraFacing? cameraFacing,
    int? availableCameras,
    double? zoom,
    bool? isInitialized,
    bool? isRunning,
    bool? supportsZoom,
    bool? supportsImageAnalysis,
    bool? supportsScanWindow,
    bool? supportsFocusPoint,
    ScannerError? error,
    bool clearError = false,
  }) => ScannerSnapshot(
    permission: permission ?? this.permission,
    torchAvailable: torchAvailable ?? this.torchAvailable,
    torchEnabled: torchEnabled ?? this.torchEnabled,
    cameraFacing: cameraFacing ?? this.cameraFacing,
    availableCameras: availableCameras ?? this.availableCameras,
    zoom: zoom ?? this.zoom,
    isInitialized: isInitialized ?? this.isInitialized,
    isRunning: isRunning ?? this.isRunning,
    supportsZoom: supportsZoom ?? this.supportsZoom,
    supportsImageAnalysis: supportsImageAnalysis ?? this.supportsImageAnalysis,
    supportsScanWindow: supportsScanWindow ?? this.supportsScanWindow,
    supportsFocusPoint: supportsFocusPoint ?? this.supportsFocusPoint,
    error: clearError ? null : error ?? this.error,
  );
}

/// Normalized frame data sent from an engine to a [FlexibleScannerController].
@immutable
class ScannerEngineBarcode {
  const ScannerEngineBarcode({
    required this.value,
    required this.format,
    this.rawBytes,
    this.corners = const <Offset>[],
  });

  final String value;
  final ScannerBarcodeFormat format;
  final Uint8List? rawBytes;
  final List<Offset> corners;
}

@immutable
class ScannerEngineCapture {
  const ScannerEngineCapture(this.barcodes, {this.imageSize = Size.zero});

  final List<ScannerEngineBarcode> barcodes;

  /// Size of the camera input image the barcode corners were measured in.
  /// [Size.zero] when the engine does not report it.
  final Size imageSize;
}

/// Lifecycle and capability state emitted by an engine.
@immutable
class ScannerEngineState {
  const ScannerEngineState({
    this.permission = ScannerPermissionStatus.unknown,
    this.torchAvailable = false,
    this.torchEnabled = false,
    this.cameraFacing = ScannerCameraFacing.unknown,
    this.availableCameras,
    this.zoom = 1,
    this.isInitialized = false,
    this.isRunning = false,
    this.isStarting = false,
    this.supportsZoom = false,
    this.supportsImageAnalysis = false,
    this.supportsFocusPoint = false,
    this.supportsScanWindow = false,
    this.error,
  });

  final ScannerPermissionStatus permission;
  final bool torchAvailable;
  final bool torchEnabled;
  final ScannerCameraFacing cameraFacing;
  final int? availableCameras;
  final double zoom;
  final bool isInitialized;
  final bool isRunning;
  final bool isStarting;
  final bool supportsZoom;
  final bool supportsImageAnalysis;
  final bool supportsScanWindow;

  /// Whether the engine can move the camera focus point on this platform.
  final bool supportsFocusPoint;
  final ScannerError? error;
}

/// Validator hook for scanned data.
typedef ScannerResultValidator = Future<bool> Function(ScannerResult result);

/// A custom camera permission strategy. The default engine requests permission
/// when its camera starts; applications may inject their own permission flow.
abstract interface class ScannerPermissionHandler {
  Future<ScannerPermissionStatus> requestCameraPermission();
}

/// Converts a normalized string format to this package's stable enum.
ScannerBarcodeFormat scannerFormatFromName(String name) {
  for (final format in ScannerBarcodeFormat.values) {
    if (format.name.toLowerCase() == name.toLowerCase()) return format;
  }
  if (name.toLowerCase() == 'itf14' || name.toLowerCase() == 'itf2of5') {
    return ScannerBarcodeFormat.itf;
  }
  return ScannerBarcodeFormat.unknown;
}

/// One live barcode outline reported by the engine for the current frame.
///
/// A detection intentionally carries geometry and format only. Decoded values
/// are delivered through [ScannerResult] so that overlay rendering never holds
/// on to scanned data.
@immutable
class ScannerDetection {
  const ScannerDetection({
    required this.format,
    this.corners = const <Offset>[],
  });

  final ScannerBarcodeFormat format;

  /// Corner points in the camera input coordinate space described by
  /// [ScannerDetectionFrame.imageSize]. Empty when the engine cannot report
  /// corners, which is the case for some web barcode types.
  final List<Offset> corners;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerDetection &&
          other.format == format &&
          listEquals(other.corners, corners);

  @override
  int get hashCode => Object.hash(format, Object.hashAll(corners));
}

/// The set of outlines seen in one camera frame.
@immutable
class ScannerDetectionFrame {
  const ScannerDetectionFrame({
    this.detections = const <ScannerDetection>[],
    this.imageSize = Size.zero,
    this.sequence = 0,
  });

  /// An empty frame, used before the first detection and after a reset.
  static const ScannerDetectionFrame empty = ScannerDetectionFrame();

  final List<ScannerDetection> detections;

  /// Size of the camera input the corners were measured in. [Size.zero] when
  /// the engine does not report it, in which case outlines cannot be mapped
  /// onto the preview.
  final Size imageSize;

  /// Increments once per reported frame, so listeners can distinguish a
  /// repeated detection from a new one.
  final int sequence;

  bool get isEmpty => detections.isEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerDetectionFrame &&
          other.sequence == sequence &&
          other.imageSize == imageSize &&
          listEquals(other.detections, detections);

  @override
  int get hashCode =>
      Object.hash(sequence, imageSize, Object.hashAll(detections));
}

/// Optional engine capability: moving the camera's focus point.
///
/// Implemented as a separate interface so that adding focus support does not
/// break existing [ScannerEngine] implementations. A controller checks for this
/// interface at runtime and reports the result through
/// [ScannerSnapshot.supportsFocusPoint].
abstract interface class ScannerFocusCapableEngine {
  /// Move the camera focus to [position], expressed in normalized preview
  /// coordinates between `Offset.zero` and `Offset(1, 1)`.
  Future<void> setFocusPoint(Offset position);
}
