import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

/// Common retail barcode symbologies, reused by several demos.
const List<ScannerBarcodeFormat> retailFormats = <ScannerBarcodeFormat>[
  ScannerBarcodeFormat.code128,
  ScannerBarcodeFormat.ean13,
  ScannerBarcodeFormat.ean8,
  ScannerBarcodeFormat.upcA,
  ScannerBarcodeFormat.upcE,
];

/// Every integration shown by the example app.
enum ScannerDemo {
  premium(
    'Premium animated scanner',
    'Gradient sweep, glowing frame, detection boxes, success burst.',
    Icons.auto_awesome,
  ),
  laser(
    'Classic laser',
    'Bouncing laser line with a soft trail behind it.',
    Icons.horizontal_rule,
  ),
  gradientSweep(
    'Gradient sweep',
    'A translucent band sweeping across the scan window.',
    Icons.gradient,
  ),
  cornerPulse(
    'Pulsing corners',
    'Corner marks that breathe and glow in place.',
    Icons.crop_free,
  ),
  detectionBoxes(
    'Detection boxes',
    'Animated outlines around every code the camera can see.',
    Icons.center_focus_strong,
  ),
  tapToFocus(
    'Tap to focus',
    'Focus reticle animation, forwarded to the camera where supported.',
    Icons.filter_center_focus,
  ),
  resultSheet(
    'Animated result sheet',
    'Validated results presented in a motion-matched bottom sheet.',
    Icons.vertical_align_bottom,
  ),
  modeTransition(
    'Mode transitions',
    'Morph the scan frame between QR, barcode, and document shapes.',
    Icons.swap_horiz,
  ),
  continuous(
    'Continuous scanning',
    'Keeps scanning while filtering repeated values.',
    Icons.repeat,
  ),
  gallery(
    'Scan from gallery',
    'Injects an image picker supplied by the host app.',
    Icons.photo_library,
  ),
  headless(
    'Headless integration',
    'Builds a complete custom layout around the engine preview.',
    Icons.code,
  ),
  playground(
    'Animation playground',
    'Change every animation, colour, and shape while the camera runs.',
    Icons.tune,
  ),
  reducedMotion(
    'Reduced motion',
    'The same scanner with all animation suppressed.',
    Icons.accessibility_new,
  );

  const ScannerDemo(this.title, this.description, this.icon);

  final String title;
  final String description;
  final IconData icon;

  /// Whether the demo renders its own layout instead of the packaged one.
  bool get isCustomLayout =>
      this == ScannerDemo.headless || this == ScannerDemo.playground;

  /// The scanner configuration this demo starts with.
  ScannerConfig buildConfig({Color accent = exampleAccent}) => ScannerConfig(
    mode: this == ScannerDemo.continuous
        ? ScannerMode.continuous
        : ScannerMode.single,
    formats: switch (this) {
      ScannerDemo.detectionBoxes || ScannerDemo.continuous => const [],
      ScannerDemo.resultSheet => retailFormats,
      _ => const [],
    },
    duplicateWindow: const Duration(seconds: 3),
    overlay: _overlay(accent),
    motion: _motion(accent),
    imagePicker: this == ScannerDemo.gallery
        ? () async =>
              (await ImagePicker().pickImage(source: ImageSource.gallery))?.path
        : null,
    resultPresentation: this == ScannerDemo.resultSheet
        ? ScannerResultPresentation.bottomSheet
        : ScannerResultPresentation.overlay,
  );

  ScannerOverlayConfig _overlay(Color accent) {
    final base = ScannerOverlayConfig(
      enabled: !isCustomLayout,
      borderColor: Colors.white,
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.62,
    );
    return switch (this) {
      ScannerDemo.premium => base.copyWith(
        frameGlowColor: accent,
        frameGlowRadius: 10,
        borderGradient: <Color>[Colors.white, accent],
        animation: ScannerAnimationConfig(
          enabled: true,
          style: ScannerAnimationStyle.gradientSweep,
          color: accent,
          duration: const Duration(milliseconds: 2200),
          bounce: false,
          glowRadius: 8,
          sweepExtent: 70,
        ),
      ),
      ScannerDemo.laser => base.copyWith(
        animation: ScannerAnimationConfig(
          enabled: true,
          style: ScannerAnimationStyle.verticalLaser,
          color: accent,
          thickness: 2.5,
          glowRadius: 6,
          trailExtent: 44,
        ),
      ),
      ScannerDemo.gradientSweep => base.copyWith(
        animation: ScannerAnimationConfig(
          enabled: true,
          style: ScannerAnimationStyle.gradientSweep,
          color: accent,
          bounce: false,
          direction: ScannerLaserDirection.topToBottom,
        ),
      ),
      ScannerDemo.cornerPulse => base.copyWith(
        animation: ScannerAnimationConfig(
          enabled: true,
          style: ScannerAnimationStyle.cornerPulse,
          color: accent,
          glowRadius: 7,
          duration: const Duration(milliseconds: 1100),
        ),
      ),
      ScannerDemo.modeTransition => base.copyWith(
        animation: ScannerAnimationConfig(
          enabled: true,
          style: ScannerAnimationStyle.breathing,
          color: accent,
        ),
      ),
      ScannerDemo.reducedMotion => base,
      _ => base.copyWith(
        animation: ScannerAnimationConfig(
          enabled: true,
          style: ScannerAnimationStyle.verticalLaser,
          color: accent,
        ),
      ),
    };
  }

  ScannerMotionConfig _motion(Color accent) {
    if (this == ScannerDemo.reducedMotion) return ScannerMotionConfig.none;
    final premium = ScannerMotionConfig.premium(accent: accent);
    return switch (this) {
      ScannerDemo.premium || ScannerDemo.playground => premium,
      ScannerDemo.detectionBoxes => premium.copyWith(
        success: const ScannerSuccessAnimationConfig(),
        focus: const ScannerFocusAnimationConfig(),
      ),
      ScannerDemo.tapToFocus => ScannerMotionConfig(
        focus: ScannerFocusAnimationConfig(enabled: true, color: accent),
      ),
      ScannerDemo.resultSheet => ScannerMotionConfig(
        success: ScannerSuccessAnimationConfig(enabled: true, color: accent),
      ),
      _ => const ScannerMotionConfig(),
    };
  }
}

/// Accent colour used by the demos unless the playground overrides it.
const Color exampleAccent = Color(0xFF69F0AE);
