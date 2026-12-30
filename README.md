# mobileapp_scanner

QR code and barcode scanning for Flutter, with a UI you can use as it is, restyle, or replace completely.

- **Ready-made screens** for camera scanning, scanning a saved image, and onboarding.
- **Every part replaceable**, down to a headless controller with no UI at all.
- **Motion effects** that are off until you ask for them and respect reduced motion.
- **Private by design**: codes are never logged, stored, uploaded, or opened.
- **No state-management dependency**. Use it with whatever your app already has.

## Platform support

| | Android | iOS | macOS | Web |
| --- | :---: | :---: | :---: | :---: |
| Camera scanning | ✓ | ✓ | ✓ | ✓ |
| Scan a saved image | ✓ | ✓ | ✓ | – |
| Flash and zoom | device | device | device | – |
| Limit scanning to the frame | ✓ | ✓ | ✓ | – |
| Tap to focus | ✓ | ✓ | – | – |

Windows and Linux are not supported by the default engine, [`mobile_scanner`](https://pub.dev/packages/mobile_scanner). Requires Flutter 3.47 and Dart 3.13 or newer.

## Install

```sh
flutter pub add mobileapp_scanner material_ui
```

[`material_ui`](https://pub.dev/packages/material_ui) is Flutter's Material library, now a separate package. Import it instead of the deprecated `package:flutter/material.dart`, so the scanner picks up your app's theme.

On iOS, add the camera description to `ios/Runner/Info.plist`. Without it, iOS closes the app when the camera starts:

```xml
<key>NSCameraUsageDescription</key>
<string>Allow camera access to scan QR codes and barcodes.</string>
```

Android needs no manifest change. See [platform setup](doc/PLATFORM_SETUP.md) for macOS, web, and Android app size.

## Quick start

```dart
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  late final ScannerConfig _config = ScannerConfig(
    formats: const [ScannerBarcodeFormat.qrCode],
    resultPresentation: ScannerResultPresentation.none,
    feedback: ScannerFeedbackConfig(
      vibrate: true,
      onScan: (result) {
        if (mounted) Navigator.pop(context, result.value);
      },
    ),
  );

  @override
  Widget build(BuildContext context) =>
      FlexibleScanner(title: 'Scan a code', config: _config);
}
```

Open it and wait for the code:

```dart
final code = await Navigator.push<String>(
  context,
  MaterialPageRoute(builder: (_) => const ScanPage()),
);
```

Create the config once, as above. A new `ScannerConfig` on each rebuild restarts the scanner.

## Choose a starting point

| You want | Use |
| --- | --- |
| A complete scanner screen | `FlexibleScanner` |
| The camera on a rounded card, with flash and upload buttons beneath | `ScannerCardScreen` |
| A camera-app layout that scans when the shutter is pressed | `ScannerCaptureScreen` |
| To scan a saved image without opening the camera | `FlexibleImageScanner` |
| Tips before the first scan | `ScannerGuideScreen` |
| A scanner inside your own page | `FlexibleScannerView` |
| Your own UI from scratch | `FlexibleScannerController` |

### Card layout

```dart
ScannerCardScreen(
  title: 'My scanner',
  config: ScannerConfig(
    overlay: ScannerCardScreen.defaultOverlay,
    imagePicker: pickImagePath,
  ),
)
```

### Scan a saved image

```dart
FlexibleImageScanner(
  imagePicker: pickImagePath,
  onResults: (results) => showCodes(results),
)
```

The package has no picker dependency, so your app supplies one. With [`image_picker`](https://pub.dev/packages/image_picker):

```dart
Future<String?> pickImagePath() async =>
    (await ImagePicker().pickImage(source: ImageSource.gallery))?.path;
```

The same function, passed as `ScannerConfig.imagePicker`, adds an upload button to the camera screens.

### Your own page

A controller you create is yours to dispose:

```dart
class _EmbeddedState extends State<Embedded> {
  final controller = FlexibleScannerController(
    config: const ScannerConfig(mode: ScannerMode.continuous),
  );
  late final StreamSubscription<ScannerResult> results;

  @override
  void initState() {
    super.initState();
    results = controller.results.listen((result) {
      if (result.isValid) handleCode(result.value);
    });
  }

  @override
  Widget build(BuildContext context) =>
      FlexibleScannerView(controller: controller);

  @override
  void dispose() {
    results.cancel();
    controller.dispose();
    super.dispose();
  }
}
```

## Common settings

| Setting on `ScannerConfig` | What it does |
| --- | --- |
| `mode` | `single` stops after one valid code; `continuous` keeps going |
| `formats` | Codes to look for. Empty means all of them |
| `duplicateWindow` | How long to ignore a repeated code. Two seconds by default |
| `validator` | An async check. Rejected codes arrive with `isValid` false |
| `feedback` | Vibration, your own sound, and an `onScan` callback |
| `resultPresentation` | Show the result as an overlay, dialog, or bottom sheet, or not at all |
| `overlay` | The scan frame: size, shape, colours, corners, and animation |
| `motion` | Detection outlines, success burst, tap to focus, and transitions |

## Capture screen

`ScannerCaptureScreen` looks like a camera app. It scans only when the shutter is pressed, which helps when several codes are close together:

<img src="https://raw.githubusercontent.com/panhanheb/package_scan/main/screenshots/capture.png" width="320" alt="Capture screen with a flash switch, a scan frame over a barcode, zoom choices, and a shutter between import and enter code buttons">

```dart
ScannerCaptureScreen(
  title: 'Scan a product',
  config: ScannerCaptureScreen.defaultConfig.copyWith(
    imagePicker: pickImagePath, // Shows the Import button.
    feedback: ScannerFeedbackConfig(
      onScan: (result) {
        // Use result.value.
      },
    ),
  ),
)
```

The shutter accepts the code in view. It does not save a photo. To scan as soon as a code is seen, set `manualCapture: false`, which also hides the shutter.

## Scanning guide

Show people how to scan before the camera opens. `ScannerGuideScreen` is a swipeable guide with a scan frame, labels, tips, and Skip and Next buttons:

<img src="https://raw.githubusercontent.com/panhanheb/package_scan/main/screenshots/guide.png" width="320" alt="Scanning guide with a dotted frame over a QR label, three tips, and a Next button">

```dart
ScannerGuideScreen(
  pages: [
    ScannerGuidePage(
      title: 'Capture The Full Code',
      background: Image.asset('assets/guide.jpg', fit: BoxFit.cover),
      labels: const [
        ScannerGuideLabel(icon: Icons.qr_code_2, text: 'QR code'),
      ],
      tips: const [
        ScannerGuideTip(
          icon: Icons.center_focus_strong,
          title: 'Scan Frame',
          description: 'Fit the entire code in the scan lines.',
        ),
      ],
    ),
  ],
  onDone: openScanner,
)
```

You supply the pictures and text, and open your scanner from `onDone`. The package does not remember whether the guide has been seen. The example app has the full version under **Scanning guide**.

## Make it yours

Set colours with `ScannerThemeData`, translate every label with `ScannerLocalization`, and replace any part with `ScannerBuilders`:

```dart
FlexibleScanner(
  theme: const ScannerThemeData(
    accentColor: Color(0xFF2654F5),
  ),
  localization: const ScannerLocalization(
    instruction: 'Hold the code inside the frame',
  ),
  config: ScannerConfig(
    motion: ScannerMotionConfig.premium(accent: const Color(0xFF2654F5)),
    overlay: const ScannerOverlayConfig(
      roundedCorners: true,
      animation: ScannerAnimationConfig(
        enabled: true,
        style: ScannerAnimationStyle.gradientSweep,
        color: Color(0xFF2654F5),
      ),
    ),
  ),
  builders: ScannerBuilders(
    resultBuilder: (context, controller, result) => Text(result.value),
  ),
)
```

See [customization](doc/CUSTOMIZATION.md) for every option.

## Example app

```sh
cd example
flutter run
```

It opens on a list of demos, each showing a different screen or effect.

## Good to know

- Treat scanned text as untrusted input. Check it before opening a link or calling an API.
- A round or custom frame only changes how it looks. Detection always uses a rectangle.
- Scanning pauses when the app goes to the background and resumes when it returns.
- Automated tests use a fake camera, so check scanning on real devices before a release.

## Documentation

[Getting started](doc/GETTING_STARTED.md) · [Customization](doc/CUSTOMIZATION.md) · [API reference](doc/API_REFERENCE.md) · [Platform setup](doc/PLATFORM_SETUP.md) · [Examples](doc/EXAMPLES.md) · [Architecture](doc/ARCHITECTURE.md) · [Testing](doc/TESTING.md) · [Contributing](doc/CONTRIBUTING.md) · [Changelog](CHANGELOG.md)

## License

MIT. See [LICENSE](LICENSE).
