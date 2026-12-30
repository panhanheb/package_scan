import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'animation.dart';
import 'models.dart';
import 'overlay.dart';

/// How a successfully scanned result is presented by [FlexibleScannerView].
enum ScannerResultPresentation { none, overlay, dialog, bottomSheet }

/// Feedback callbacks run after a validated result is emitted.
@immutable
class ScannerFeedbackConfig {
  const ScannerFeedbackConfig({
    this.vibrate = false,
    this.playSound,
    this.onScan,
  });

  final bool vibrate;
  final FutureOr<void> Function()? playSound;
  final FutureOr<void> Function(ScannerResult result)? onScan;

  ScannerFeedbackConfig copyWith({
    bool? vibrate,
    FutureOr<void> Function()? playSound,
    FutureOr<void> Function(ScannerResult result)? onScan,
    bool clearPlaySound = false,
    bool clearOnScan = false,
  }) => ScannerFeedbackConfig(
    vibrate: vibrate ?? this.vibrate,
    playSound: clearPlaySound ? null : playSound ?? this.playSound,
    onScan: clearOnScan ? null : onScan ?? this.onScan,
  );
}

/// Scanner behavior and detection options.
@immutable
class ScannerConfig {
  const ScannerConfig({
    this.mode = ScannerMode.single,
    this.formats = const <ScannerBarcodeFormat>[],
    this.detectionTimeout = const Duration(milliseconds: 250),
    this.scanCooldown = Duration.zero,
    this.duplicateWindow = const Duration(seconds: 2),
    this.preventDuplicates = true,
    this.detectMultipleBarcodes = true,
    this.autoStart = true,
    this.initialFacing = ScannerCameraFacing.back,
    this.initialZoom = 1,
    this.scanWindow,
    this.overlay = const ScannerOverlayConfig(),
    this.motion = const ScannerMotionConfig(),
    this.feedback = const ScannerFeedbackConfig(),
    this.validator,
    this.permissionHandler,
    this.imagePicker,
    this.autoCloseOnResult = false,
    this.previewPickedImage = false,
    this.manualCapture = false,
    this.resultPresentation = ScannerResultPresentation.overlay,
  }) : assert(initialZoom >= 0 && initialZoom <= 1);

  final ScannerMode mode;
  final List<ScannerBarcodeFormat> formats;
  final Duration detectionTimeout;
  final Duration scanCooldown;
  final Duration duplicateWindow;
  final bool preventDuplicates;
  final bool detectMultipleBarcodes;
  final bool autoStart;
  final ScannerCameraFacing initialFacing;

  /// Normalized zoom from 0 to 1 as required by mobile_scanner.
  final double initialZoom;

  /// A preview-relative detection rectangle. Engine support varies by platform.
  final Rect? scanWindow;
  final ScannerOverlayConfig overlay;

  /// Motion and animation behaviour of the default scanner UI.
  final ScannerMotionConfig motion;
  final ScannerFeedbackConfig feedback;
  final ScannerResultValidator? validator;
  final ScannerPermissionHandler? permissionHandler;

  /// Optional platform image picker. Return an image path or null if cancelled.
  final Future<String?> Function()? imagePicker;

  /// Whether picking an image from the gallery opens a fullscreen
  /// preview of it before the scan result is reported.
  ///
  /// Off by default, so the gallery flow behaves as it always has.
  final bool previewPickedImage;

  /// Whether camera codes wait for [FlexibleScannerController.capture] instead
  /// of being accepted as soon as they are seen.
  ///
  /// Picked images and typed codes are unaffected.
  final bool manualCapture;
  final bool autoCloseOnResult;
  final ScannerResultPresentation resultPresentation;

