// Renders the packaged scanner UI to PNG files in `screenshots/`.
//
// These are real widget renders, not mockups: every frame, overlay, animation,
// and control below is the code this package ships. Only the camera feed is a
// stand-in, because a test binding has no camera.
//
// Regenerate with:
//
//     flutter test tool/generate_screenshots.dart --update-goldens
//
// Replace any file with a real device capture of the same name to use a photo
// of the live camera instead.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import '../test/support/fake_engine.dart';

const Color _accent = Color(0xFF69F0AE);

/// Logical size of a modern phone, captured at 2x for a crisp store listing.
const Size _phone = Size(390, 844);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadSdkFonts);

  _shot(
    'premium',
    'Gradient sweep with a glowing frame and detection boxes.',
    const ScannerOverlayConfig(
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.62,
      borderGradient: <Color>[Colors.white, _accent],
      frameGlowColor: _accent,
      frameGlowRadius: 10,
      animation: ScannerAnimationConfig(
        enabled: true,
        style: ScannerAnimationStyle.gradientSweep,
        color: _accent,
        thickness: 2,
        glowRadius: 8,
        sweepExtent: 70,
      ),
    ),
    motion: ScannerMotionConfig.premium(accent: _accent),
    detections: true,
    advance: const Duration(milliseconds: 900),
  );

  _shot(
    'laser',
    'Classic bouncing laser line with a soft trail.',
    const ScannerOverlayConfig(
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.62,
      animation: ScannerAnimationConfig(
        enabled: true,
        style: ScannerAnimationStyle.verticalLaser,
        color: _accent,
        thickness: 2.5,
        bounce: true,
        glowRadius: 6,
        trailExtent: 44,
      ),
    ),
    advance: const Duration(milliseconds: 1500),
  );

  _shot(
    'corner-pulse',
    'Corner marks that breathe and glow in place.',
    const ScannerOverlayConfig(
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.62,
      animation: ScannerAnimationConfig(
        enabled: true,
        style: ScannerAnimationStyle.cornerPulse,
        color: _accent,
        duration: Duration(milliseconds: 1100),
        glowRadius: 6,
      ),
    ),
    advance: const Duration(milliseconds: 550),
  );

  _shot(
    'detection-boxes',
    'Animated outlines around every code in view.',
    const ScannerOverlayConfig(
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.5,
      animation: ScannerAnimationConfig(
        enabled: true,
        style: ScannerAnimationStyle.verticalLaser,
        color: _accent,
        thickness: 2.5,
        bounce: true,
        trailExtent: 44,
      ),
    ),
    motion: ScannerMotionConfig.premium(accent: _accent),
    detections: true,
    multiple: true,
    advance: const Duration(milliseconds: 1200),
  );
}

/// Pumps one scanner configuration and writes `screenshots/<name>.png`.
void _shot(
  String name,
  String description,
  ScannerOverlayConfig overlay, {
  ScannerMotionConfig motion = const ScannerMotionConfig(),
  bool detections = false,
  bool multiple = false,
  Duration advance = Duration.zero,
}) {
  testWidgets(description, (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = _phone * 2;
    addTearDown(tester.view.reset);

    final engine = FakeScannerEngine();
    final controller = FlexibleScannerController(
      config: ScannerConfig(
        autoStart: false,
        duplicateWindow: const Duration(seconds: 3),
        overlay: overlay,
        motion: motion,
      ),
      engine: engine,
    );
    await tester.runAsync(controller.start);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Roboto'),
        home: FlexibleScannerView(
          showInstructions: false,
          controller: controller,
          builders: ScannerBuilders(
            cameraBuilder: (context, engine, controller, constraints) =>
                const _StandInCamera(),
          ),
        ),
      ),
    );
    await tester.pump();

    if (detections) {
      engine.emit(<ScannerEngineBarcode>[
        const ScannerEngineBarcode(
          value: 'https://pub.dev/packages/mobileapp_scanner',
          format: ScannerBarcodeFormat.qrCode,
          corners: <Offset>[
            Offset(330, 560),
            Offset(670, 560),
            Offset(670, 900),
            Offset(330, 900),
          ],
        ),
        if (multiple)
          const ScannerEngineBarcode(
            value: '5901234123457',
            format: ScannerBarcodeFormat.ean13,
            corners: <Offset>[
              Offset(360, 980),
              Offset(680, 980),
              Offset(680, 1070),
              Offset(360, 1070),
            ],
          ),
      ], imageSize: const Size(1000, 1600));
      await tester.pump();
    }

    if (advance > Duration.zero) {
      await tester.pump(advance);
    }

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/$name.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(controller.dispose);
  });
}

/// Loads Roboto and the Material icon font from the Flutter SDK cache.
///
/// Without them the test binding draws every glyph as a filled box.
Future<void> _loadSdkFonts() async {
  final String cache = File(Platform.resolvedExecutable)
      .parent
      .parent
      .parent
      .parent
      .path;
  final Directory fonts = Directory('$cache/artifacts/material_fonts');
  if (!fonts.existsSync()) {
    fail('Flutter SDK fonts not found at ${fonts.path}');
  }

  Future<void> load(String family, List<String> files) async {
    final FontLoader loader = FontLoader(family);
    for (final String file in files) {
      loader.addFont(
        File('${fonts.path}/$file').readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  }

  await load('Roboto', <String>[
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
  ]);
  await load('MaterialIcons', <String>['materialicons-regular.otf']);
}

/// Stands in for the camera feed, which a test binding cannot provide.
class _StandInCamera extends StatelessWidget {
  const _StandInCamera();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[Color(0xFF2B3440), Color(0xFF11161C)],
      ),
    ),
    child: Center(
      child: CustomPaint(
        size: const Size(128, 128),
        painter: _QrGlyphPainter(),
      ),
    ),
  );
}

/// Draws a QR-like glyph so the scan window frames something recognizable.
class _QrGlyphPainter extends CustomPainter {
  static const int _columns = 21;
  static const List<int> _rows = <int>[
    0x1F47D1,
    0x104451,
    0x175D17,
    0x104001,
    0x1F5557,
    0x000400,
    0x1E71BD,
    0x0A2C44,
    0x11557D,
    0x000A91,
    0x1F4615,
    0x105D71,
    0x1750C5,
    0x104745,
    0x1F57D1,
    0x104001,
    0x1F47D1,
    0x000000,
    0x1E5D17,
    0x0A4451,
    0x1F47D1,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / _columns;
    canvas.drawRect(
      Rect.fromLTWH(
        -cell,
        -cell,
        size.width + cell * 2,
        size.height + cell * 2,
      ),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final Paint paint = Paint()..color = const Color(0xFF101418);
    for (int y = 0; y < _rows.length; y++) {
      for (int x = 0; x < _columns; x++) {
        if ((_rows[y] >> (_columns - 1 - x)) & 1 == 1) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrGlyphPainter oldDelegate) => false;
}
