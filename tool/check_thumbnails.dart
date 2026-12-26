// Renders the listing images at pub.dev thumbnail size, side by side, so the
// composition can be judged at the size people see first. A listing image
// that reads well full size can be an unidentifiable blob at 129px.
//
// Run with:
//
//     flutter test tool/check_thumbnails.dart --update-goldens
//
// then open tool/thumbnails.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _names = <String>[
  'capture',
  'glass',
  'premium',
  'laser',
  'corner-pulse',
  'detection-boxes',
];

void main() {
  testWidgets('thumbnail strip', (tester) async {
    final List<ui.Image> images = <ui.Image>[];
    for (final String name in _names) {
      final ui.Codec codec = (await tester.runAsync<ui.Codec>(
        () => ui.instantiateImageCodec(
          File('screenshots/$name.png').readAsBytesSync(),
        ),
      ))!;
      final ui.FrameInfo frame = (await tester.runAsync(codec.getNextFrame))!;
      images.add(frame.image);
    }

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(810, 180);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: const Color(0xFF1B1B1B),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              for (final ui.Image image in images)
                SizedBox(
                  width: 129,
                  height: 154,
                  child: RawImage(image: image, fit: BoxFit.contain),
                ),
            ],
          ),
        ),
      ),
    );

    await expectLater(find.byType(Row), matchesGoldenFile('thumbnails.png'));
  });
}
