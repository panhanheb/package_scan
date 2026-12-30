import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

/// Camera on a rounded card, with flash and upload buttons beneath it.
class CardScanPage extends StatefulWidget {
  const CardScanPage({super.key});

  @override
  State<CardScanPage> createState() => _CardScanPageState();
}

class _CardScanPageState extends State<CardScanPage> {
  // Held in state so a rebuild does not hand the screen a new configuration.
  final ScannerConfig _config = ScannerConfig(
    mode: ScannerMode.continuous,
    overlay: ScannerCardScreen.defaultOverlay,
    imagePicker: () async =>
        (await ImagePicker().pickImage(source: ImageSource.gallery))?.path,
  );

  @override
  Widget build(BuildContext context) =>
      ScannerCardScreen(title: 'Scan', config: _config);
}
