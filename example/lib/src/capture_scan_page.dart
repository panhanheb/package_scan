import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

/// Camera-app layout that scans when the shutter is pressed.
class CaptureScanPage extends StatefulWidget {
  const CaptureScanPage({this.controller, this.builders, super.key});

  /// Replaces the camera, for tests and screenshots.
  final FlexibleScannerController? controller;
  final ScannerBuilders? builders;

  @override
  State<CaptureScanPage> createState() => _CaptureScanPageState();
}

class _CaptureScanPageState extends State<CaptureScanPage> {
  // Held in state so a rebuild does not hand the screen a new configuration.
  final ScannerConfig _config = ScannerCaptureScreen.defaultConfig.copyWith(
    mode: ScannerMode.continuous,
    imagePicker: () async =>
        (await ImagePicker().pickImage(source: ImageSource.gallery))?.path,
  );

  @override
  Widget build(BuildContext context) => ScannerCaptureScreen(
    controller: widget.controller,
    config: _config,
    builders: widget.builders ?? const ScannerBuilders(),
    title: 'Scan a product',
  );
}