  ScannerConfig copyWith({
    ScannerMode? mode,
    List<ScannerBarcodeFormat>? formats,
    Duration? detectionTimeout,
    Duration? scanCooldown,
    Duration? duplicateWindow,
    bool? preventDuplicates,
    bool? detectMultipleBarcodes,
    bool? autoStart,
    ScannerCameraFacing? initialFacing,
    double? initialZoom,
    Rect? scanWindow,
    ScannerOverlayConfig? overlay,
    ScannerMotionConfig? motion,
    ScannerFeedbackConfig? feedback,
    ScannerResultValidator? validator,
    ScannerPermissionHandler? permissionHandler,
    Future<String?> Function()? imagePicker,
    bool? autoCloseOnResult,
    bool? previewPickedImage,
    bool? manualCapture,
    ScannerResultPresentation? resultPresentation,
    bool clearScanWindow = false,
    bool clearValidator = false,
    bool clearPermissionHandler = false,
    bool clearImagePicker = false,
  }) => ScannerConfig(
    mode: mode ?? this.mode,
    formats: List.unmodifiable(formats ?? this.formats),
    detectionTimeout: detectionTimeout ?? this.detectionTimeout,
    scanCooldown: scanCooldown ?? this.scanCooldown,
    duplicateWindow: duplicateWindow ?? this.duplicateWindow,
    preventDuplicates: preventDuplicates ?? this.preventDuplicates,
    detectMultipleBarcodes:
        detectMultipleBarcodes ?? this.detectMultipleBarcodes,
    autoStart: autoStart ?? this.autoStart,
    initialFacing: initialFacing ?? this.initialFacing,
    initialZoom: initialZoom ?? this.initialZoom,
    scanWindow: clearScanWindow ? null : scanWindow ?? this.scanWindow,
    overlay: overlay ?? this.overlay,
    motion: motion ?? this.motion,
    feedback: feedback ?? this.feedback,
    validator: clearValidator ? null : validator ?? this.validator,
    permissionHandler: clearPermissionHandler
        ? null
        : permissionHandler ?? this.permissionHandler,
    imagePicker: clearImagePicker ? null : imagePicker ?? this.imagePicker,
    autoCloseOnResult: autoCloseOnResult ?? this.autoCloseOnResult,
    previewPickedImage: previewPickedImage ?? this.previewPickedImage,
    manualCapture: manualCapture ?? this.manualCapture,
    resultPresentation: resultPresentation ?? this.resultPresentation,
  );
}

/// Default color and shape styling for scanner-owned widgets.
@immutable
class ScannerThemeData {
  const ScannerThemeData({
    this.primaryColor = Colors.white,
    this.accentColor = Colors.lightGreenAccent,
    this.overlayColor = const Color(0x99000000),
    this.controlBackgroundColor = const Color(0x66000000),
    this.textStyle = const TextStyle(color: Colors.white),
    this.iconSize = 28,
    this.controlSize = 48,
    this.successColor = const Color(0xFF69F0AE),
    this.errorColor = const Color(0xFFFF5252),
    this.detectionColor,
    this.controlBorderRadius = 32,
  });

  final Color primaryColor;
  final Color accentColor;
  final Color overlayColor;
  final Color controlBackgroundColor;
  final TextStyle textStyle;
  final double iconSize;
  final double controlSize;

  /// Used by the success animation and the result panel.
  final Color successColor;

  /// Used by the invalid-result panel and error messages.
  final Color errorColor;

  /// Outline colour for live detections. Falls back to [accentColor].
  final Color? detectionColor;
  final double controlBorderRadius;

  ScannerThemeData copyWith({
    Color? primaryColor,
    Color? accentColor,
    Color? overlayColor,
    Color? controlBackgroundColor,
    TextStyle? textStyle,
    double? iconSize,
    double? controlSize,
    Color? successColor,
    Color? errorColor,
    Color? detectionColor,
    double? controlBorderRadius,
  }) => ScannerThemeData(
    primaryColor: primaryColor ?? this.primaryColor,
    accentColor: accentColor ?? this.accentColor,
    overlayColor: overlayColor ?? this.overlayColor,
    controlBackgroundColor:
        controlBackgroundColor ?? this.controlBackgroundColor,
    textStyle: textStyle ?? this.textStyle,
    iconSize: iconSize ?? this.iconSize,
    controlSize: controlSize ?? this.controlSize,
    successColor: successColor ?? this.successColor,
    errorColor: errorColor ?? this.errorColor,
    detectionColor: detectionColor ?? this.detectionColor,
    controlBorderRadius: controlBorderRadius ?? this.controlBorderRadius,
  );
}

