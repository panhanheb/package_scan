# Changelog

## Unreleased

### Breaking

- Removed the Liquid Glass UI added in 0.2.0 and 0.3.0: `ScannerThemeData.glass`,
  `GlassTheme`, `GlassColors`, `GlassBrightness`, `GlassContainer`,
  `GlassButton`, `GlassIconButton`, `GlassToolbar`, `GlassLoadingIndicator`,
  `GlassSegmentedControl`, `GlassShutterButton`, and `GlassCaptureBar`. Drop the
  `glass` argument to get the standard flat look, and use Material widgets in
  place of the components.
- Renamed `GlassImagePreview` to `ScannerImagePreview`. Its `theme` is replaced
  by `foregroundColor` and `controlBackgroundColor`.

### Added

- `FlexibleImageScanner`, a screen that scans codes from a picked image without
  opening the camera. The application supplies the picker, and `onResults`
  receives every code found in the image.
- `ScannerCardScreen`, a full-screen scanner with the camera on a rounded card
  and labelled flash and upload buttons beneath it.
- `ScannerCaptureScreen`, a camera-style scanner with a flash switch, zoom
  choices, a shutter, and import and manual entry buttons.
- `ScannerConfig.manualCapture` and `FlexibleScannerController.capture`, which
  accept the code in view on request. Off by default.
- `FlexibleScannerView.messageInset`, to move messages clear of custom controls.
- `ScannerGuideScreen`, swipeable onboarding with a dotted scan frame, tips, and
  skip and next buttons. The application supplies the pages and pictures.
- Screenshots of the capture screen and the scanning guide on the pub.dev page
  and in the README.
- `ScannerOverlayConfig.roundedCorners`, which bends the corner marks along
  `cornerRadius`. Off by default, so existing overlays are untouched.
- `ScannerLocalization` strings for the new screens.
- Image scanning, card and capture layout, and guide demos in the example app, and the camera and
  photo usage descriptions its iOS build was missing.

### Fixed

- Closing the manual entry dialog no longer uses its text controller after it
  was disposed.

## 0.3.0

Camera-app capture chrome, in glass.

### Added

- `GlassSegmentedControl`, a pill of mutually exclusive modes with an
  animated selection and per-item semantics.
- `GlassShutterButton`, the round capture button, with the shared press
  spring and haptics.
- `GlassCaptureBar`, which centres the shutter between two actions of your
  choosing. The nested shutter drops its blur rather than forcing a second
  backdrop pass.
- `ScannerOverlayConfig.dashLength` and `dashGap`, for a dashed scan frame.
  Both the corner marks and the full border honour them, and `0` keeps the
  unbroken line, so existing overlays are untouched.
- The screenshot generator reads a real photograph from `tool/backdrops/` and
  uses it as the camera feed. With no file there it falls back to the drawn
  scene. See `tool/backdrops/README.md`.

### Removed

- The pub.dev screenshot gallery. `screenshots/` and the `screenshots:` entries
  in `pubspec.yaml` are gone, which takes the published archive from 4 MB to
  160 KB. `tool/generate_screenshots.dart` still renders them, so the gallery
  can be restored by running it and listing the files again.

### Fixed

- `GlassSegmentedControl` builds its labels from the theme rather than the
  inherited `DefaultTextStyle`. A glass surface need not sit under a
  `Material`, and without one the inherited style is
  `DefaultTextStyle.fallback`.

## 0.2.1

Fixes two readability bugs in the result panel, and makes the listing
screenshots look like a photograph rather than a drawing.

### Fixed

- Text on a glass surface no longer falls back to `DefaultTextStyle.fallback`.
  A glass surface is not a `Material`, so it installs no default text style of
  its own; any text that did not set a size painted oversized glyphs under a
  yellow double underline.
- The result panel takes its colour from `ScannerThemeData.textStyle` rather
  than the ambient `Theme`. The panel is dark by default, so an application
  with a light theme painted near-black text on it.

### Changed

- The result panel renders as glass when `ScannerThemeData.glass` is set,
  matching the instruction card, status card, and toolbar.
- The screenshot generator lights its scene: a far wall thrown out of focus,
  a lit timber surface, a key light, and a sheen across the near edge. A glass
  panel shows what sits behind it, so the previous near-black frame blurred to
  near-black and the effect was invisible.

## 0.2.0

Liquid Glass UI. Everything new is additive and opt-in, so an existing
integration renders exactly as it did on `0.1.5`.

### Added

- `GlassTheme`, describing a translucent surface: backdrop blur, tint opacity,
  gradient hairline border, corner radius, shadow, haptics, and the press
  spring. `GlassTheme.dark()`, `GlassTheme.light()`, and
  `GlassTheme.performance()` are presets; the last drops the blur entirely for
  low-end devices.
- `GlassColors` and `GlassTheme.resolve`, for drawing custom surfaces that
  match the packaged ones. `GlassBrightness.system` follows the ambient theme.
- `GlassContainer`, `GlassButton`, `GlassIconButton`, `GlassToolbar`, and
  `GlassLoadingIndicator`.
- `ScannerThemeData.glass`. Null by default, which keeps the original flat
  chrome. Set a `GlassTheme` to render the controls, status chips, instruction
  pill, and message panels as glass.
- `AnimatedImageSwitcher`, which crossfades between any `ImageProvider` and
  preserves the source aspect ratio, with empty, loading, and error builders.
- `GlassImagePreview` and `GlassImagePreview.show`, a fullscreen viewer with
  pinch-to-zoom, pan, `Hero` entry, and a glass action toolbar.
