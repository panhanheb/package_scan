# Mobile App Scanner (`mobileapp_scanner`)

A Flutter package for QR code and barcode scanning with a replaceable camera engine and UI. Use the ready-to-run screen, embed the scanner view, or connect the controller to a fully custom layout.

## Features

- QR codes and common barcode formats through `mobile_scanner`.
- Single or continuous delivery, multiple detections, duplicate suppression, cooldowns, and asynchronous validation.
- Camera switching, torch, zoom, gallery image analysis, manual code entry, pause and resume.
- Replace the whole scanner layout or build individual camera, overlay, control, message, app bar, animation, and result widgets.
- Headless controller and engine APIs with observable state and a result stream.
- No application APIs, persisted scan history, automatic URL launching, or state management dependency.

## Requirements

- Flutter 3.47 or newer and Dart 3.13 or newer.
- Android, iOS, macOS, or web for the default `mobile_scanner` engine. Linux and Windows camera scanning are not supported by that engine.
- Camera permission configuration in the consuming application. See [platform setup](docs/PLATFORM_SETUP.md).

## Install

```yaml
dependencies:
  mobileapp_scanner: ^0.1.0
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

Set `layoutBuilder` to replace the complete scanner UI. See [customization](docs/CUSTOMIZATION.md) and [examples](docs/EXAMPLES.md).

## Gallery scanning

The package accepts an image path and leaves file picking to the application. Inject a picker with `ScannerConfig.imagePicker`; the gallery control is shown only when the active engine reports image-analysis support.

```dart
final picker = ImagePicker();
final config = ScannerConfig(
  imagePicker: () async =>
      (await picker.pickImage(source: ImageSource.gallery))?.path,
);
```

The package does not add an image picker dependency. See [installation](docs/INSTALLATION.md) for the optional app dependency and platform notes.

## Examples and development

Run the example application with `cd example && flutter run`. It includes default, minimal, QR, barcode, delivery, POS, custom overlay, ClipPath, headless, gallery, continuous, and theme playground examples.

```powershell
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze
flutter test
cd example
flutter analyze
flutter test
flutter build web --release
```

See [architecture](docs/ARCHITECTURE.md), [API reference](docs/API_REFERENCE.md), [testing](docs/TESTING.md), and [publishing](docs/PUBLISHING.md). Physical camera checks must be done on supported devices; automated tests use a mock engine.

## Privacy

Scanned values are delivered to the application in memory. The package does not log, upload, or persist results and never opens scanned URLs automatically. Applications should validate and handle scanned data as untrusted input.

## License

MIT. See [LICENSE](LICENSE).
