# API reference

The stable import is `package:mobileapp_scanner/mobileapp_scanner.dart`.

## Widgets

- `FlexibleScanner`: full-screen scaffold; creates a controller when none is supplied.
- `FlexibleScannerView`: embeddable camera, overlay, messages, and controls without a scaffold.
- `ScannerCardScreen`: full-screen scanner with a rounded camera card and labelled flash and upload buttons beneath it. `defaultOverlay` is the matching curved frame.
- `ScannerCaptureScreen`: camera-app layout with a flash switch, zoom choices, a shutter, and import and manual entry buttons. `defaultConfig` turns on `ScannerConfig.manualCapture`; `ScannerZoomPreset` describes a zoom choice.
- `ScannerConfig.manualCapture` and `FlexibleScannerController.capture()`: hold camera codes until a shutter of your own asks for the one in view.
- `ScannerGuideScreen`: onboarding built from `ScannerGuidePage`, `ScannerGuideTip`, and `ScannerGuideLabel`. Never opens the camera; skipping calls `onSkip`, or `onDone` when it is null.
- `FlexibleImageScanner`: full-screen image scanner that never starts the camera. Requires `imagePicker`; `onResults` receives the codes found in each image, and `resultBuilder` replaces the default result entry. A supplied `engine` stays owned by the caller.
- `ScannerOverlay`: default dim and cutout visual.
- `ScannerOverlayPainter`: painter used by `ScannerOverlay`, also usable in custom layouts.
- `ScannerAnimatedOverlay`, `ScannerDetectionBoxes`, `ScannerSuccessAnimation`, `ScannerFocusReticle`, `ScannerFlashlightButton`, and `ScannerResultSheet`: the animated layers and controls. See "Motion and animation" below.

## Controller

`FlexibleScannerController({ScannerConfig config, ScannerEngine? engine, bool ownsEngine = true})` exposes `state`, `snapshot`, `results`, `detections`, and `engine`.

Methods: `initialize`, `start`, `stop`, `pause`, `resume`, `toggleTorch`, `switchCamera`, `setZoom`, `resetZoom`, `setFocusPoint`, `scanImage`, `submitCode`, `reset`, and `dispose`. It also exposes `detections` and `supportsFocusPoint`.

`initialize()` prepares the engine but does not start the camera. `start()` initializes if required, requests camera access through the selected engine, and starts scanning. Image analysis errors (including unsupported platform errors) are returned to the caller and reflected in scanner error state. `dispose()` is idempotent.

## Engine

Implement `ScannerEngine` to use another camera/decoder. It supplies a `ValueListenable<ScannerEngineState>`, a `Stream<ScannerEngineCapture>`, camera lifecycle and control methods, image analysis, and `buildCameraView`. `MobileScannerEngine` is the default implementation.

Engine types `ScannerEngineState`, `ScannerEngineCapture`, and `ScannerEngineBarcode` are normalized package models. Do not expose a different engine's types in app-facing code.

An engine may additionally implement `ScannerFocusCapableEngine` to support camera focus points. That interface is optional and separate, so `ScannerEngine` implementations written against `0.1.x` keep compiling.

## Models

- `ScannerState`: idle, initializing, scanning, paused, stopped, permission denied, error, or disposed.
- `ScannerSnapshot`: permission, torch, camera facing, zoom, initialization, running state, and platform capability flags.
- `ScannerResult`: value, normalized barcode format, timestamp, optional raw bytes/corners, and validation result.
- `ScannerDetection` and `ScannerDetectionFrame`: live barcode outlines for the current frame, carrying geometry and format only.
- `ScannerError`: stable error code, safe message, and optional underlying cause.
- `ScannerPermissionStatus`, `ScannerCameraFacing`, `ScannerMode`, and `ScannerBarcodeFormat`: package-level enums.

## Configuration and UI