/// All default user-facing scanner strings.
@immutable
class ScannerLocalization {
  const ScannerLocalization({
    this.title = 'Scan code',
    this.instruction = 'Align a code within the frame',
    this.loading = 'Starting camera…',
    this.permission = 'Camera access is required to scan codes.',
    this.error = 'The camera could not be started.',
    this.invalid = 'This code is not valid.',
    this.success = 'Code scanned',
    this.emptyResult = 'No code found in this image.',
    this.manualEntry = 'Enter code manually',
    this.cancel = 'Cancel',
    this.submit = 'Scan',
    this.flashlight = 'Toggle flashlight',
    this.switchCamera = 'Switch camera',
    this.gallery = 'Scan from gallery',
    this.zoom = 'Zoom',
    this.close = 'Close scanner',
    this.focus = 'Tap to focus the camera',
    this.detected = 'Code detected',
    this.resultTitle = 'Scan result',
    this.imagePreview = 'Picked image',
    this.imagePreviewEmpty = 'No image selected',
    this.imagePreviewError = 'This image could not be opened.',
    this.closePreview = 'Close preview',
    this.imageScanTitle = 'Scan image',
    this.imageScanInstruction = 'Choose an image that contains a code',
    this.imageScanning = 'Looking for codes…',
    this.imageScanError = 'This image could not be scanned.',
    this.imageScanUnsupported =
        'Image scanning is not available on this device.',
    this.pickImage = 'Choose image',
    this.pickAnotherImage = 'Choose another image',
    this.flashButton = 'Flash',
    this.uploadImage = 'Upload Image',
    this.guideSkip = 'Skip',
    this.guideNext = 'Next',
    this.guideDone = 'Get started',
    this.captureInstruction = 'Fit the code in the frame, then tap the button',
    this.capture = 'Scan the code in view',
    this.captureEmpty = 'No code in view. Try again.',
    this.flashOn = 'On',
    this.flashOff = 'Off',
    this.zoomWide = 'Wide',
    this.zoomClose = 'Close',
    this.importImage = 'Import',
    this.enterCode = 'Enter code',
  });

  final String title;
  final String instruction;
  final String loading;
  final String permission;
  final String error;
  final String invalid;
  final String success;
  final String emptyResult;
  final String manualEntry;
  final String cancel;
  final String submit;
  final String flashlight;
  final String switchCamera;
  final String gallery;
  final String zoom;
  final String close;

  /// Accessibility hint for the tap-to-focus gesture.
  final String focus;

  /// Announced when a barcode outline appears on screen.
  final String detected;
  final String resultTitle;

  /// Title shown above the picked-image preview.
  final String imagePreview;

  /// Shown when the preview opens with no image.
  final String imagePreviewEmpty;

  /// Shown when the picked image cannot be decoded.
  final String imagePreviewError;
  final String closePreview;

  /// Title of the image-only scanner.
  final String imageScanTitle;

  /// Shown by the image scanner before anything is picked.
  final String imageScanInstruction;
  final String imageScanning;
  final String imageScanError;

  /// Shown when the engine cannot analyze images on this platform.
  final String imageScanUnsupported;
  final String pickImage;
  final String pickAnotherImage;

  /// Visible button labels of the card scanner screen.
  final String flashButton;
  final String uploadImage;

  /// Buttons of the scanning guide.
  final String guideSkip;
  final String guideNext;
  final String guideDone;

