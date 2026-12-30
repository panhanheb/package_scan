import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'card_scan_page.dart';
import 'guide_picture.dart';

/// Scanning tips that lead into the card layout scanner.
class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  static const List<ScannerGuideLabel> _labels = <ScannerGuideLabel>[
    ScannerGuideLabel(icon: Icons.qr_code_2, text: 'QR code'),
    ScannerGuideLabel(icon: Icons.barcode_reader, text: 'Barcode'),
    ScannerGuideLabel(icon: Icons.sell_outlined, text: 'Label'),
    ScannerGuideLabel(icon: Icons.photo_library_outlined, text: 'Library'),
  ];

  static const List<ScannerGuidePage> _pages = <ScannerGuidePage>[
    ScannerGuidePage(
      title: 'Capture The Full Code',
      background: GuidePicture(),
      labels: _labels,
      tips: <ScannerGuideTip>[
        ScannerGuideTip(
          icon: Icons.center_focus_strong,
          title: 'Scan Frame',
          description: 'Fit the entire code in the scan lines.',
        ),
        ScannerGuideTip(
          icon: Icons.zoom_out_map,
          title: 'Full Visibility',
          description: 'Don’t cut off the edges of the code.',
        ),
        ScannerGuideTip(
          icon: Icons.visibility_outlined,
          title: 'Clear Scanning',
          description: 'Keep the code flat and unobstructed.',
        ),
      ],
    ),
    ScannerGuidePage(
      title: 'Low Light Or Saved Photos',
      background: GuidePicture(lowLight: true),
      labels: _labels,
      tips: <ScannerGuideTip>[
        ScannerGuideTip(
          icon: Icons.flashlight_on_outlined,
          title: 'Flash',
          description: 'Turn it on when the code is hard to see.',
        ),
        ScannerGuideTip(
          icon: Icons.add_photo_alternate_outlined,
          title: 'Upload Image',
          description: 'Scan a code from a photo you already have.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) => ScannerGuideScreen(
    pages: _pages,
    onDone: () => Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(builder: (_) => const CardScanPage()),
    ),
  );
}