- `ScannerConfig` sets scanner behavior and has `copyWith`.
- `ScannerThemeData` sets default colors and sizes and has `copyWith`.
- `ScannerLocalization` sets every package-owned default label.
- `ScannerFeedbackConfig` controls haptic feedback and app-supplied sound/callback hooks.
- `ScannerOverlayConfig` and `ScannerAnimationConfig` define overlay and animation styles and have `copyWith`.
- `ScannerBuilders` groups component builders and default control styles.
- `ScannerControlStyle` carries per-control appearance and visibility.
- `ScannerPermissionHandler` is an optional app-provided permission strategy; when omitted, the engine requests permission on start.

See generated Dart API docs for constructor signatures and field details.

## Motion and animation

All motion types live in `src/animation.dart` and are exported from the main library.

### Configuration

- `ScannerMotionConfig`: bundles every motion feature; reached through `ScannerConfig.motion`. `enabled` turns all motion off, `respectReducedMotion` controls whether `MediaQuery.disableAnimations` is honoured, and `isActive(context)` answers both at once. `ScannerMotionConfig.premium()` is a tuned preset; `ScannerMotionConfig.none` is a disabled constant.
- `ScannerDetectionBoxConfig`: style, colours, stroke, glow, appear and hold durations for live outlines.
- `ScannerSuccessAnimationConfig`: colours, duration, stroke, size, ring and checkmark toggles, and the preview tint.
- `ScannerFocusAnimationConfig`: reticle colours and size, and whether a tap is forwarded to the engine as a focus point.
- `ScannerTransitionConfig`: duration and curve for frame morphs and for control and status transitions.
- `ScannerResultSheetConfig`: timing, colours, radius, padding, handle, and dismissal behaviour of the result sheet.

### Widgets

- `ScannerAnimatedOverlay`: a `ScannerOverlay` that interpolates between overlay configurations with `TweenAnimationBuilder`.
- `ScannerDetectionBoxes`: animated outlines driven by `FlexibleScannerController.detections`.
- `ScannerSuccessAnimation`: a one-shot ring and checkmark, replayed whenever its `trigger` changes to a new non-null value.
- `ScannerFocusReticle`: wraps the preview with a tap-to-focus gesture and an animated reticle.
- `ScannerFlashlightButton`: an animated torch toggle that reports `isToggled` to accessibility services.
- `ScannerResultSheet` and `showScannerResultSheet`: the animated result sheet, embeddable or presented modally.

### Painters

`ScannerDetectionBoxPainter`, `ScannerSuccessPainter`, and `ScannerFocusPainter` can be used directly in a custom layout. Each implements `shouldRepaint` against value-equal configurations and returns `false` from `hitTest`, so no painted layer swallows input aimed at the preview.

### Helpers

- `scannerReducedMotion(context, {override})`: reads the platform reduced-motion setting, with a test override.
- `ScannerPreviewTransform.fit({imageSize, previewSize, fit})`: maps camera-input coordinates onto preview coordinates, swapping the image axes when the sensor and preview disagree about orientation.
- `ScannerOverlayPainter.scanRectFor(config, size)`: resolves the opening rectangle the default overlay paints, for aligning custom decorations or a scan window.

### Detections and focus

- `FlexibleScannerController.detections` is a `ValueListenable<ScannerDetectionFrame>`. A frame holds `ScannerDetection` outlines (format and corners only — never decoded values), the `imageSize` the corners were measured in, and a `sequence` counter that increments once per reported frame. It is cleared by `stop()` and `reset()`.
- `FlexibleScannerController.setFocusPoint(Offset)` takes normalized preview coordinates, clamps them, and forwards them when the engine implements `ScannerFocusCapableEngine`. It resolves without doing anything otherwise, and `supportsFocusPoint` reports whether it will have an effect. The default engine supports focus points on Android and iOS only.
- `ScannerFocusCapableEngine` is a separate optional interface, so adding focus support did not change the `ScannerEngine` contract.
