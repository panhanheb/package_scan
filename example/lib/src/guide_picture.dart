import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A drawn parcel with a QR label, standing in for the photograph an
/// application would supply.
class GuidePicture extends StatelessWidget {
  const GuidePicture({this.lowLight = false, super.key});

  /// Darkens the scene around a pool of light, as a flash would.
  final bool lowLight;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRect(child: CustomPaint(painter: _ParcelPainter(lowLight))),
  );
}

class _ParcelPainter extends CustomPainter {
  const _ParcelPainter(this.lowLight);

  final bool lowLight;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    // The middle of the scan frame the guide draws over the picture.
    final center = Offset(size.width / 2, size.height * 0.53);
    _paintTable(canvas, bounds);

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(-0.1);
    _paintBox(canvas);
    _paintLabel(canvas);
    canvas.restore();

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(0, center.dy / size.height * 2 - 1),
          radius: lowLight ? 0.62 : 1.1,
          colors: <Color>[
            const Color(0x00000000),
            if (lowLight) const Color(0xE6060A12) else const Color(0x73200A04),
          ],
          stops: const <double>[0.35, 1],
        ).createShader(bounds),
    );
  }

  void _paintTable(Canvas canvas, Rect bounds) {
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFD2502C), Color(0xFF9C3219)],
        ).createShader(bounds),
    );
    // Window light falling across the table.
    final light = Path()
      ..moveTo(bounds.width * 0.55, 0)
      ..lineTo(bounds.width * 1.05, 0)
      ..lineTo(bounds.width * 0.45, bounds.height)
      ..lineTo(-bounds.width * 0.1, bounds.height)
      ..close();
    canvas.drawPath(
      light,
      Paint()
        ..color = const Color(0x40FFC58F)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );
  }

  void _paintBox(Canvas canvas) {
    final box = Rect.fromCenter(
      center: const Offset(0, 4),
      width: 296,
      height: 300,
    );
    final shape = RRect.fromRectAndRadius(box, const Radius.circular(6));
    canvas
      ..drawRRect(
        shape.shift(const Offset(12, 20)),
        Paint()
          ..color = const Color(0x8C2A0C04)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      )
      ..drawRRect(
        shape,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFFE3B988), Color(0xFFBF8E5C)],
          ).createShader(box),
      );
    // The flaps meet in the middle, under the tape.
    canvas
      ..drawLine(
        box.centerLeft,
        box.centerRight,
        Paint()
          ..color = const Color(0x668A5F36)
          ..strokeWidth = 2,
      )
      ..drawRect(
        Rect.fromCenter(center: box.center, width: box.width, height: 58),
        Paint()..color = const Color(0x59F7E3C4),
      );
  }

  void _paintLabel(Canvas canvas) {
    final label = Rect.fromCenter(center: Offset.zero, width: 176, height: 216);
    final shape = RRect.fromRectAndRadius(label, const Radius.circular(6));
    canvas
      ..drawRRect(
        shape.shift(const Offset(2, 4)),
        Paint()
          ..color = const Color(0x59401A08)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawRRect(shape, Paint()..color = const Color(0xFFFFFCF6));

    final ink = Paint()..color = const Color(0xFF1D1A19);
    const side = 140.0;
    final cell = side / _qr.length;
    final origin = Offset(-side / 2, label.top + 18);
    for (var row = 0; row < _qr.length; row++) {
      for (var column = 0; column < _qr.length; column++) {
        if (_qr[row][column] != '#') continue;
        // A hair of overlap hides the seams between modules.
        canvas.drawRect(
          Rect.fromLTWH(
            origin.dx + column * cell,
            origin.dy + row * cell,
            cell + 0.3,
            cell + 0.3,
          ),
          ink,
        );
      }
    }

    // Decorative bars under the code.
    final random = math.Random(4);
    var x = origin.dx;
    while (x < side / 2 - 4) {
      final width = 1.0 + random.nextInt(3);
      canvas.drawRect(Rect.fromLTWH(x, label.bottom - 44, width, 28), ink);
      x += width + 1.5 + random.nextInt(3);
    }
  }

  @override
  bool shouldRepaint(_ParcelPainter oldDelegate) =>
      oldDelegate.lowLight != lowLight;
}

/// The QR code for this package's pub.dev page, one string per row.
const List<String> _qr = <String>[
  '#######.#...#...#.###.#######',
  '#.....#.#.#####.###...#.....#',
  '#.###.#...#..####.#.#.#.###.#',
  '#.###.#.###..#####....#.###.#',
  '#.###.#....#..######..#.###.#',
  '#.....#...#.##...#.##.#.....#',
  '#######.#.#.#.#.#.#.#.#######',
  '........#..#...####.#........',
  '#.##.###.#.##.##.#.#..#..#.##',
  '.##....##.#.##.##########...#',
  '...#..###..###....#..#.##.##.',
  '###.##...##..#..#.#...###...#',
  '..#...#####.######.#.....##..',
  '.##..#.###.#.####..#..##..###',
  '##..###.#...#.#.#.#####.#.###',
  '#.####..#.#....#...#....#..#.',
  '####.##.#..###..#.#.##.###.#.',
  '....#..##.##.#.#.#..##.#.###.',
  '#.....#...#...####..#..##.#..',
  '..##....##.##....##.#.#...#..',
  '.#...######.#.#.###########..',
  '........###.#.#.#.#.#...#####',
  '#######.#..####.#..##.#.##.#.',
  '#.....#.#.#..#......#...##...',
  '#.###.#.....#..#.#..#####.###',
  '#.###.#.####.####...#...##..#',
  '#.###.#.#####...#..#...#..#.#',
  '#.....#...##..###..##.#.##.#.',
  '#######.#.#.#..#..######.#.#.',
];
