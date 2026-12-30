// Renders demo pages in a phone frame, for the package listing. The interface is
// the real widget; only the camera feed is drawn, as a test has no camera.
//
// Regenerate from `example/` with:
//
//     flutter test tool/generate_screenshots.dart --update-goldens

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';
import 'package:mobileapp_scanner_example/src/capture_scan_page.dart';
import 'package:mobileapp_scanner_example/src/guide_page.dart';

import '../../test/support/fake_engine.dart';

void main() {
  setUpAll(_loadSdkFonts);

  testWidgets(
    'scanning guide',
    (tester) => _shoot(tester, 'guide', const GuidePage()),
  );

  testWidgets('capture layout', (tester) async {
    final engine = FakeScannerEngine();
    final controller = FlexibleScannerController(
      engine: engine,
      config: ScannerCaptureScreen.defaultConfig.copyWith(
        imagePicker: () async => null,
      ),
    );
    await _shoot(
      tester,
      'capture',
      CaptureScanPage(
        controller: controller,
        builders: ScannerBuilders(
          cameraBuilder: (context, engine, controller, constraints) =>
              const CustomPaint(painter: _ProductPainter()),
        ),
      ),
      whenShown: () async {
        engine.setState(
          const ScannerEngineState(
            isInitialized: true,
            isRunning: true,
            permission: ScannerPermissionStatus.granted,
            torchAvailable: true,
            supportsZoom: true,
            zoom: 0,
            supportsImageAnalysis: true,
          ),
        );
        // Lets the scan line reach the product.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1000));
      },
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(controller.dispose);
  });
}

/// Writes `screenshots/<name>.png` showing [page].
Future<void> _shoot(
  WidgetTester tester,
  String name,
  Widget page, {
  Future<void> Function()? whenShown,
}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(1080, 1620);
  addTearDown(tester.view.reset);
  // The test binding draws shadows as solid shapes unless told otherwise.
  debugDisableShadows = false;

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto'),
      home: _Backdrop(child: _Phone(child: page)),
    ),
  );
  await tester.pump();
  await whenShown?.call();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../../screenshots/$name.png'),
  );
  debugDisableShadows = true;
}

