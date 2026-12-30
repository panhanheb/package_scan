# Customization

## Configuration

`ScannerConfig` controls formats, single/continuous behavior, multiple-code delivery, detection timeout, duplicate window, scan cooldown, zoom start value, validation, feedback, scan window, and result presentation. Use `copyWith` for updates. An empty `formats` list requests all formats offered by the engine.

```dart
const ScannerConfig(
  mode: ScannerMode.continuous,
  formats: <ScannerBarcodeFormat>[
    ScannerBarcodeFormat.qrCode,
    ScannerBarcodeFormat.code128,
  ],
  preventDuplicates: true,
  duplicateWindow: Duration(seconds: 2),
  scanCooldown: Duration(milliseconds: 250),
)
```

The optional validator is asynchronous. Returning `false` emits an invalid result and lets scanning continue. A thrown validator error is exposed as scanner error state and the result is invalid.

## Builders

`ScannerBuilders` supports full layout and individual replacements:

- `layoutBuilder` replaces the entire scanner UI.
- `cameraBuilder` replaces the camera view.
- `overlayBuilder` and `animationBuilder` replace or wrap the overlay.
- `controlsBuilder` replaces the controls row; per-control builders can replace flashlight, camera switch, gallery, zoom, manual entry, and close widgets. A `flashlightBuilder` replaces the animated torch button.
- `detectionBuilder` replaces the live detection outline layer and `successBuilder` replaces the success animation layer.
- `appBarBuilder`, `loadingBuilder`, `permissionBuilder`, `errorBuilder`, `instructionBuilder`, and `resultBuilder` replace those components.

Builders receive a `BuildContext`, controller, current state, constraints, result, or control style appropriate to that component. `ScannerControlStyle` configures visibility, enabled state, icon, label, color, icon size, dimensions, padding, and horizontal alignment. A full builder can choose any position or layout.

## Overlay and detection region

`ScannerOverlay` paints a dimmed background with a square, rectangle, circle, rounded rectangle, or custom path opening. Configure dimensions, alignment, opacity, border style, corner marks, and colors with `ScannerOverlayConfig`.

The default view also passes a rectangle matching the configured overlay dimensions to engines that support scan windows. The engine only detects inside that rectangle. Circular and custom visual shapes do not change the rectangular camera detection region. `ScannerConfig.scanWindow` overrides the derived rectangle.

Disable the package overlay with `overlay: const ScannerOverlayConfig(enabled: false)` or replace it with an `overlayBuilder`. Custom `ClipPath` and painter examples are in the example app.

## Animation and accessibility

`ScannerAnimationConfig` supports vertical, horizontal, and dual lasers, a gradient sweep, pulse, breathing, pulsing corners, border, success, and error styles. It accepts duration, curve, colour, thickness, travel direction, bounce behaviour, glow radius, sweep thickness, and trail length. Set `enabled: false` to stop it. Frame glow and a gradient border come from `ScannerOverlayConfig.frameGlowRadius`, `frameGlowColor`, and `borderGradient`.