  /// Shown by the capture screen while it has a shutter.
  final String captureInstruction;

  /// Accessibility label of the shutter.
  final String capture;

  /// Shown when the shutter is pressed with no code in view.
  final String captureEmpty;

  /// Visible labels of the capture screen's flash, zoom, and side buttons.
  final String flashOn;
  final String flashOff;
  final String zoomWide;
  final String zoomClose;
  final String importImage;
  final String enterCode;

  ScannerLocalization copyWith({
    String? title,
    String? instruction,
    String? loading,
    String? permission,
    String? error,
    String? invalid,
    String? success,
    String? emptyResult,
    String? manualEntry,
    String? cancel,
    String? submit,
    String? flashlight,
    String? switchCamera,
    String? gallery,
    String? zoom,
    String? close,
    String? focus,
    String? detected,
    String? resultTitle,
    String? imagePreview,
    String? imagePreviewEmpty,
    String? imagePreviewError,
    String? closePreview,
    String? imageScanTitle,
    String? imageScanInstruction,
    String? imageScanning,
    String? imageScanError,
    String? imageScanUnsupported,
    String? pickImage,
    String? pickAnotherImage,
    String? flashButton,
    String? uploadImage,
    String? guideSkip,
    String? guideNext,
    String? guideDone,
    String? captureInstruction,
    String? capture,
    String? captureEmpty,
    String? flashOn,
    String? flashOff,
    String? zoomWide,
    String? zoomClose,
    String? importImage,
    String? enterCode,
  }) => ScannerLocalization(
    title: title ?? this.title,
    instruction: instruction ?? this.instruction,
    loading: loading ?? this.loading,
    permission: permission ?? this.permission,
    error: error ?? this.error,
    invalid: invalid ?? this.invalid,
    success: success ?? this.success,
    emptyResult: emptyResult ?? this.emptyResult,
    manualEntry: manualEntry ?? this.manualEntry,
    cancel: cancel ?? this.cancel,
    submit: submit ?? this.submit,
    flashlight: flashlight ?? this.flashlight,
    switchCamera: switchCamera ?? this.switchCamera,
    gallery: gallery ?? this.gallery,
    zoom: zoom ?? this.zoom,
    close: close ?? this.close,
    focus: focus ?? this.focus,
    detected: detected ?? this.detected,
    resultTitle: resultTitle ?? this.resultTitle,
    imagePreview: imagePreview ?? this.imagePreview,
    imagePreviewEmpty: imagePreviewEmpty ?? this.imagePreviewEmpty,
    imagePreviewError: imagePreviewError ?? this.imagePreviewError,
    closePreview: closePreview ?? this.closePreview,
    imageScanTitle: imageScanTitle ?? this.imageScanTitle,
    imageScanInstruction: imageScanInstruction ?? this.imageScanInstruction,
    imageScanning: imageScanning ?? this.imageScanning,
    imageScanError: imageScanError ?? this.imageScanError,
    imageScanUnsupported: imageScanUnsupported ?? this.imageScanUnsupported,
    pickImage: pickImage ?? this.pickImage,
    pickAnotherImage: pickAnotherImage ?? this.pickAnotherImage,
    flashButton: flashButton ?? this.flashButton,
    uploadImage: uploadImage ?? this.uploadImage,
    guideSkip: guideSkip ?? this.guideSkip,
    guideNext: guideNext ?? this.guideNext,
    guideDone: guideDone ?? this.guideDone,
    captureInstruction: captureInstruction ?? this.captureInstruction,
    capture: capture ?? this.capture,
    captureEmpty: captureEmpty ?? this.captureEmpty,
    flashOn: flashOn ?? this.flashOn,
    flashOff: flashOff ?? this.flashOff,
    zoomWide: zoomWide ?? this.zoomWide,
    zoomClose: zoomClose ?? this.zoomClose,
    importImage: importImage ?? this.importImage,
    enterCode: enterCode ?? this.enterCode,
  );
}
