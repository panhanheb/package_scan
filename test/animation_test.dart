import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'support/fake_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ScannerOverlayConfig.lerp', () {
    test('interpolates geometry and snaps discrete values at the midpoint', () {
      const a = ScannerOverlayConfig(width: 200, height: 100);
      const b = ScannerOverlayConfig(
        width: 300,
        height: 200,
        shape: ScannerOverlayShape.circle,
      );

      final quarter = ScannerOverlayConfig.lerp(a, b, 0.25);
      final threeQuarters = ScannerOverlayConfig.lerp(a, b, 0.75);

      expect(quarter.width, 225);
      expect(quarter.height, 125);
      expect(quarter.shape, ScannerOverlayShape.roundedRectangle);
      expect(threeQuarters.shape, ScannerOverlayShape.circle);
    });

    test('returns the endpoints outside the unit interval', () {
      const a = ScannerOverlayConfig(width: 200);
      const b = ScannerOverlayConfig(width: 300);

      expect(ScannerOverlayConfig.lerp(a, b, 0), same(a));
      expect(ScannerOverlayConfig.lerp(a, b, 1), same(b));
      expect(ScannerOverlayConfig.lerp(a, b, -1), same(a));
      expect(ScannerOverlayConfig.lerp(a, b, 2), same(b));
    });
  });

  group('configuration equality', () {
    test('overlay and animation configurations compare by value', () {
      const a = ScannerOverlayConfig(
        borderGradient: <Color>[Colors.white, Colors.black],
        animation: ScannerAnimationConfig(
          enabled: true,
          style: ScannerAnimationStyle.gradientSweep,
        ),
      );
      const b = ScannerOverlayConfig(
        borderGradient: <Color>[Colors.white, Colors.black],
        animation: ScannerAnimationConfig(
          enabled: true,
          style: ScannerAnimationStyle.gradientSweep,
        ),
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(a.copyWith(frameGlowRadius: 4)));
    });

    test('motion configurations compare by value and copy nested values', () {
      const motion = ScannerMotionConfig(
        detectionBox: ScannerDetectionBoxConfig(enabled: true),
      );

      expect(
        motion,
        const ScannerMotionConfig(
          detectionBox: ScannerDetectionBoxConfig(enabled: true),
        ),
      );
      expect(
        motion.copyWith(enabled: false).detectionBox.enabled,
        isTrue,
        reason: 'copyWith must not reset nested configuration',
      );
      expect(ScannerMotionConfig.none.enabled, isFalse);
      expect(ScannerMotionConfig.none.transition.enabled, isFalse);
    });

    test('the premium preset turns on the headline animations', () {
      final motion = ScannerMotionConfig.premium(accent: Colors.cyan);

      expect(motion.detectionBox.enabled, isTrue);
      expect(motion.detectionBox.color, Colors.cyan);
      expect(motion.success.enabled, isTrue);
      expect(motion.focus.enabled, isTrue);
    });
  });

  group('ScannerPreviewTransform', () {
    test('maps image coordinates onto a cover-fitted preview', () {
      final transform = ScannerPreviewTransform.fit(
        imageSize: const Size(100, 200),
        previewSize: const Size(100, 200),
      );

      expect(transform(const Offset(50, 100)), const Offset(50, 100));
      expect(transform(Offset.zero), Offset.zero);
    });

    test('swaps axes when the image and preview disagree on orientation', () {
      final transform = ScannerPreviewTransform.fit(
        imageSize: const Size(1920, 1080),
        previewSize: const Size(1080, 1920),
      );

      expect(transform.swapAxes, isTrue);
      // The centre of the image maps to the centre of the preview.
      expect(transform(const Offset(960, 540)).dx, closeTo(540, 0.01));
      expect(transform(const Offset(960, 540)).dy, closeTo(960, 0.01));
    });

    test('reports an empty transform for an unknown image size', () {
      final transform = ScannerPreviewTransform.fit(
        imageSize: Size.zero,
        previewSize: const Size(100, 100),
      );

      expect(transform.isIdentityless, isTrue);
    });
  });

  group('ScannerOverlay', () {
    testWidgets('does not animate when reduced motion is requested', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ScannerOverlay(
            reducedMotion: true,
            config: ScannerOverlayConfig(
              animation: ScannerAnimationConfig(
                enabled: true,
                style: ScannerAnimationStyle.verticalLaser,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // A running ticker would leave the test with pending frames.
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('animates a laser when motion is allowed', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ScannerOverlay(
            reducedMotion: false,
            config: ScannerOverlayConfig(
              animation: ScannerAnimationConfig(
                enabled: true,
                style: ScannerAnimationStyle.verticalLaser,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('every animation style paints without throwing', (
      tester,
    ) async {
      for (final style in ScannerAnimationStyle.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: ScannerOverlay(
              reducedMotion: true,
              config: ScannerOverlayConfig(
                frameGlowRadius: 6,
                borderGradient: const <Color>[Colors.white, Colors.cyan],
                animation: ScannerAnimationConfig(
                  enabled: true,
                  style: style,
                  glowRadius: 4,
                  trailExtent: 30,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'style: ${style.name}');
      }
    });
  });

  group('painters are transparent to hit testing', () {
    testWidgets('a tap passes through the overlay to the widget below', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
              ),
              const ScannerOverlay(
                reducedMotion: true,
                config: ScannerOverlayConfig(),
              ),
            ],
          ),
        ),
      );

      await tester.tapAt(const Offset(40, 40));
      await tester.pump();

      expect(
        taps,
        1,
        reason:
            'CustomPaint.hitTestSelf defaults to true, so the overlay '
            'painter must opt out explicitly',
      );
    });

    test('every scanner painter opts out of hit testing', () {
      const overlay = ScannerOverlayPainter(config: ScannerOverlayConfig());
      const success = ScannerSuccessPainter(
        config: ScannerSuccessAnimationConfig(),
        progress: 0.5,
      );
      const focus = ScannerFocusPainter(
        config: ScannerFocusAnimationConfig(),
        point: Offset.zero,
        progress: 0.5,
      );
      const boxes = ScannerDetectionBoxPainter(
        frame: ScannerDetectionFrame.empty,
        config: ScannerDetectionBoxConfig(),
      );

      for (final painter in <CustomPainter>[overlay, success, focus, boxes]) {
        expect(painter.hitTest(Offset.zero), isFalse);
      }
    });
  });

  group('ScannerAnimatedOverlay', () {
    testWidgets('morphs between two overlay configurations', (tester) async {
      Future<void> pumpWith(double width) => tester.pumpWidget(
        MaterialApp(
          home: ScannerAnimatedOverlay(
            reducedMotion: false,
            config: ScannerOverlayConfig(width: width),
          ),
        ),
      );

      await pumpWith(200);
      await pumpWith(400);
      await tester.pump(const Duration(milliseconds: 1));

      final midway = tester
          .widget<ScannerOverlay>(find.byType(ScannerOverlay))
          .config
          .width;
      expect(midway, greaterThanOrEqualTo(200));
      expect(midway, lessThan(400));

      await tester.pumpAndSettle();
      expect(
        tester.widget<ScannerOverlay>(find.byType(ScannerOverlay)).config.width,
        400,
      );
    });

    testWidgets('jumps straight to the target under reduced motion', (
      tester,
    ) async {
      Future<void> pumpWith(double width) => tester.pumpWidget(
        MaterialApp(
          home: ScannerAnimatedOverlay(
            reducedMotion: true,
            config: ScannerOverlayConfig(width: width),
          ),
        ),
      );

      await pumpWith(200);
      await pumpWith(400);
      await tester.pump();

      expect(
        tester.widget<ScannerOverlay>(find.byType(ScannerOverlay)).config.width,
        400,
      );
    });
  });

  group('ScannerDetectionBoxes', () {
    testWidgets('paints outlines for a reported frame and clears them', (
      tester,
    ) async {
      final detections = ValueNotifier<ScannerDetectionFrame>(
        ScannerDetectionFrame.empty,
      );
      addTearDown(detections.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: ScannerDetectionBoxes(
            detections: detections,
            reducedMotion: true,
            config: const ScannerDetectionBoxConfig(
              enabled: true,
              holdDuration: Duration(milliseconds: 50),
            ),
          ),
        ),
      );

      detections.value = ScannerDetectionFrame(
        imageSize: const Size(100, 100),
        sequence: 1,
        detections: const <ScannerDetection>[
          ScannerDetection(
            format: ScannerBarcodeFormat.qrCode,
            corners: <Offset>[
              Offset(10, 10),
              Offset(40, 10),
              Offset(40, 40),
              Offset(10, 40),
            ],
          ),
        ],
      );
      await tester.pump();

      final painter = tester
          .widget<CustomPaint>(
            find.descendant(
              of: find.byType(ScannerDetectionBoxes),
              matching: find.byType(CustomPaint),
            ),
          )
          .painter;
      expect(painter, isA<ScannerDetectionBoxPainter>());
      expect(
        (painter! as ScannerDetectionBoxPainter).frame.detections,
        hasLength(1),
      );

      detections.value = const ScannerDetectionFrame(sequence: 2);
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders nothing when disabled', (tester) async {
      final detections = ValueNotifier<ScannerDetectionFrame>(
        ScannerDetectionFrame.empty,
      );
      addTearDown(detections.dispose);

      await tester.pumpWidget(
        MaterialApp(home: ScannerDetectionBoxes(detections: detections)),
      );

      expect(
        find.descendant(
          of: find.byType(ScannerDetectionBoxes),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
    });
  });

  group('ScannerSuccessAnimation', () {
    testWidgets('plays once per new trigger and reports completion', (
      tester,
    ) async {
      var completions = 0;
      Future<void> pumpWith(Object? trigger) => tester.pumpWidget(
        MaterialApp(
          home: ScannerSuccessAnimation(
            trigger: trigger,
            reducedMotion: false,
            onCompleted: () => completions++,
            config: const ScannerSuccessAnimationConfig(
              enabled: true,
              duration: Duration(milliseconds: 100),
            ),
          ),
        ),
      );

      await pumpWith(null);
      await pumpWith('first');
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pump(const Duration(milliseconds: 80));
      expect(completions, 1);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('skips the animation but still completes when reduced', (
      tester,
    ) async {
      var completions = 0;
      Future<void> pumpWith(Object? trigger) => tester.pumpWidget(
        MaterialApp(
          home: ScannerSuccessAnimation(
            trigger: trigger,
            reducedMotion: true,
            onCompleted: () => completions++,
            config: const ScannerSuccessAnimationConfig(enabled: true),
          ),
        ),
      );

      await pumpWith(null);
      await pumpWith('first');
      await tester.pump();

      expect(completions, 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('ScannerFocusReticle', () {
    testWidgets('reports a normalized focus point for a tap', (tester) async {
      final points = <Offset>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 200,
              height: 400,
              child: ScannerFocusReticle(
                reducedMotion: true,
                onFocusRequest: points.add,
                config: const ScannerFocusAnimationConfig(enabled: true),
                child: const ColoredBox(color: Color(0xFF000000)),
              ),
            ),
          ),
        ),
      );

      await tester.tapAt(tester.getCenter(find.byType(ScannerFocusReticle)));
      await tester.pump();

      expect(points, hasLength(1));
      expect(points.single.dx, closeTo(0.5, 0.01));
      expect(points.single.dy, closeTo(0.5, 0.01));
    });

    testWidgets('passes the child through untouched when disabled', (
      tester,
    ) async {
      final points = <Offset>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ScannerFocusReticle(
            onFocusRequest: points.add,
            child: const ColoredBox(color: Color(0xFF000000)),
          ),
        ),
      );

      await tester.tapAt(const Offset(100, 100));
      await tester.pump();

      expect(points, isEmpty);
      expect(find.byType(GestureDetector), findsNothing);
    });
  });

  group('ScannerFlashlightButton', () {
    testWidgets('exposes a toggled, labelled button and fires its callback', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScannerFlashlightButton(
              enabled: true,
              isOn: true,
              reducedMotion: true,
              tooltip: 'Toggle flashlight',
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      await tester.pump();

      final semantics = tester.getSemantics(
        find.byType(ScannerFlashlightButton),
      );
      expect(semantics.label, 'Toggle flashlight');
      expect(semantics.flagsCollection.isToggled, Tristate.isTrue);

      await tester.tap(find.byType(IconButton));
      expect(taps, 1);
    });

    testWidgets('is not tappable when the torch is unavailable', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScannerFlashlightButton(
              enabled: false,
              isOn: false,
              reducedMotion: true,
              onPressed: () => taps++,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(IconButton));
      expect(taps, 0);
    });
  });

  group('showScannerResultSheet', () {
    testWidgets('presents the result and resolves when dismissed', (
      tester,
    ) async {
      late BuildContext pageContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              pageContext = context;
              return const Scaffold(body: SizedBox.shrink());
            },
          ),
        ),
      );

      final sheet = showScannerResultSheet<void>(
        context: pageContext,
        title: const Text('Scan result'),
        builder: (context) => const Text('CODE-123'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Scan result'), findsOneWidget);
      expect(find.text('CODE-123'), findsOneWidget);
      expect(find.byType(ScannerResultSheet), findsOneWidget);

      Navigator.of(pageContext).pop();
      await tester.pumpAndSettle();
      await sheet;
      expect(find.byType(ScannerResultSheet), findsNothing);
    });
  });

  group('scanner view motion wiring', () {
    testWidgets('a success animation plays for a validated result', (
      tester,
    ) async {
      final controller = FlexibleScannerController(
        config: const ScannerConfig(
          autoStart: false,
          resultPresentation: ScannerResultPresentation.none,
          motion: ScannerMotionConfig(
            success: ScannerSuccessAnimationConfig(enabled: true),
          ),
        ),
        engine: FakeScannerEngine(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlexibleScannerView(
              controller: controller,
              reducedMotion: false,
              showControls: false,
              showInstructions: false,
            ),
          ),
        ),
      );
      await tester.pump();

      await controller.submitCode('example');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ScannerSuccessAnimation), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(controller.dispose);
    });

    testWidgets('reducedMotion suppresses the overlay animation', (
      tester,
    ) async {
      final controller = FlexibleScannerController(
        config: const ScannerConfig(
          autoStart: false,
          overlay: ScannerOverlayConfig(
            animation: ScannerAnimationConfig(
              enabled: true,
              style: ScannerAnimationStyle.verticalLaser,
            ),
          ),
        ),
        engine: FakeScannerEngine(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlexibleScannerView(
              controller: controller,
              reducedMotion: true,
              showControls: false,
              showInstructions: false,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(controller.dispose);
    });

    testWidgets('a custom detection builder replaces the default layer', (
      tester,
    ) async {
      final engine = FakeScannerEngine();
      final controller = FlexibleScannerController(
        config: const ScannerConfig(
          autoStart: false,
          mode: ScannerMode.continuous,
          motion: ScannerMotionConfig(
            detectionBox: ScannerDetectionBoxConfig(enabled: true),
          ),
        ),
        engine: engine,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlexibleScannerView(
              controller: controller,
              showControls: false,
              showInstructions: false,
              builders: ScannerBuilders(
                detectionBuilder: (context, controller, frame) =>
                    Text('outlines: ${frame.detections.length}'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('outlines: 0'), findsOneWidget);
      expect(find.byType(ScannerDetectionBoxes), findsNothing);

      engine.emit(<ScannerEngineBarcode>[
        const ScannerEngineBarcode(
          value: 'one',
          format: ScannerBarcodeFormat.qrCode,
          corners: <Offset>[
            Offset(0, 0),
            Offset(10, 0),
            Offset(10, 10),
            Offset(0, 10),
          ],
        ),
      ], imageSize: const Size(100, 100));
      await tester.pump();
      await tester.pump();

      expect(find.text('outlines: 1'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(controller.dispose);
    });

    testWidgets('a tap requests a focus point from the controller', (
      tester,
    ) async {
      final engine = FocusCapableFakeEngine();
      final controller = FlexibleScannerController(
        config: const ScannerConfig(
          autoStart: false,
          motion: ScannerMotionConfig(
            focus: ScannerFocusAnimationConfig(enabled: true),
          ),
        ),
        engine: engine,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlexibleScannerView(
              controller: controller,
              reducedMotion: true,
              showControls: false,
              showInstructions: false,
            ),
          ),
        ),
      );
      await tester.pump();

      // Tap in the upper-left quadrant: the centre of the preview is covered
      // by the status card while the scanner has not started.
      final preview = tester.getRect(find.byType(ScannerFocusReticle));
      await tester.tapAt(
        preview.topLeft + Offset(preview.width / 4, preview.height / 4),
      );
      await tester.pump();
      await tester.pump();

      expect(engine.focusPoints, hasLength(1));
      expect(engine.focusPoints.single.dx, closeTo(0.25, 0.02));
      expect(engine.focusPoints.single.dy, closeTo(0.25, 0.02));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(controller.dispose);
    });
  });

  group('accessibility', () {
    testWidgets('the focus reticle hints how to focus the camera', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ScannerFocusReticle(
            reducedMotion: true,
            semanticLabel: 'Tap to focus the camera',
            config: ScannerFocusAnimationConfig(enabled: true),
            child: ColoredBox(color: Color(0xFF000000)),
          ),
        ),
      );

      // Query from inside: getSemantics walks up from the element it is given,
      // and the reticle widget itself owns no semantics node.
      expect(
        tester.getSemantics(find.byType(GestureDetector)).hint,
        'Tap to focus the camera',
      );
    });

    testWidgets('the success animation is announced as a live region', (
      tester,
    ) async {
      Future<void> pumpWith(Object? trigger) => tester.pumpWidget(
        MaterialApp(
          home: ScannerSuccessAnimation(
            trigger: trigger,
            reducedMotion: false,
            semanticLabel: 'Code scanned',
            config: const ScannerSuccessAnimationConfig(
              enabled: true,
              duration: Duration(milliseconds: 200),
            ),
          ),
        ),
      );

      await pumpWith(null);
      await pumpWith('first');
      await tester.pump(const Duration(milliseconds: 60));

      final semantics = tester.getSemantics(find.byType(CustomPaint).last);
      expect(semantics.label, 'Code scanned');
      expect(semantics.flagsCollection.isLiveRegion, isTrue);

      await tester.pumpAndSettle();
    });

    testWidgets('ScannerMotionConfig.none leaves no ticker running', (
      tester,
    ) async {
      const motion = ScannerMotionConfig.none;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(motion.isActive(context), isFalse);
              return const ScannerOverlay(
                reducedMotion: true,
                config: ScannerOverlayConfig(
                  animation: ScannerAnimationConfig(
                    enabled: true,
                    style: ScannerAnimationStyle.gradientSweep,
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('respectReducedMotion: false keeps motion on', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Builder(
              builder: (context) {
                const motion = ScannerMotionConfig(respectReducedMotion: false);
                expect(motion.isActive(context), isTrue);
                expect(const ScannerMotionConfig().isActive(context), isFalse);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
    });
  });
}
