import 'package:flutter_test/flutter_test.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

void main() {
  group('ScannerConfig', () {
    test('uses production defaults', () {
      const config = ScannerConfig();

      expect(config.mode, ScannerMode.single);
      expect(config.formats, isEmpty);
      expect(config.preventDuplicates, isTrue);
      expect(config.detectMultipleBarcodes, isTrue);
      expect(config.autoStart, isTrue);
      expect(config.initialFacing, ScannerCameraFacing.back);
      expect(config.resultPresentation, ScannerResultPresentation.overlay);
    });

    test('copyWith preserves unspecified values and copies formats', () {
      const config = ScannerConfig(
        mode: ScannerMode.continuous,
        formats: <ScannerBarcodeFormat>[
          ScannerBarcodeFormat.qrCode,
          ScannerBarcodeFormat.ean13,
        ],
      );

      final copy = config.copyWith(
        autoStart: false,
        resultPresentation: ScannerResultPresentation.bottomSheet,
      );

      expect(copy.mode, ScannerMode.continuous);
      expect(copy.formats, config.formats);
      expect(copy.autoStart, isFalse);
      expect(copy.resultPresentation, ScannerResultPresentation.bottomSheet);
    });
  });

  test('overlay and animation configurations copy nested values', () {
    const overlay = ScannerOverlayConfig(
      shape: ScannerOverlayShape.circle,
      animation: ScannerAnimationConfig(
        enabled: true,
        style: ScannerAnimationStyle.pulse,
      ),
    );

    final copy = overlay.copyWith(opacity: 0.25);

    expect(copy.shape, ScannerOverlayShape.circle);
    expect(copy.animation.enabled, isTrue);
    expect(copy.opacity, 0.25);
  });
}
