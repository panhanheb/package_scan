import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

const _pages = <ScannerGuidePage>[
  ScannerGuidePage(
    title: 'First',
    background: ColoredBox(color: Colors.red),
    labels: <ScannerGuideLabel>[
      ScannerGuideLabel(icon: Icons.qr_code, text: 'QR'),
    ],
    tips: <ScannerGuideTip>[
      ScannerGuideTip(
        icon: Icons.visibility,
        title: 'Tip',
        description: 'Keep it clear.',
      ),
    ],
  ),
  ScannerGuidePage(
    title: 'Second',
    background: ColoredBox(color: Colors.blue),
  ),
];

void main() {
  const text = ScannerLocalization();
  late int done;
  late int skipped;

  setUp(() => done = skipped = 0);

  Widget host({bool skip = true, bool reduced = false}) => MaterialApp(
    home: ScannerGuideScreen(
      pages: _pages,
      reducedMotion: reduced,
      onDone: () => done++,
      onSkip: skip ? () => skipped++ : null,
    ),
  );

  testWidgets('walks through the pages and finishes', (tester) async {
    await tester.pumpWidget(host());
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Keep it clear.'), findsOneWidget);
    expect(find.text('QR'), findsOneWidget);

    await tester.tap(find.text(text.guideNext));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    expect(find.text(text.guideSkip), findsNothing);
    expect(done, 0);

    await tester.tap(find.text(text.guideDone));
    expect(done, 1);
  });

  testWidgets('swiping back restores the next button', (tester) async {
    await tester.pumpWidget(host());
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(text.guideDone), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(text.guideNext), findsOneWidget);
  });

  testWidgets('skips, falling back to onDone', (tester) async {
    await tester.pumpWidget(host());
    await tester.tap(find.text(text.guideSkip));
    expect((skipped, done), (1, 0));

    await tester.pumpWidget(host(skip: false));
    await tester.tap(find.text(text.guideSkip));
    expect((skipped, done), (1, 1));
  });

  testWidgets('jumps between pages when motion is reduced', (tester) async {
    await tester.pumpWidget(host(reduced: true));
    await tester.tap(find.text(text.guideNext));
    await tester.pump();
    expect(find.text('Second'), findsOneWidget);
    expect(find.text('First'), findsNothing);
  });

  testWidgets('fits small, sideways, and large-text screens', (tester) async {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    for (final size in const <Size>[Size(320, 480), Size(740, 360)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(host());
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });
}
