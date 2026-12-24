import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

/// Accent colour used by the demos unless the playground overrides it.
const Color exampleAccent = Color(0xFF69F0AE);

/// Retail barcode symbologies, used by the result-sheet demo.
const List<ScannerBarcodeFormat> retailFormats = <ScannerBarcodeFormat>[
  ScannerBarcodeFormat.code128,
  ScannerBarcodeFormat.ean13,
  ScannerBarcodeFormat.ean8,
  ScannerBarcodeFormat.upcA,
  ScannerBarcodeFormat.upcE,
];

const ScannerAnimationStyle _laser = ScannerAnimationStyle.verticalLaser;
const ScannerAnimationStyle _sweep = ScannerAnimationStyle.gradientSweep;
const ScannerAnimationStyle _still = ScannerAnimationStyle.none;

/// Every integration shown by the example app.
///
/// Each value carries its own copy and starting animation, so the home page,
/// the demo page, and the tests all read from this one table.
enum ScannerDemo {
  premium(
    'Premium animated scanner',
    'Gradient sweep, glowing frame, '
        'detection boxes, success burst.',
    Icons.auto_awesome,
    _sweep,
  ),
  laser(
    'Classic laser',
    'Bouncing laser line with a soft trail behind it.',
    Icons.horizontal_rule,
    _laser,
  ),
  gradientSweep(
    'Gradient sweep',
    'A translucent band sweeping across the scan '
        'window.',
    Icons.gradient,
    _sweep,
  ),
  cornerPulse(
    'Pulsing corners',
    'Corner marks that breathe and glow in place.',
    Icons.crop_free,
    ScannerAnimationStyle.cornerPulse,
  ),
  detectionBoxes(
    'Detection boxes',
    'Animated outlines around every code the '
        'camera can see.',
    Icons.center_focus_strong,
    _laser,
  ),
  tapToFocus(
    'Tap to focus',
    'Focus reticle animation, forwarded to the camera '
        'where supported.',
    Icons.filter_center_focus,
    _laser,
  ),
  resultSheet(
    'Animated result sheet',
    'Validated results presented in a '
        'motion-matched bottom sheet.',
    Icons.vertical_align_bottom,
    _laser,
  ),
  modeTransition(
    'Mode transitions',
    'Morph the scan frame between QR, '
        'barcode, and document shapes.',
    Icons.swap_horiz,
    ScannerAnimationStyle.breathing,
  ),
  continuous(
    'Continuous scanning',
    'Keeps scanning while filtering repeated '
        'values.',
    Icons.repeat,
    _laser,
  ),
  gallery(
    'Scan from gallery',
    'Injects an image picker supplied by the host '
        'app.',
    Icons.photo_library,
    _laser,
  ),
  headless(
    'Headless integration',
    'Builds a complete custom layout around the '
        'engine preview.',
    Icons.code,
    _still,
  ),
  playground(
    'Animation playground',
    'Change every animation, colour, and '
        'shape while the camera runs.',
    Icons.tune,
    _sweep,
  ),
  glassScanner(
    'Liquid Glass scanner',
    'The packaged chrome rendered as translucent, blurred glass.',
    Icons.blur_on,
    _sweep,
  ),
  glassGallery(
    'Glass component gallery',
    'Every glass widget, the image preview, and live customization.',
    Icons.widgets_outlined,
    _still,
  ),
  reducedMotion(
    'Reduced motion',
    'The same scanner with all animation '
        'suppressed.',
    Icons.accessibility_new,
    _still,
  );

  const ScannerDemo(this.title, this.description, this.icon, this.style);

  final String title;
  final String description;
  final IconData icon;

  /// Overlay animation this demo opens with.
  final ScannerAnimationStyle style;

  /// Whether the demo renders its own layout instead of the packaged one.
  bool get isCustomLayout =>
      this == headless || this == playground || this == glassGallery;

  /// Liquid Glass chrome for the packaged scanner, or null for the flat look.
  ScannerThemeData themeFor({Color accent = exampleAccent}) => ScannerThemeData(
    accentColor: accent,
    successColor: accent,
    detectionColor: accent,
    controlBackgroundColor: const Color(0x99000000),
    glass: this == glassScanner ? const GlassTheme() : null,
  );

  /// The scanner configuration this demo starts with.
  ScannerConfig buildConfig({Color accent = exampleAccent}) => ScannerConfig(
    mode: this == continuous ? ScannerMode.continuous : ScannerMode.single,
    formats: this == resultSheet ? retailFormats : const [],
    duplicateWindow: const Duration(seconds: 3),
    overlay: _overlay(accent),
    motion: _motion(accent),
    imagePicker: this == gallery
        ? () async =>
              (await ImagePicker().pickImage(source: ImageSource.gallery))?.path
        : null,
    resultPresentation: this == resultSheet
        ? ScannerResultPresentation.bottomSheet
        : ScannerResultPresentation.overlay,
  );

  ScannerOverlayConfig _overlay(Color accent) {
    final bool glow = this == premium;
    return ScannerOverlayConfig(
      enabled: !isCustomLayout,
      cornerRadius: 20,
      cornerLength: 32,
      opacity: 0.62,
      borderGradient: glow ? <Color>[Colors.white, accent] : null,
      frameGlowColor: glow ? accent : null,
      frameGlowRadius: glow ? 10 : 0,
      animation: ScannerAnimationConfig(
        enabled: style != _still,
        style: style,
        color: accent,
        thickness: style == _laser ? 2.5 : 2,
        bounce: style == _laser,
        duration: Duration(
          milliseconds: style == ScannerAnimationStyle.cornerPulse
              ? 1100
              : 2200,
        ),
        glowRadius: glow ? 8 : 6,
        sweepExtent: 70,
        trailExtent: style == _laser ? 44 : 0,
      ),
    );
  }

  ScannerMotionConfig _motion(Color accent) => switch (this) {
    reducedMotion => ScannerMotionConfig.none,
    premium || playground => ScannerMotionConfig.premium(accent: accent),
    detectionBoxes => ScannerMotionConfig.premium(accent: accent).copyWith(
      success: const ScannerSuccessAnimationConfig(),
      focus: const ScannerFocusAnimationConfig(),
    ),
    tapToFocus => ScannerMotionConfig(
      focus: ScannerFocusAnimationConfig(enabled: true, color: accent),
    ),
    resultSheet => ScannerMotionConfig(
      success: ScannerSuccessAnimationConfig(enabled: true, color: accent),
    ),
    _ => const ScannerMotionConfig(),
  };
}