/// A coffee bag with a barcode on a table, in front of a blurred room.
class _ProductPainter extends CustomPainter {
  const _ProductPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF76858A), Color(0xFFB9BDB6)],
        ).createShader(bounds),
    );
    // Shapes far behind the plane of focus.
    void blur(Rect rect, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(20)),
      Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    blur(const Rect.fromLTWH(-30, 60, 130, 330), const Color(0xFF4F6166));
    blur(const Rect.fromLTWH(290, 20, 140, 250), const Color(0xFFDDE3DD));
    blur(const Rect.fromLTWH(300, 300, 120, 170), const Color(0xFF8C6F55));

    final table = Rect.fromLTRB(0, 560, size.width, size.height);
    canvas
      ..drawRect(
        table.inflate(8),
        Paint()
          ..color = const Color(0xFFA98B6C)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      )
      ..drawOval(
        const Rect.fromLTWH(50, 562, 300, 62),
        Paint()
          ..color = const Color(0x8033231A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );

    // The bag narrows to a folded, crimped top.
    const body = Rect.fromLTRB(76, 176, 314, 596);
    final bag = Path()
      ..moveTo(98, 176)
      ..lineTo(292, 176)
      ..quadraticBezierTo(300, 250, 314, 300)
      ..lineTo(308, 580)
      ..quadraticBezierTo(306, 596, 290, 596)
      ..lineTo(100, 596)
      ..quadraticBezierTo(84, 596, 82, 580)
      ..lineTo(76, 300)
      ..quadraticBezierTo(90, 250, 98, 176)
      ..close();
    canvas
      ..drawPath(
        bag,
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[
              Color(0xFF12403D),
              Color(0xFF2C7A70),
              Color(0xFF236660),
              Color(0xFF0E3432),
            ],
            stops: <double>[0, 0.32, 0.66, 1],
          ).createShader(body),
      )
      ..drawRect(
        const Rect.fromLTRB(97, 176, 293, 204),
        Paint()..color = const Color(0x40000000),
      );

    final label = RRect.fromRectAndRadius(
      const Rect.fromLTRB(106, 258, 284, 456),
      const Radius.circular(10),
    );
    canvas.drawRRect(label, Paint()..color = const Color(0xFFF8F3E8));
    _text(canvas, 'HOUSE BLEND', 278, 17, FontWeight.w700);
    _text(canvas, 'Whole bean coffee', 302, 11, FontWeight.w400);
    _barcode(canvas, const Rect.fromLTRB(124, 330, 266, 418));
    _text(canvas, '5 901234 123457', 424, 12, FontWeight.w500);
  }

  void _text(
    Canvas canvas,
    String value,
    double top,
    double size,
    FontWeight weight,
  ) {
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: const Color(0xFF1B2B29),
          fontFamily: 'Roboto',
          fontSize: size,
          fontWeight: weight,
        ),
      ),
    )..layout();
    painter.paint(canvas, Offset(195 - painter.width / 2, top));
    painter.dispose();
  }

  /// EAN-13 bars for 5901234123457.
  void _barcode(Canvas canvas, Rect rect) {
    const digits = '5901234123457';
    const left = <String>[
      '0001101', '0011001', '0010011', '0111101', '0100011', //
      '0110001', '0101111', '0111011', '0110111', '0001011',
    ];
    // Which left-hand digits use the mirrored code, for a leading 5.
    const parity = 'LGGLLG';
    String invert(String bits) =>
        bits.split('').map((bit) => bit == '0' ? '1' : '0').join();
    final bits = StringBuffer('101');
    for (var i = 1; i <= 6; i++) {
      final code = left[int.parse(digits[i])];
      bits.write(
        parity[i - 1] == 'L' ? code : invert(code).split('').reversed.join(),
      );
    }
    bits.write('01010');
    for (var i = 7; i <= 12; i++) {
      bits.write(invert(left[int.parse(digits[i])]));
    }
    bits.write('101');
    final pattern = bits.toString();
    final module = rect.width / pattern.length;
    final ink = Paint()..color = const Color(0xFF14201F);
    for (var i = 0; i < pattern.length; i++) {
      if (pattern[i] == '0') continue;
      canvas.drawRect(
        Rect.fromLTWH(
          rect.left + i * module,
          rect.top,
          module + 0.15,
          rect.height,
        ),
        ink,
      );
    }
  }

  @override
  bool shouldRepaint(_ProductPainter oldDelegate) => false;
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0xFFD9D9D6), Color(0xFFA9A9A6)],
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: FittedBox(child: child),
    ),
  );
}

/// A plain phone body with a status bar over [child].
class _Phone extends StatelessWidget {
  const _Phone({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: const Color(0xFF0B0B0C),
      borderRadius: BorderRadius.circular(56),
      border: Border.all(color: const Color(0xFF3A3A3C), width: 2),
      boxShadow: const <BoxShadow>[
        BoxShadow(
          color: Color(0x73000000),
          blurRadius: 48,
          offset: Offset(0, 26),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(44),
      child: SizedBox(
        width: 390,
        height: 844,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            padding: EdgeInsets.only(top: 48, bottom: 20),
          ),
          child: Stack(
            children: <Widget>[
              Positioned.fill(child: child),
              const Positioned(
                top: 14,
                left: 32,
                right: 28,
                child: _StatusBar(),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) => const Row(
    children: <Widget>[
      Text(
        '9:41',
        style: TextStyle(
          color: Colors.white,
          fontFamily: 'Roboto',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.none,
        ),
      ),
      Spacer(),
      Icon(Icons.signal_cellular_alt, size: 18, color: Colors.white),
      SizedBox(width: 4),
      Icon(Icons.wifi, size: 18, color: Colors.white),
      SizedBox(width: 4),
      Icon(Icons.battery_full, size: 18, color: Colors.white),
    ],
  );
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