- `ScannerConfig.previewPickedImage`, off by default. When set, picking a
  gallery image opens the fullscreen preview before the scan runs.
- `scannerImageFromPath`, which resolves a picker path to an `ImageProvider`
  on every platform the package supports, including the web.
- `ScannerLocalization.imagePreview`, `imagePreviewEmpty`, `imagePreviewError`,
  and `closePreview`.
- `AnimatedScannerOverlay`, an alias for `ScannerAnimatedOverlay`.

### Performance

- Every glass surface sits behind a `RepaintBoundary`, and the `BackdropFilter`
  is skipped when `GlassTheme.blur` is zero.
- Controls inside the glass toolbar reuse the bar's tint without a second
  backdrop pass, so one blur covers the whole bar.

### Accessibility

- Glass buttons expose button semantics and keep their labels.
- Press springs and image crossfades are suppressed when the platform asks for
  reduced motion, or when `reducedMotion` is passed explicitly.

## 0.1.5

Documentation only. No library code changed since `0.1.3`.

### Changed

- The listing screenshots now frame a real, scannable QR code for this
  package, rendered on a tilted card over a lit surface, instead of the flat
  backdrop and decorative pattern the previous images used.

## 0.1.4

Documentation only. No library code changed since `0.1.3`.

### Added

- Screenshots of the scanner UI, shown in the pub.dev gallery and the README,
  rendered from the packaged widgets by `tool/generate_screenshots.dart`.

### Fixed

- The README install snippet named a version the package had not reached.

## 0.1.3

Animated scanner UI. Everything new is additive and off by default, so an existing integration renders exactly as it did on `0.1.1`.

### Added

- `ScannerMotionConfig`, reachable through `ScannerConfig.motion`, bundling detection boxes, the success animation, the focus reticle, transitions, and the result sheet. `ScannerMotionConfig.premium()` is a tuned preset and `ScannerMotionConfig.none` disables all motion.
- Overlay animation styles `gradientSweep`, `dualLaser`, `cornerPulse`, and `breathing`, plus `direction`, `bounce`, `gradientColors`, `glowRadius`, `sweepExtent`, and `trailExtent` on `ScannerAnimationConfig`.
- `borderGradient`, `frameGlowColor`, and `frameGlowRadius` on `ScannerOverlayConfig`, and `ScannerOverlayConfig.lerp` for interpolating between frames.
- `ScannerAnimatedOverlay`, which morphs between overlay configurations with `TweenAnimationBuilder` for smooth scanner mode transitions.
- `FlexibleScannerController.detections`, a `ValueListenable<ScannerDetectionFrame>` of live barcode outlines, including codes suppressed as duplicates. It carries geometry and format only.
- `ScannerDetectionBoxes`, `ScannerDetectionBoxPainter`, `ScannerDetectionBoxConfig`, and `ScannerPreviewTransform` for drawing bounding boxes aligned with the preview's `BoxFit`.
- `ScannerSuccessAnimation`, `ScannerSuccessPainter`, and `ScannerSuccessAnimationConfig`.
- `ScannerFocusReticle`, `ScannerFocusPainter`, and `ScannerFocusAnimationConfig`, with real focus-point support on Android and iOS through `FlexibleScannerController.setFocusPoint`, the optional `ScannerFocusCapableEngine` interface, and `ScannerSnapshot.supportsFocusPoint`.
- `ScannerFlashlightButton`, `ScannerResultSheet`, `showScannerResultSheet`, `ScannerResultSheetConfig`, and `ScannerTransitionConfig`.
- `ScannerBuilders.successBuilder` and `ScannerBuilders.detectionBuilder`.
- `previewFit` and `reducedMotion` on `FlexibleScanner` and `FlexibleScannerView`; `scannerReducedMotion` for reading the platform setting.
- `successColor`, `errorColor`, `detectionColor`, and `controlBorderRadius` on `ScannerThemeData`; `focus`, `detected`, `resultTitle`, `copy`, and `scanAgain` on `ScannerLocalization`.
- `imageSize` on `ScannerEngineCapture`, mapped from the engine's camera input size.

### Fixed

- `ScannerOverlay` no longer swallows taps aimed at the camera preview. `CustomPainter.hitTestSelf` defaults to true, so every scanner painter now opts out of hit testing.
- `ScannerOverlayConfig` and `ScannerAnimationConfig` compare by value, so `shouldRepaint` no longer repaints on every rebuild of an unchanged configuration.
- Changing an overlay animation's duration while it runs restarts the cycle instead of leaving it mid-sweep.
- Torch, camera switch, and zoom controls no longer leave unhandled asynchronous errors when a platform call fails.

### Changed

- The example app is split into `example/lib/src/`, with light and dark themes, a demo catalogue, and an animation playground. `example/lib/main.dart` is now a short entry point.
- Overlay, detection, success, and focus layers each render inside a `RepaintBoundary`.


## 0.1.1

- Refactor `example/lib/main.dart` using an enhanced `DemoKind` enum and shared helper widgets.
- Add automated pub.dev publishing workflow and documentation (`docs/PUBLISHING.md`, `.github/workflows/publish.yml`).
- Update `README.md` example reference and clean up tracked build artifacts.

## 0.1.0

- Initial package API for the `mobile_scanner` engine.
- Add configurable controller, result delivery, widget builders, overlays, and animations.
- Add example app, documentation, tests, and GitHub Actions workflow.
