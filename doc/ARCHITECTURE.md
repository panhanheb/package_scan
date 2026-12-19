# Architecture

The package has three integration layers:

1. `FlexibleScanner` owns a default screen scaffold and embeds `FlexibleScannerView`.
2. `FlexibleScannerView` owns only its camera view when no controller is supplied. App layout, messages, overlay, controls, and result presentation are independently replaceable.
3. `FlexibleScannerController` coordinates an injected `ScannerEngine`, exposes listenable state and a result stream, and can be used without package UI.

## Data flow

```mermaid
flowchart LR
  A[Camera / image] --> B[ScannerEngine]
  B --> C[Engine captures and state]
  C --> D[FlexibleScannerController]
  D --> E[Validation and duplicate filtering]
  E --> F[Result stream]
  D --> G[State listenables]
  F --> H[App callback or custom result UI]
  G --> I[ScannerBuilders]
```

`MobileScannerEngine` is the initial adapter. It owns a `MobileScannerController` with automatic start disabled, maps engine-specific state and barcode formats to package models, and builds the engine camera widget. A replacement engine implements `ScannerEngine` and emits `ScannerEngineCapture` values.

## Ownership and lifecycle

- A scanner widget creates and disposes its controller only when the caller does not supply one.
- `FlexibleScannerController` owns its engine by default. Set `ownsEngine: false` if a caller manages an injected engine separately.
- The controller serializes camera operations, subscribes to engine state and captures, and observes app lifecycle after initialization. On background it pauses a running camera; on foreground it resumes only if the camera had been running before the transition.
- `dispose()` is idempotent. Result-stream consumers should cancel their subscriptions when their owner is removed.
- In headless integrations, mount `engine.buildCameraView()` before calling `start()`. The mobile scanner engine requires its preview widget to attach to its camera controller.

## Detection behavior

The engine uses `DetectionSpeed.normal` and `ScannerConfig.detectionTimeout`. The controller applies a per-value duplicate window and a capture cooldown, then runs the optional asynchronous validator. Invalid results are emitted with `isValid == false`; single mode continues until a valid result is accepted. Multiple values from one capture are emitted individually when `detectMultipleBarcodes` is enabled.

The overlay rectangle is passed as a scan window when the engine reports support. A scan window is always rectangular even when the visible cutout is circular, rounded, or custom. The visual opening and detection rectangle are separate concepts.

## Dependency boundaries

The library has no image picker, audio player, or state-management dependency. Applications inject image picking and sound playback. Vibration uses Flutter's `HapticFeedback`. The package never sends data to a remote service or stores scan history.
