import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

/// A 1x1 transparent PNG, so the tests decode a real image without touching
/// the filesystem.
final Uint8List _pixel = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

MemoryImage _image() => MemoryImage(Uint8List.fromList(_pixel));

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AnimatedImageSwitcher', () {
    testWidgets('shows the empty builder when there is no image', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          AnimatedImageSwitcher(
            image: null,
            emptyBuilder: (context) => const Text('nothing picked'),
          ),
        ),
      );
      expect(find.text('nothing picked'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('preserves the aspect ratio by default', (tester) async {
      await tester.pumpWidget(_host(AnimatedImageSwitcher(image: _image())));
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);
    });

    testWidgets('crossfades when the image changes', (tester) async {
      await tester.pumpWidget(_host(AnimatedImageSwitcher(image: _image())));
      await tester.pump();
      expect(find.byType(AnimatedSwitcher), findsOneWidget);

      await tester.pumpWidget(_host(AnimatedImageSwitcher(image: _image())));
      await tester.pump(const Duration(milliseconds: 60));
      // Both the outgoing and incoming image are mounted mid-transition.
      expect(find.byType(Image), findsNWidgets(2));

      // Not pumpAndSettle: the loading spinner shown until the image decodes
      // never stops, so the tree never reaches a quiet state in a test.
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('drops the transition when motion is reduced', (tester) async {
      await tester.pumpWidget(
        _host(AnimatedImageSwitcher(image: _image(), reducedMotion: true)),
      );
      expect(find.byType(AnimatedSwitcher), findsNothing);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('wraps the image in a Hero when given a tag', (tester) async {
      await tester.pumpWidget(
        _host(AnimatedImageSwitcher(image: _image(), heroTag: 'shot')),
      );
      expect(find.byType(Hero), findsOneWidget);
    });

    test('rejects durations outside the interaction band', () {
      expect(
        () => AnimatedImageSwitcher(
          image: null,
          duration: const Duration(seconds: 2),
        ),
        throwsAssertionError,
      );
    });
  });

  group('ScannerImagePreview', () {
    testWidgets('zooms and pans within the configured scale range', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(ScannerImagePreview(image: _image(), maxScale: 4)),
      );
      final InteractiveViewer viewer = tester.widget(
        find.byType(InteractiveViewer),
      );
      expect(viewer.minScale, 1);
      expect(viewer.maxScale, 4);
    });

    testWidgets('shows the empty state and no viewer without an image', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const ScannerImagePreview(image: null, emptyLabel: 'Nothing here'),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsNothing);
    });

    testWidgets('closes through the toolbar button', (tester) async {
      int closed = 0;
      await tester.pumpWidget(
        _host(
          ScannerImagePreview(
            image: _image(),
            closeTooltip: 'Close preview',
            onClose: () => closed++,
          ),
        ),
      );
      await tester.tap(find.byType(IconButton));
      expect(closed, 1);
    });

    testWidgets('renders extra actions beside the close button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          ScannerImagePreview(
            image: _image(),
            actions: <Widget>[
              IconButton(icon: const Icon(Icons.refresh), onPressed: () {}),
            ],
          ),
        ),
      );
      expect(find.byType(IconButton), findsNWidgets(2));
    });

    testWidgets('shows the title when one is given', (tester) async {
      await tester.pumpWidget(
        _host(ScannerImagePreview(image: _image(), title: 'Picked image')),
      );
      expect(find.text('Picked image'), findsOneWidget);
    });

    testWidgets('show() pushes a route that pops on close', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    ScannerImagePreview.show(context, image: _image()),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ScannerImagePreview), findsOneWidget);

      await tester.tap(find.byType(IconButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ScannerImagePreview), findsNothing);
    });

    testWidgets('resets the zoom when the image is replaced', (tester) async {
      final MemoryImage first = _image();
      await tester.pumpWidget(_host(ScannerImagePreview(image: first)));

      final TransformationController controller = tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!;
      controller.value = Matrix4.identity()..scaleByDouble(2, 2, 1, 1);
      await tester.pump();
      expect(controller.value.storage[0], 2);

      await tester.pumpWidget(_host(ScannerImagePreview(image: _image())));
      await tester.pump();
      expect(controller.value.storage[0], 1);
    });
  });
}
