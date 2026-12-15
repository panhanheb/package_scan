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

## Physical-device checks

Before a release, test at least one supported Android device and one physical iOS device. Check:

- First camera permission request, denial, and the platform settings recovery path.
- Background/foreground while scanning and while the permission dialog is open.
- Front/back camera switching, torch availability, and zoom control on devices with different capabilities.
- Supported barcode formats, multiple codes in one frame, duplicate suppression, and the scan window.
- Gallery image analysis on supported platforms, including cancellation and an image with no supported code.
- Landscape rotation, different safe-area insets, and reduced-motion accessibility.
- Web camera access on HTTPS in browsers supported by the selected `mobile_scanner` backend.

Device camera quality, operating-system permission prompts, browser hardware access, and native camera behavior cannot be fully verified in unit tests.
