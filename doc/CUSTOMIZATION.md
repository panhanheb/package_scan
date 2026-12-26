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

Everything else — detection outlines, the success burst, the focus reticle, frame transitions, and the result sheet — is configured through `ScannerConfig.motion`. See the animation section of the README for the full set and `doc/API_REFERENCE.md` for each type.

The default overlay and every motion widget respect `MediaQuery.disableAnimations`. Pass `reducedMotion` to `FlexibleScanner`, `FlexibleScannerView`, or an individual motion widget to force a value, and set `ScannerMotionConfig.respectReducedMotion` to `false` to ignore the platform setting. Custom animation builders should follow the same preference; `scannerReducedMotion(context)` reads it.

Controls use tooltips and semantic labels. Localization text comes from `ScannerLocalization`; supply localized strings or replace message builders.

## Result UI and localization

Select `ScannerResultPresentation.none`, `overlay`, `dialog`, or `bottomSheet`. The bottom sheet is presented through `showScannerResultSheet`, timed by `ScannerMotionConfig.resultSheet`; the overlay panel cross-fades and slides as the message changes. A `resultBuilder` replaces the default result content. Use `autoCloseOnResult` to close the containing route after a valid result. `ScannerLocalization` supplies title, instruction, loading, permission, error, invalid, success, empty-result, manual-entry, and control labels.

## Theme

`ScannerThemeData` sets primary and accent colours, success, error, and detection colours, overlay and control backgrounds, text style, icon size, control size, and control corner radius. The example animation playground updates the animation style and direction, frame shape, border style, detection box style, speed, glow, dimensions, dim opacity, and accent colour while the camera is active, and can disable all motion to preview the reduced-motion path.

## Liquid Glass

`ScannerThemeData.glass` is null by default, which keeps the flat chrome this
package shipped before `0.2.0`. Assigning a `GlassTheme` re-renders the
controls, status chips, instruction pill, and message panels as translucent,
blurred surfaces:

```dart
FlexibleScanner(
  theme: ScannerThemeData(
    accentColor: const Color(0xFF69F0AE),
    glass: const GlassTheme(blur: 22, opacity: 0.22, borderRadius: 28),
  ),
)
```

Pass `GlassBrightness.light` for glass over bright content, or
`GlassBrightness.system` to follow the ambient `Theme`. `GlassTheme.resolve`
returns the same `GlassColors` the packaged widgets use, so a custom builder
can match them:

```dart
ScannerBuilders(
  controlsBuilder: (context, controller, state) {
    const theme = GlassTheme();
    final colors = theme.resolve(context);
    return GlassToolbar(
      theme: theme,
      children: <Widget>[
        GlassIconButton(
          icon: Icons.flashlight_on,
          color: colors.foreground,
          // Nested glass: no second blur pass over the bar's own.
          theme: theme.copyWith(blur: 0, elevation: 0),
          onPressed: controller.toggleTorch,
        ),
      ],
    );
  },
)
```

Blur is the expensive part. Use `GlassTheme.performance()` on low-end devices,
and blur a container rather than each of its children.

## Capture chrome

Three widgets build the capture surface of a camera app. They are standalone:
compose them over `FlexibleScannerView` with `showControls: false`.

```dart
Stack(
  children: <Widget>[
    Positioned.fill(
      child: FlexibleScannerView(
        controller: controller,
        showControls: false,
        theme: const ScannerThemeData(
          glass: GlassTheme.light(),
          textStyle: TextStyle(color: Color(0xFF11161C)),
          // A dashed frame, as a camera app draws it.
          // overlay lives in ScannerConfig, see below.
        ),
      ),
    ),
    Positioned(
      left: 0,
      right: 0,
      bottom: 30,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GlassSegmentedControl(
            items: const <String>['Barcode', 'Product', 'Label'],
            selectedIndex: mode,
            theme: const GlassTheme.light(),
            onChanged: (int index) => setState(() => mode = index),
          ),
          const SizedBox(height: 18),
          GlassCaptureBar(
            theme: const GlassTheme.light(),
            onCapture: controller.captureImage,
            leading: const Icon(Icons.photo_library_outlined),
            trailing: const Icon(Icons.qr_code_2),
          ),
        ],
      ),
    ),
  ],
)
```

`GlassCaptureBar` reserves equal width on both sides, so the shutter stays
centred whatever the actions are. Pass `null` for either side.

### Dashed scan frame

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
