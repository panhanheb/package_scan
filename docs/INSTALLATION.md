# Installation

## Add the package

```yaml
dependencies:
  mobileapp_scanner: ^0.1.0
```

Run `flutter pub get`. The package uses `mobile_scanner` as its default engine and `material_ui` for the default Material widgets. It requires Flutter 3.47+ and Dart 3.13+.

## Optional image picker

To scan images, add a picker to the app (the package intentionally does not depend on one):

```yaml
dependencies:
  image_picker: ^1.2.4
```

Set `ScannerConfig.imagePicker` to return the selected image's path. Gallery analysis is available only on platforms supported by the active scanner engine; check `controller.snapshot.value.supportsImageAnalysis` before offering the feature.

## Add a scanner

```dart
FlexibleScanner(
  config: const ScannerConfig(
    formats: <ScannerBarcodeFormat>[ScannerBarcodeFormat.qrCode],
  ),
)
```

Continue with [platform setup](PLATFORM_SETUP.md) and [getting started](GETTING_STARTED.md).
