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
- `controlsBuilder` replaces the controls row; per-control builders can replace flashlight, camera switch, gallery, zoom, manual entry, and close widgets.
- `appBarBuilder`, `loadingBuilder`, `permissionBuilder`, `errorBuilder`, `instructionBuilder`, and `resultBuilder` replace those components.

Builders receive a `BuildContext`, controller, current state, constraints, result, or control style appropriate to that component. `ScannerControlStyle` configures visibility, enabled state, icon, label, color, icon size, dimensions, padding, and horizontal alignment. A full builder can choose any position or layout.

## Overlay and detection region

`ScannerOverlay` paints a dimmed background with a square, rectangle, circle, rounded rectangle, or custom path opening. Configure dimensions, alignment, opacity, border style, corner marks, and colors with `ScannerOverlayConfig`.

The default view also passes a rectangle matching the configured overlay dimensions to engines that support scan windows. The engine only detects inside that rectangle. Circular and custom visual shapes do not change the rectangular camera detection region. `ScannerConfig.scanWindow` overrides the derived rectangle.

Disable the package overlay with `overlay: const ScannerOverlayConfig(enabled: false)` or replace it with an `overlayBuilder`. Custom `ClipPath` and painter examples are in the example app.

## Animation and accessibility

`ScannerAnimationConfig` supports vertical and horizontal lasers, pulse, border, success, and error styles. It accepts duration, curve, color, and thickness. Set `enabled: false` to stop it. The default overlay respects `MediaQuery.disableAnimations`; custom animation builders should follow the same reduced-motion preference.

Controls use tooltips and semantic labels. Localization text comes from `ScannerLocalization`; supply localized strings or replace message builders.

## Result UI and localization

Select `ScannerResultPresentation.none`, `overlay`, `dialog`, or `bottomSheet`. A `resultBuilder` replaces the default result content. Use `autoCloseOnResult` to close the containing route after a valid result. `ScannerLocalization` supplies title, instruction, loading, permission, error, invalid, success, empty-result, manual-entry, and control labels.

## Theme

`ScannerThemeData` sets primary and accent colors, overlay/control backgrounds, text style, icon size, and control size. The example theme playground updates overlay color, opacity, dimensions, shape, border, animation, controls, and instruction text while the camera is active.
