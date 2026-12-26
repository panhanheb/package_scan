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
// To use a real photograph as the camera feed instead of the drawn scene, drop
// it in `tool/backdrops/` and regenerate. See `tool/backdrops/README.md`.
//
// Replace any file in `screenshots/` with a real device capture of the same
// name to use a photo of the live camera instead.

import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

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
    'capture',
    'Glass capture chrome: mode pills, a shutter, and a dashed scan frame.',
    const ScannerOverlayConfig(
      width: 330,
      height: 330,
      cornerRadius: 28,
      cornerLength: 46,
      opacity: 0.16,
      borderColor: Colors.white,
      borderWidth: 4,
      dashLength: 9,
      dashGap: 7,
    ),
    theme: const ScannerThemeData(
      glass: GlassTheme.light(),
      textStyle: TextStyle(color: Color(0xFF11161C)),
    ),
    captureChrome: true,
  );

  _shot(
    'premium',
    'Gradient sweep with a glowing frame and detection boxes.',
    const ScannerOverlayConfig(
      width: 330,
      height: 330,
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.46,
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
      width: 330,
      height: 330,
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.46,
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
      width: 330,
      height: 330,
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.46,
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
      width: 330,
      height: 330,
      cornerRadius: 22,
      cornerLength: 34,
      opacity: 0.34,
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
    // Light glass: a frosted white panel over the scene. The text colour has
    // to come with it, since the default white would vanish on it.
    theme: const ScannerThemeData(
      glass: GlassTheme.light(),
      textStyle: TextStyle(color: Color(0xFF11161C)),
    ),
    detections: true,
    advance: const Duration(milliseconds: 900),
  );

  _shot(
    'detection-boxes',
    'Animated outlines around every code in view.',
    const ScannerOverlayConfig(
      width: 330,
      height: 330,
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.42,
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
  bool captureChrome = false,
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

    // Decoded up front rather than through an ImageProvider: a golden has to
    // be captured from a frame where the image is already on the canvas.
    final ui.Image? photo = await tester.runAsync<ui.Image?>(
      () => _loadBackdrop(name),
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Roboto'),
        home: _Frame(
          captureChrome: captureChrome,
          glass: theme.glass,
          scanner: FlexibleScannerView(
            showInstructions: false,
            showControls: !captureChrome,
            theme: theme,
            controller: controller,
            builders: ScannerBuilders(
              cameraBuilder: (context, engine, controller, constraints) =>
                  _StandInCamera(photo: photo),
            ),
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
          // Placed on the drawn card, which sits centred at 188 logical
          // pixels square. A 1000x1600 frame covers a 390x844 view at 0.5275
          // with the sides cropped, so image x maps to view x * 0.5275 - 68.75.
          corners: <Offset>[
            Offset(322, 622),
            Offset(678, 622),
            Offset(678, 978),
            Offset(322, 978),
          ],
        ),
        if (multiple)
          const ScannerEngineBarcode(
            value: '5901234123457',
            format: ScannerBarcodeFormat.ean13,
            corners: <Offset>[
              Offset(360, 1040),
              Offset(680, 1040),
              Offset(680, 1130),
              Offset(360, 1130),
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

/// Wraps the scanner, optionally adding the glass capture chrome over it.
///
/// The mode pills and the capture bar are standalone widgets rather than part
/// of the packaged scanner, so a shot that shows them composes them here the
/// same way a consumer would.
class _Frame extends StatefulWidget {
  const _Frame({
    required this.scanner,
    required this.captureChrome,
    this.glass,
  });

  final Widget scanner;
  final bool captureChrome;
  final GlassTheme? glass;

  @override
  State<_Frame> createState() => _FrameState();
}

class _FrameState extends State<_Frame> {
  int _mode = 1;

  @override
  Widget build(BuildContext context) {
    if (!widget.captureChrome) return widget.scanner;
    final GlassTheme glass = widget.glass ?? const GlassTheme.light();
    final Color foreground = glass.resolve(context).foreground;

    return Stack(
      children: <Widget>[
        Positioned.fill(child: widget.scanner),
        Positioned(
          left: 0,
          right: 0,
          bottom: 30,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              GlassSegmentedControl(
                items: const <String>['Barcode', 'Product', 'Label'],
                selectedIndex: _mode,
                theme: glass,
                onChanged: (int index) => setState(() => _mode = index),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassCaptureBar(
                  theme: glass,
                  onCapture: () {},
                  captureSemanticLabel: 'Capture',
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: foreground,
                    size: 26,
                  ),
                  trailing: Icon(Icons.qr_code_2, color: foreground, size: 26),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Loads the photo to use as the camera feed for `name`, if one is supplied.
///
/// Looks for `tool/backdrops/<name>.(jpg|jpeg|png)` first, then
/// `tool/backdrops/scene.(jpg|jpeg|png)` as a fallback for every shot. With no
/// file present the drawn scene is used instead, so the generator keeps
/// working in a fresh clone.
Future<ui.Image?> _loadBackdrop(String name) async {
  for (final String stem in <String>[name, 'scene']) {
    for (final String extension in <String>['jpg', 'jpeg', 'png']) {
      final File file = File('tool/backdrops/$stem.$extension');
      if (!file.existsSync()) continue;
      final ui.Codec codec = await ui.instantiateImageCodec(
        await file.readAsBytes(),
      );
      final ui.FrameInfo frame = await codec.getNextFrame();
      return frame.image;
    }
  }
  return null;
}

/// Stands in for the camera feed, which a test binding cannot provide.
///
/// Approximates a phone pointed at a printed code on a desk: a far wall thrown
/// out of focus, a lit timber surface, the card tilted away from the lens, a
/// contact shadow under it, and sensor grain over everything.
class _StandInCamera extends StatelessWidget {
  const _StandInCamera({this.photo});

  /// A real photograph to use as the feed. Supplied, it replaces the drawn
  /// scene and the drawn card entirely: the photo is the subject.
  final ui.Image? photo;

  @override
  Widget build(BuildContext context) {
    final ui.Image? photo = this.photo;
    if (photo != null) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          CustomPaint(painter: _PhotoPainter(photo)),
          const IgnorePointer(child: CustomPaint(painter: _LensPainter())),
        ],
      );
    }
    return _drawn();
  }

  Widget _drawn() => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      const CustomPaint(painter: _ScenePainter()),
      Center(
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0013)
            ..rotateX(0.19)
            ..rotateY(-0.11)
            ..rotateZ(-0.032),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFFFFFDF7), Color(0xFFDFD9CC)],
              ),
              boxShadow: const <BoxShadow>[
                // Contact shadow, then the softer cast shadow further out.
                BoxShadow(
                  color: Color(0x80000000),
                  blurRadius: 9,
                  spreadRadius: -2,
                  offset: Offset(2, 5),
                ),
                BoxShadow(
                  color: Color(0x8A000000),
                  blurRadius: 42,
                  spreadRadius: -4,
                  offset: Offset(11, 27),
                ),
              ],
            ),
            child: CustomPaint(
              size: const Size(188, 188),
              painter: _QrPainter(),
            ),
          ),
        ),
      ),
      const IgnorePointer(child: CustomPaint(painter: _LensPainter())),
    ],
  );
}

/// Draws a supplied photograph as the camera feed, cropped to fill the frame.
///
/// Cover rather than contain: a camera feed has no letterboxing, and a bar
/// down the side of a listing image reads as a bug.
class _PhotoPainter extends CustomPainter {
  const _PhotoPainter(this.photo);

  final ui.Image photo;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = max(
      size.width / photo.width,
      size.height / photo.height,
    );
    final double width = photo.width * scale;
    final double height = photo.height * scale;
    canvas.drawImageRect(
      photo,
      Rect.fromLTWH(0, 0, photo.width.toDouble(), photo.height.toDouble()),
      Rect.fromLTWH(
        (size.width - width) / 2,
        (size.height - height) / 2,
        width,
        height,
      ),
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  @override
  bool shouldRepaint(_PhotoPainter oldDelegate) => oldDelegate.photo != photo;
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

/// Paints the scene the lens is pointed at.
///
/// The lighting here is not decoration. A glass panel shows whatever sits
/// behind it, so blurring an unlit black frame produces a black panel and the
/// effect disappears. The key light and the sheen across the near edge of the
/// desk give the result panel and the toolbar something to refract.
class _ScenePainter extends CustomPainter {
  const _ScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double horizon = h * 0.26;

    // Far wall, well behind the plane of focus.
    final Rect wall = Rect.fromLTWH(0, 0, w, horizon + 1);
    canvas.drawRect(
      wall,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF1B2733), Color(0xFF364754)],
        ).createShader(wall),
    );

    // Out-of-focus highlights behind the subject. Seeded, so successive runs
    // produce identical files.
    final Random lights = Random(11);
    const List<Color> bulbs = <Color>[
      Color(0xFFFFC078),
      Color(0xFF7FE9D0),
      Color(0xFFFFFFFF),
      Color(0xFFFFA94D),
    ];
    for (int i = 0; i < 18; i++) {
      final double radius = 13 + lights.nextDouble() * 33;
      canvas.drawCircle(
        Offset(lights.nextDouble() * w, lights.nextDouble() * horizon * 1.05),
        radius,
        Paint()
          ..color = bulbs[lights.nextInt(bulbs.length)].withValues(
            alpha: 0.10 + lights.nextDouble() * 0.20,
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.55),
      );
    }

    // The desk, running from the far edge down to the lens.
    final Rect desk = Rect.fromLTWH(0, horizon, w, h - horizon);
    canvas.drawRect(
      desk,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF7C6048),
            Color(0xFF583F2D),
            Color(0xFF34271D),
          ],
          stops: <double>[0.0, 0.45, 1.0],
        ).createShader(desk),
    );

    // The far edge of the desk is well outside the plane of focus, so it reads
    // as a soft transition rather than the hard seam a plain rect leaves.
    canvas.drawRect(
      Rect.fromLTWH(0, horizon - h * 0.035, w, h * 0.07),
      Paint()
        ..color = const Color(0xFF4A3A2C).withValues(alpha: 0.85)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.018),
    );

    // Grain of the timber, softened by the shallow depth of field.
    canvas.save();
    canvas.clipRect(desk);
    final Random timber = Random(5);
    for (int i = 0; i < 26; i++) {
      final double y = horizon + timber.nextDouble() * (h - horizon);
      canvas.drawLine(
        Offset(-20, y),
        Offset(w + 20, y + (timber.nextDouble() - 0.5) * 26),
        Paint()
          ..color =
              (timber.nextBool()
                      ? const Color(0xFF2A1E14)
                      : const Color(0xFF8E6E4F))
                  .withValues(alpha: 0.10 + timber.nextDouble() * 0.12)
          ..strokeWidth = 1 + timber.nextDouble() * 3
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
      );
    }
    canvas.restore();

    // Key light, falling on the subject from the upper left.
    final Offset key = Offset(w * 0.38, h * 0.47);
    final double keyRadius = w * 0.66;
    canvas.drawCircle(
      key,
      keyRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFEBCE).withValues(alpha: 0.36),
            const Color(0xFFFFD9A8).withValues(alpha: 0.12),
            const Color(0x00000000),
          ],
          stops: const <double>[0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: key, radius: keyRadius)),
    );

    // A sheen across the near edge of the desk, under the result panel and the
    // toolbar. This is what the glass chrome blurs.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.52, h * 0.88),
        width: w * 1.5,
        height: h * 0.24,
      ),
      Paint()
        ..color = const Color(0xFFFFCB8F).withValues(alpha: 0.34)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.05),
    );

    // A cooler bounce on the right, so the glass picks up two tints rather
    // than one flat wash.
    canvas.drawCircle(
      Offset(w * 0.94, h * 0.71),
      w * 0.36,
      Paint()
        ..color = const Color(0xFF6FD6FF).withValues(alpha: 0.18)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.2),
    );
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => false;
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
          radius: 1.0,
          colors: <Color>[
            Color(0x00000000),
            Color(0x00000000),
            Color(0x70000000),
          ],
          stops: <double>[0.0, 0.58, 1.0],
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
