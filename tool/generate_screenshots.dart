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
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';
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
    'glass',
    'Liquid Glass chrome: translucent, blurred controls and result panel.',
    const ScannerOverlayConfig(
      cornerRadius: 22,
      cornerLength: 34,
      opacity: 0.55,
      borderGradient: <Color>[Colors.white, _accent],
      frameGlowColor: _accent,
      frameGlowRadius: 8,
      animation: ScannerAnimationConfig(
        enabled: true,
        style: ScannerAnimationStyle.gradientSweep,
        color: _accent,
        thickness: 2,
        glowRadius: 7,
        sweepExtent: 70,
      ),
    ),
    motion: ScannerMotionConfig.premium(accent: _accent),
    theme: const ScannerThemeData(glass: GlassTheme()),
    detections: true,
    advance: const Duration(milliseconds: 900),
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
  ScannerThemeData theme = const ScannerThemeData(),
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
          theme: theme,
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
///
/// Approximates a phone pointed at a printed code on a desk: a lit surface,
/// the card tilted away from the lens, a contact shadow under it, falloff
/// toward the edges, and sensor grain over everything.
class _StandInCamera extends StatelessWidget {
  const _StandInCamera();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.45, -0.75),
            radius: 1.5,
            colors: <Color>[
              Color(0xFF55606E),
              Color(0xFF2A313B),
              Color(0xFF12161B),
            ],
            stops: <double>[0.0, 0.45, 1.0],
          ),
        ),
      ),
      Center(
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateX(0.20)
            ..rotateY(-0.10)
            ..rotateZ(-0.035),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F4EF),
              borderRadius: BorderRadius.circular(5),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0xCC000000),
                  blurRadius: 34,
                  spreadRadius: -6,
                  offset: Offset(6, 20),
                ),
              ],
            ),
            child: CustomPaint(
              size: const Size(126, 126),
              painter: _QrPainter(),
            ),
          ),
        ),
      ),
      const IgnorePointer(child: CustomPaint(painter: _LensPainter())),
    ],
  );
}

/// Paints a real, scannable QR code for the package's pub.dev page.
class _QrPainter extends CustomPainter {
  static final QrImage _image = QrImage(
    QrCode.fromData(
      data: 'https://pub.dev/packages/mobileapp_scanner',
      errorCorrectLevel: QrErrorCorrectLevel.M,
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final int count = _image.moduleCount;
    final double cell = size.width / count;
    final Paint paint = Paint()..color = const Color(0xFF14181D);
    for (int row = 0; row < count; row++) {
      for (int col = 0; col < count; col++) {
        if (_image.isDark(row, col)) {
          // Overdraw a hair to avoid seams between modules.
          canvas.drawRect(
            Rect.fromLTWH(col * cell, row * cell, cell + 0.35, cell + 0.35),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => false;
}

/// Vignette and sensor grain, which sell the frame as a camera image.
class _LensPainter extends CustomPainter {
  const _LensPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment.center,
          radius: 0.95,
          colors: <Color>[
            Color(0x00000000),
            Color(0x00000000),
            Color(0xB3000000),
          ],
          stops: <double>[0.0, 0.55, 1.0],
        ).createShader(bounds),
    );

    // Seeded so successive runs produce identical files.
    final Random random = Random(7);
    final Paint grain = Paint();
    for (int i = 0; i < 900; i++) {
      final double x = random.nextDouble() * size.width;
      final double y = random.nextDouble() * size.height;
      final int alpha = 6 + random.nextInt(14);
      grain.color = random.nextBool()
          ? Color.fromARGB(alpha, 255, 255, 255)
          : Color.fromARGB(alpha, 0, 0, 0);
      canvas.drawCircle(Offset(x, y), random.nextDouble() * 0.9 + 0.3, grain);
    }
  }

  @override
  bool shouldRepaint(_LensPainter oldDelegate) => false;
}
