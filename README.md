# Mobile App Scanner (`mobileapp_scanner`)

A Flutter package for QR code and barcode scanning with a replaceable camera engine and UI. Use the ready-to-run screen, embed the scanner view, or connect the controller to a fully custom layout.

## Features

- QR codes and common barcode formats through `mobile_scanner`.
- Single or continuous delivery, multiple detections, duplicate suppression, cooldowns, and asynchronous validation.
- Camera switching, torch, zoom, gallery image analysis, manual code entry, pause and resume.
- Animated laser, gradient sweep, pulsing border, and glowing corner overlays drawn with `CustomPainter`, plus detection bounding boxes, success animations, camera focus reticles, animated torch controls, morphing mode transitions, and animated result sheets.
- Opt-in Liquid Glass chrome: translucent blurred surfaces, gradient hairline borders, spring button presses, and haptics, through `ScannerThemeData.glass`.
- Fullscreen image preview with pinch-to-zoom, pan, and Hero transitions for gallery scans.
- Replace the whole scanner layout or build individual camera, overlay, control, message, app bar, animation, detection, success, and result widgets.
- Reduced-motion support, semantic labels on every control, and per-layer repaint boundaries.
- Headless controller and engine APIs with observable state and a result stream.
- No application APIs, persisted scan history, automatic URL launching, or state management dependency.

## Screenshots

| Gradient sweep | Classic laser | Pulsing corners | Detection boxes |
| :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/panhanheb/package_scan/main/screenshots/premium.png" width="180" alt="Gradient sweep overlay with a glowing frame and an animated result panel"> | <img src="https://raw.githubusercontent.com/panhanheb/package_scan/main/screenshots/laser.png" width="180" alt="Bouncing laser line with a soft trail"> | <img src="https://raw.githubusercontent.com/panhanheb/package_scan/main/screenshots/corner-pulse.png" width="180" alt="Corner marks that breathe and glow in place"> | <img src="https://raw.githubusercontent.com/panhanheb/package_scan/main/screenshots/detection-boxes.png" width="180" alt="Animated outlines around every barcode in view"> |

Every overlay, animation, control, and result panel above is this package's own
widgets, captured by `tool/generate_screenshots.dart`. The code in frame is a
real QR for this package's pub.dev page. The surface behind it is a stand-in,
since the renderer that produces these has no camera.

## Requirements

- Flutter 3.47 or newer and Dart 3.13 or newer.
- Android, iOS, macOS, or web for the default `mobile_scanner` engine. Linux and Windows camera scanning are not supported by that engine.
- Camera permission configuration in the consuming application. See [platform setup](doc/PLATFORM_SETUP.md).

## Install

```yaml
dependencies:
  mobileapp_scanner: ^0.2.0
```

Then run `flutter pub get` and add the platform camera descriptions required by your app.

## Quick start

```dart
import 'package:mobileapp_scanner/mobileapp_scanner.dart';
import 'package:material_ui/material_ui.dart';

class ScanPage extends StatelessWidget {
  const ScanPage({super.key});

  @override
  Widget build(BuildContext context) => FlexibleScanner(
        config: const ScannerConfig(
          mode: ScannerMode.single,
          formats: <ScannerBarcodeFormat>[
            ScannerBarcodeFormat.qrCode,
          ],
        ),
        onClose: () => Navigator.maybePop(context),
      );
}
```

`FlexibleScanner` creates and disposes its own controller. For an embedded camera view, use `FlexibleScannerView`. For custom UI, create a `FlexibleScannerController`, mount `controller.engine.buildCameraView()`, and call `start()` after the camera widget is attached.

See the [example](example/) app for runnable integrations.

## Animation and motion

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

## Liquid Glass

Glass is opt-in. `ScannerThemeData.glass` is null by default, so upgrading does
not change how an existing scanner looks. Set a `GlassTheme` to turn the
packaged chrome — controls, status chips, the instruction pill, and message
panels — into translucent, blurred surfaces:

```dart
FlexibleScanner(
  theme: const ScannerThemeData(glass: GlassTheme()),
)
```

`GlassTheme` controls the whole look, and every field has a default:

