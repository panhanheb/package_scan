# Getting started

## Ready-to-use screen

```dart
import 'package:mobileapp_scanner/mobileapp_scanner.dart';
import 'package:material_ui/material_ui.dart';

class QrScannerPage extends StatelessWidget {
  const QrScannerPage({super.key});

  @override
  Widget build(BuildContext context) => FlexibleScanner(
        title: 'Scan QR code',
        onClose: () => Navigator.maybePop(context),
        config: const ScannerConfig(
          formats: <ScannerBarcodeFormat>[ScannerBarcodeFormat.qrCode],
          mode: ScannerMode.single,
        ),
      );
}
```

The package-created controller starts after the preview is mounted and is disposed with the screen.

## Embedded view and result stream

Create the controller above the view when the app needs direct result callbacks or buttons elsewhere:

```dart
class EmbeddedScannerState extends State<EmbeddedScanner> {
  late final FlexibleScannerController scanner;
  StreamSubscription<ScannerResult>? results;

  @override
  void initState() {
    super.initState();
    scanner = FlexibleScannerController(
      config: const ScannerConfig(mode: ScannerMode.continuous),
    );
    results = scanner.results.listen((result) {
      if (result.isValid) handleCode(result.value);
    });
  }

  @override
  Widget build(BuildContext context) => FlexibleScannerView(
        controller: scanner,
        showInstructions: false,
      );

  @override
  void dispose() {
    results?.cancel();
    scanner.dispose();
    super.dispose();
  }
}
```

The passed controller owns its engine unless `ownsEngine: false` is set. Widgets receiving a controller do not dispose it.

## Headless camera UI

The headless API uses the same engine and result pipeline without the default overlay or controls. Build the engine preview first; the controller starts after the widget has mounted it.

```dart
final scanner = FlexibleScannerController(
  config: const ScannerConfig(mode: ScannerMode.continuous),
);

Widget build(BuildContext context) => Stack(
      fit: StackFit.expand,
      children: <Widget>[
        scanner.engine.buildCameraView(),
        const MyCustomFrame(),
        MyControls(controller: scanner),
      ],
    );

// After the preview is attached:
await scanner.initialize();
await scanner.start();
```

In a `State` widget, schedule initialization from a post-frame callback. Cancel result subscriptions and dispose the controller when the owning state is removed.

## Gallery image scan

```dart
final imagePicker = ImagePicker();
final controller = FlexibleScannerController(
  config: ScannerConfig(
    imagePicker: () async =>
        (await imagePicker.pickImage(source: ImageSource.gallery))?.path,
  ),
);
```

The default gallery control calls the injected picker and then `controller.scanImage(path)`. Picking and photo-library permission remain the app's responsibility.

To scan images without a camera at all, use `FlexibleImageScanner`:

```dart
FlexibleImageScanner(
  imagePicker: () async =>
      (await ImagePicker().pickImage(source: ImageSource.gallery))?.path,
  onResults: (results) {
    for (final result in results.where((result) => result.isValid)) {
      // Use result.value.
    }
  },
)
```
