# Testing

## Automated checks

Run from the repository root:

```shell
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze
flutter test
cd example
flutter analyze
flutter test
flutter build web --release
cd ..
dart pub publish --dry-run
```

The unit and widget suites use fake engines; they do not request a real camera. Tests cover configuration, scan delivery, duplicate suppression, async validation races, single mode, permission and start errors, idempotent disposal, and builder replacement.

The motion suite in `test/animation_test.dart` additionally covers overlay and animation config equality, `ScannerOverlayConfig.lerp`, every animation style painting without throwing, preview coordinate mapping including the portrait/landscape axis swap, detection outline appearance and release, the one-shot success animation in both the animated and reduced-motion paths, normalized focus points from a tap, the animated torch button's semantics and enabled state, the result sheet lifecycle, and the guarantee that no scanner painter absorbs a tap aimed at the preview.

Reduced motion is exercised by passing `reducedMotion` explicitly rather than by mutating `MediaQuery`, and tests assert `tester.hasRunningAnimations` to prove that a suppressed animation leaves no ticker running.

## Physical-device checks

Before a release, test at least one supported Android device and one physical iOS device. Check:

- First camera permission request, denial, and the platform settings recovery path.
- Background/foreground while scanning and while the permission dialog is open.
- Front/back camera switching, torch availability, and zoom control on devices with different capabilities.
- Supported barcode formats, multiple codes in one frame, duplicate suppression, and the scan window.
- Gallery image analysis on supported platforms, including cancellation and an image with no supported code.
- `FlexibleImageScanner` with one code, several codes, no code, and an unreadable file, confirming that no camera permission prompt appears.
- `ScannerCaptureScreen`: the shutter with a code in view, just after it leaves, and with none; the flash switch; and both zoom choices, on Android and on an iPhone with several lenses.
- Landscape rotation, different safe-area insets, and reduced-motion accessibility.
- Detection bounding boxes tracking real codes as the device moves, in portrait and landscape, on Android (where the sensor buffer is usually landscape) and on iOS. Automated tests verify the coordinate mapping but not the sensor orientation a given device reports.
- Tap to focus on Android and iOS, including that the reticle still animates on platforms where the engine has no focus point.
- Animation smoothness and battery cost of a continuously running overlay animation on a low-end device, and the torch halo while the torch is actually on.
- Web camera access on HTTPS in browsers supported by the selected `mobile_scanner` backend.

Device camera quality, operating-system permission prompts, browser hardware access, and native camera behavior cannot be fully verified in unit tests.
