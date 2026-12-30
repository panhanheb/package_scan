# Example application

From the repository root run:

```shell
cd example
flutter pub get
flutter run
```

## Layout

`example/lib/main.dart` is deliberately short: it starts the app and owns the theme mode. The demos live in `example/lib/src/`:

| File | Contents |
| --- | --- |
| `theme.dart` | The shared seed colour and the light and dark `ThemeData`. |
| `catalog.dart` | The `ScannerDemo` enum: one entry per demo, each building its own `ScannerConfig`, `ScannerOverlayConfig`, and `ScannerMotionConfig`. |
| `home_page.dart` | The demo list and the light/dark switch. |
| `demo_page.dart` | Runs one demo with the packaged UI, plus the headless layout and the mode-transition control. |
| `guide_page.dart` | The onboarding guide. |
| `guide_picture.dart` | The drawn parcel behind the guide, in place of a photo. |
| `card_scan_page.dart` | The card layout scanner. |
| `capture_scan_page.dart` | The capture layout, which scans on a shutter press. |
| `image_scan_page.dart` | The image-only scanner. |
| `playground_page.dart` | The interactive animation playground. |

The app starts dark and toggles to light from the home page app bar. Scanner surfaces stay dark, because a camera preview reads better against a dark chrome in both themes.

## Demos

1. **Premium animated scanner** — gradient sweep, gradient border, frame glow, live detection boxes, success burst, and tap to focus together.
2. **Classic laser** — a bouncing laser line with a glow and a fading trail.
3. **Gradient sweep** — a translucent band sweeping the window in one direction.
4. **Pulsing corners** — corner marks that grow and glow in place.
5. **Detection boxes** — animated outlines around every code the camera can see, including codes suppressed as duplicates.
6. **Tap to focus** — the focus reticle animation, forwarded to the camera on Android and iOS.
7. **Animated result sheet** — validated results presented through `showScannerResultSheet`.
8. **Mode transitions** — a segmented control that morphs the frame between QR, barcode, document, and round shapes while the camera keeps running.
9. **Continuous scanning** — continues after results and suppresses repeated codes for a configured window.
10. **Scan from gallery** — injects `image_picker`; the control appears only where image analysis is supported.
11. **Scanning guide** — `ScannerGuideScreen` tips that lead into the card layout.
12. **Card layout** — `ScannerCardScreen` with the injected image picker.
13. **Capture layout** — `ScannerCaptureScreen`, which accepts the code in view when the shutter is pressed.
14. **Scan an image** — `FlexibleImageScanner` finds codes in a picked image without opening the camera.
15. **Headless integration** — builds the camera, focus reticle, detection boxes, torch button, and instruction UI from the engine and controller directly, with no packaged layout.
16. **Reduced motion** — the same scanner with `ScannerMotionConfig.none` and `reducedMotion: true`, for checking the accessibility path.
17. **Animation playground** — changes the animation style, direction, frame shape, border style, detection box style, speed, glow, dimensions, dim opacity, and accent colour while the camera runs, and can switch all motion off.

The demos are integration patterns only. They do not call a delivery API, product database, or payment service, and no demo logs, stores, or opens a scanned value.