```dart
const GlassTheme(
  blur: 18,                              // backdrop blur sigma; 0 skips it
  opacity: 0.18,                         // tint opacity over the blur
  borderRadius: 24,
  borderWidth: 1,                        // gradient hairline; 0 removes it
  elevation: 18,                         // drop shadow; 0 removes it
  brightness: GlassBrightness.dark,      // or .light, or .system
  haptics: true,                         // light impact on button press
  pressScale: 0.94,                      // spring target while held
);
```

Three presets cover the common cases: `GlassTheme.dark()` for glass over a
camera, `GlassTheme.light()` for glass over bright content, and
`GlassTheme.performance()`, which drops the blur and leans on opacity instead.

### Components

The glass widgets are usable on their own, with or without the scanner:

| Widget | Purpose |
| --- | --- |
| `GlassContainer` | A blurred, tinted surface with a gradient hairline border |
| `GlassButton` | A glass pill with a label, optional icon, and spring press |
| `GlassIconButton` | A circular glass icon button |
| `GlassToolbar` | A floating bar that groups controls |
| `GlassLoadingIndicator` | A glass puck holding a spinner and a label |

`GlassTheme.resolve(context)` returns the `GlassColors` the package itself
uses, so a custom surface can match the packaged ones exactly.

### Cost of blur

Each `BackdropFilter` forces the layer beneath it to be rasterized, so blur is
the expensive part of this design. The package keeps that in hand:

- Every glass surface sits behind a `RepaintBoundary`.
- `blur: 0` skips the `BackdropFilter` entirely rather than blurring by zero.
- Controls inside the packaged glass toolbar reuse the bar's tint without a
  second backdrop pass, so one blur covers the whole bar.

Follow the same rule in your own layouts: blur the container, not each child.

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

`GlassImagePreview` opens an image fullscreen with pinch-to-zoom, pan, a `Hero`
transition, and a glass action toolbar:

```dart
await GlassImagePreview.show(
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

## Custom UI

Replace selected pieces using `ScannerBuilders`:

```dart
FlexibleScanner(
  builders: ScannerBuilders(
    overlayBuilder: (context, constraints, state) =>
        const MyOverlay(),
    controlsBuilder: (context, controller, state) =>
        MyScannerControls(controller: controller),
    resultBuilder: (context, controller, result) =>
        Text('Code: ${result.value}'),
  ),
)
```

Set `layoutBuilder` to replace the complete scanner UI. See [customization](doc/CUSTOMIZATION.md) and [examples](doc/EXAMPLES.md).

## Gallery scanning

The package accepts an image path and leaves file picking to the application. Inject a picker with `ScannerConfig.imagePicker`; the gallery control is shown only when the active engine reports image-analysis support.

```dart
final picker = ImagePicker();
final config = ScannerConfig(
  imagePicker: () async =>
      (await picker.pickImage(source: ImageSource.gallery))?.path,
);
```

The package does not add an image picker dependency. See [installation](doc/INSTALLATION.md) for the optional app dependency and platform notes.

## Examples and development

Run the example application with `cd example && flutter run`. `example/lib/main.dart` is only the entry point and the light/dark theme switch; each demo lives in `example/lib/src/`. The catalogue covers the premium animated scanner, a classic laser, a gradient sweep, pulsing corners, detection boxes, tap to focus, an animated result sheet, morphing mode transitions, continuous scanning, gallery scanning, a headless integration, a reduced-motion scanner, and an animation playground with live controls for every animation, colour, and shape.

```powershell
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze
flutter test
cd example
flutter analyze
flutter test
flutter build web --release
```

See [architecture](doc/ARCHITECTURE.md), [API reference](doc/API_REFERENCE.md), [testing](doc/TESTING.md), and [publishing](doc/PUBLISHING.md). Physical camera checks must be done on supported devices; automated tests use a mock engine.

## Privacy

Scanned values are delivered to the application in memory. The package does not log, upload, or persist results and never opens scanned URLs automatically. Applications should validate and handle scanned data as untrusted input.

## License

MIT. See [LICENSE](LICENSE).
