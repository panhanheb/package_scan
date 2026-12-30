import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'catalog.dart';

/// Scans codes from a picked image without opening the camera.
class ImageScanPage extends StatelessWidget {
  const ImageScanPage({super.key});

  @override
  Widget build(BuildContext context) => FlexibleImageScanner(
    title: ScannerDemo.imageScan.title,
    theme: ScannerDemo.imageScan.themeFor(),
    imagePicker: () async =>
        (await ImagePicker().pickImage(source: ImageSource.gallery))?.path,
  );
}