Everything else — detection outlines, the success burst, the focus reticle, frame transitions, and the result sheet — is configured through `ScannerConfig.motion`. See [Motion](#motion) for the full set and the [API reference](API_REFERENCE.md) for each type.

The default overlay and every motion widget respect `MediaQuery.disableAnimations`. Pass `reducedMotion` to `FlexibleScanner`, `FlexibleScannerView`, or an individual motion widget to force a value, and set `ScannerMotionConfig.respectReducedMotion` to `false` to ignore the platform setting. Custom animation builders should follow the same preference; `scannerReducedMotion(context)` reads it.

Controls use tooltips and semantic labels. Localization text comes from `ScannerLocalization`; supply localized strings or replace message builders.

## Result UI and localization

Select `ScannerResultPresentation.none`, `overlay`, `dialog`, or `bottomSheet`. The bottom sheet is presented through `showScannerResultSheet`, timed by `ScannerMotionConfig.resultSheet`; the overlay panel cross-fades and slides as the message changes. A `resultBuilder` replaces the default result content. Use `autoCloseOnResult` to close the containing route after a valid result. `ScannerLocalization` supplies title, instruction, loading, permission, error, invalid, success, empty-result, manual-entry, and control labels.

## Theme

`ScannerThemeData` sets primary and accent colours, success, error, and detection colours, overlay and control backgrounds, text style, icon size, control size, and control corner radius. The example animation playground updates the animation style and direction, frame shape, border style, detection box style, speed, glow, dimensions, dim opacity, and accent colour while the camera is active, and can disable all motion to preview the reduced-motion path.

## Dashed scan frame

```dart
ScannerConfig(
  overlay: ScannerOverlayConfig(
    dashLength: 9,
    dashGap: 7,
    cornerLength: 46,
  ),
)
```

`dashLength: 0` is the default and draws an unbroken line. The dash applies
to the corner marks and to `ScannerOverlayBorderStyle.full` alike.

## Motion

Motion lives in `ScannerMotionConfig`, which is passed through `ScannerConfig.motion`. Everything is off by default, so upgrading does not change how an existing scanner looks.

```dart
FlexibleScanner(
  config: ScannerConfig(
    motion: ScannerMotionConfig.premium(accent: const Color(0xFF69F0AE)),
    overlay: ScannerOverlayConfig(
      frameGlowColor: const Color(0xFF69F0AE),
      frameGlowRadius: 10,
      borderGradient: const <Color>[Colors.white, Color(0xFF69F0AE)],
      animation: const ScannerAnimationConfig(
        enabled: true,
        style: ScannerAnimationStyle.gradientSweep,
        color: Color(0xFF69F0AE),
        duration: Duration(milliseconds: 2200),
        bounce: false,
        glowRadius: 8,
        sweepExtent: 70,
      ),
    ),
  ),
)
```

### Overlay animations

`ScannerAnimationStyle` drives a `CustomPainter` inside a `RepaintBoundary`, so a running animation repaints only the overlay layer and never the camera preview.

| Style | Effect |
| --- | --- |
| `verticalLaser` / `horizontalLaser` | A laser line sweeping across the window, optionally with `glowRadius` and a fading `trailExtent`. |
| `dualLaser` | Two lines travelling in opposite directions. |
| `gradientSweep` | A translucent band of `sweepExtent` thickness; override the ramp with `gradientColors`. |
| `cornerPulse` | Corner marks that grow and glow in place. |
| `breathing` | The whole frame breathes between a dim and a bright state. |
| `pulse`, `border`, `success`, `error` | The styles from `0.1.x`, unchanged. |

`direction` picks the travel axis for the laser and sweep styles, and `bounce` chooses between reversing at each end and restarting from the beginning.

### Detection bounding boxes

`FlexibleScannerController.detections` reports the outline of every barcode in the current frame, including codes suppressed as duplicates, so an overlay can track a code that is visible but not accepted. It carries geometry and format only — decoded values arrive through `ScannerResult`.

```dart
ScannerDetectionBoxes(
  detections: controller.detections,
  config: const ScannerDetectionBoxConfig(
    enabled: true,
    style: ScannerDetectionBoxStyle.polygon,
    color: Colors.cyanAccent,
    glowRadius: 8,
  ),
)
```

Corners arrive in camera-input coordinates. `ScannerPreviewTransform.fit` maps them onto the preview using the same `BoxFit` the preview is drawn with, and swaps the image axes when the sensor reports a landscape buffer for a portrait preview. Pass the same `previewFit` to the scanner view and to the boxes, or outlines will not line up.

### Success, focus, and transitions

- `ScannerSuccessAnimation` plays a ring burst and a drawn checkmark once per accepted result. Set `ScannerMotionConfig.success`, or replace the layer with `ScannerBuilders.successBuilder`.
- `ScannerFocusReticle` adds a tap-to-focus gesture and an animated reticle. The reticle is always available; moving the camera's focus point works on Android and iOS only, which `ScannerSnapshot.supportsFocusPoint` reports. `FlexibleScannerController.setFocusPoint` resolves without doing anything elsewhere, so a tap handler can call it unconditionally.
- `ScannerAnimatedOverlay` morphs between two `ScannerOverlayConfig` values with `TweenAnimationBuilder`, which is how the scanner frame changes shape when the scanning mode changes. Geometry and colours interpolate; discrete values such as `shape` snap at the midpoint.
- `showScannerResultSheet` presents a result in a bottom sheet timed to `ScannerResultSheetConfig`.
- `ScannerFlashlightButton` cross-fades and rotates between torch states and pulses a halo while the torch is on.

### Accessibility and performance

- Every animation honours the platform reduced-motion setting through `MediaQuery.disableAnimations`. Set `ScannerMotionConfig.respectReducedMotion` to `false` to opt out, or pass `reducedMotion` to `FlexibleScanner`, `FlexibleScannerView`, and the individual motion widgets to force a value in tests.
- `ScannerMotionConfig.none` and `ScannerMotionConfig(enabled: false)` disable all motion while keeping the layout.
- Animated layers each sit in their own `RepaintBoundary`, painters implement `shouldRepaint` against value-equal configurations, and all scanner painters opt out of hit testing so the overlay never swallows a tap aimed at the preview.
- Controls carry semantic labels and toggle state; the torch button reports `isToggled`, and the success animation is announced as a live region.

## Image preview

`AnimatedImageSwitcher` crossfades between any two `ImageProvider`s and keeps
the source aspect ratio, with builders for the empty, loading, and error
states:

```dart
AnimatedImageSwitcher(
  image: picked,                      // null shows emptyBuilder
  heroTag: path,
  emptyBuilder: (context) => const Text('No image picked yet'),
)
```

`ScannerImagePreview` opens an image fullscreen with pinch-to-zoom, pan, a `Hero`
transition, and an action toolbar:

```dart
await ScannerImagePreview.show(
  context,
  image: scannerImageFromPath(path),
  title: 'Picked image',
  heroTag: path,
);
```

`scannerImageFromPath` resolves a picker path on every supported platform: a
file image on mobile and desktop, an object URL on the web.

To show that preview automatically when someone scans from the gallery, set
`previewPickedImage`. It is off by default, so the gallery flow is unchanged
unless you ask for it:

```dart
const ScannerConfig(previewPickedImage: true)
```

## Card layout

`ScannerCardScreen` puts the camera on a rounded card, with a title and close button over it and flash and upload buttons beneath:

```dart
ScannerCardScreen(
  title: 'My scanner',
  config: ScannerConfig(
    overlay: ScannerCardScreen.defaultOverlay,
    imagePicker: () async =>
        (await ImagePicker().pickImage(source: ImageSource.gallery))?.path,
  ),
)
```

The upload button is hidden until `imagePicker` is set. For the curved corner marks on any other scanner, set `ScannerOverlayConfig.roundedCorners`.

## Capture screen

`ScannerCaptureScreen` has a flash switch and close button on top, and zoom choices, a shutter, and import and manual entry buttons underneath. Start from its `defaultConfig`:

```dart
ScannerCaptureScreen(
  title: 'Scan a product',
  config: ScannerCaptureScreen.defaultConfig.copyWith(
    mode: ScannerMode.continuous,
    imagePicker: pickImagePath,
  ),
  zoomPresets: const [
    ScannerZoomPreset(label: 'Wide', zoom: 0),
    ScannerZoomPreset(label: 'Close', zoom: 0.3),
  ],
)
```

- The shutter accepts the code in view and does not save a photo. Pressing it with no code in view shows `ScannerLocalization.captureEmpty`.
- Zoom runs from 0, the widest view, to 1. How much each step magnifies depends on the device, so the default labels do not name a factor. An iPhone with several lenses starts between the two choices.
- The flash is on or off. The engine cannot switch to an automatic flash while the camera runs.
- Zoom and import are hidden, and the flash is disabled, where the device does not support them. Hide any button with its style in `ScannerBuilders`, such as `manualEntry: ScannerControlStyle(visible: false)`.

To put a shutter on your own layout, set `ScannerConfig.manualCapture` and call `controller.capture()`. It returns the accepted results, or an empty list when no code is in view.

## Scanning guide

`ScannerGuideScreen` explains how to scan before the camera opens. Supply the pages, and open the scanner from `onDone`:

```dart
ScannerGuideScreen(
  pages: [
    ScannerGuidePage(
      title: 'Capture the full code',
      background: Image.asset('assets/guide.jpg', fit: BoxFit.cover),
      labels: const [ScannerGuideLabel(icon: Icons.qr_code_2, text: 'QR code')],
      tips: const [
        ScannerGuideTip(
          icon: Icons.center_focus_strong,
          title: 'Scan frame',
          description: 'Fit the entire code in the scan lines.',
        ),
      ],
    ),
  ],
  onDone: openScanner,
)
```

The package does not store whether the guide has been seen.
