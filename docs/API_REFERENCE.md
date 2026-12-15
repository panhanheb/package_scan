# API reference

The stable import is `package:mobileapp_scanner/mobileapp_scanner.dart`.

## Widgets

- `FlexibleScanner`: full-screen scaffold; creates a controller when none is supplied.
- `FlexibleScannerView`: embeddable camera, overlay, messages, and controls without a scaffold.
- `ScannerOverlay`: default dim and cutout visual.
- `ScannerOverlayPainter`: painter used by `ScannerOverlay`, also usable in custom layouts.

## Controller

`FlexibleScannerController({ScannerConfig config, ScannerEngine? engine, bool ownsEngine = true})` exposes `state`, `snapshot`, `results`, and `engine`.

Methods: `initialize`, `start`, `stop`, `pause`, `resume`, `toggleTorch`, `switchCamera`, `setZoom`, `resetZoom`, `scanImage`, `submitCode`, `reset`, and `dispose`.

`initialize()` prepares the engine but does not start the camera. `start()` initializes if required, requests camera access through the selected engine, and starts scanning. Image analysis errors (including unsupported platform errors) are returned to the caller and reflected in scanner error state. `dispose()` is idempotent.

## Engine

Implement `ScannerEngine` to use another camera/decoder. It supplies a `ValueListenable<ScannerEngineState>`, a `Stream<ScannerEngineCapture>`, camera lifecycle and control methods, image analysis, and `buildCameraView`. `MobileScannerEngine` is the default implementation.

Engine types `ScannerEngineState`, `ScannerEngineCapture`, and `ScannerEngineBarcode` are normalized package models. Do not expose a different engine's types in app-facing code.

## Models

- `ScannerState`: idle, initializing, scanning, paused, stopped, permission denied, error, or disposed.
- `ScannerSnapshot`: permission, torch, camera facing, zoom, initialization, running state, and platform capability flags.
- `ScannerResult`: value, normalized barcode format, timestamp, optional raw bytes/corners, and validation result.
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
