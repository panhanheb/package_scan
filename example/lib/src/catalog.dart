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

/// Sections of the home page, in display order.
enum DemoGroup {
  effects('Scan effects'),
  results('Detection and results'),
  screens('Screens and images'),
  custom('Customize');

  const DemoGroup(this.title);

  final String title;
}

/// Every integration shown by the example app.
///
/// Each value carries its own copy and starting animation, so the home page,
/// the demo page, and the tests all read from this one table.
enum ScannerDemo {
  premium(
    'Premium animated scanner',
    'Gradient sweep, glowing frame, '
        'detection boxes, success burst.',
    Icons.auto_awesome_rounded,
    _sweep,
  ),
  laser(
    'Classic laser',
    'Bouncing laser line with a soft trail behind it.',
    Icons.document_scanner_rounded,
    _laser,
  ),
  gradientSweep(
    'Gradient sweep',
    'A translucent band sweeping across the scan '
        'window.',
    Icons.line_weight_rounded,
    _sweep,
  ),
  cornerPulse(
    'Pulsing corners',
    'Corner marks that breathe and glow in place.',
    Icons.crop_free_rounded,
    ScannerAnimationStyle.cornerPulse,
  ),
  detectionBoxes(
    'Detection boxes',
    'Animated outlines around every code the '
        'camera can see.',
    Icons.qr_code_scanner_rounded,
    _laser,
  ),
  tapToFocus(
    'Tap to focus',
    'Focus reticle animation, forwarded to the camera '
        'where supported.',
    Icons.touch_app_rounded,
    _laser,
  ),
  resultSheet(
    'Animated result sheet',
    'Validated results presented in a '
        'motion-matched bottom sheet.',
    Icons.call_to_action_rounded,
    _laser,
  ),
  modeTransition(
    'Mode transitions',
    'Morph the scan frame between QR, '
        'barcode, and document shapes.',
    Icons.aspect_ratio_rounded,
    ScannerAnimationStyle.breathing,
  ),
  continuous(
    'Continuous scanning',
    'Keeps scanning while filtering repeated '
        'values.',
    Icons.repeat_rounded,
    _laser,
  ),
  gallery(
    'Scan from gallery',
    'Injects an image picker supplied by the host '
        'app.',
    Icons.photo_library_rounded,
    _laser,
  ),
  guide(
    'Scanning guide',
    'Onboarding tips that lead into the card layout scanner.',
    Icons.tips_and_updates_rounded,
    _still,
  ),
  cardScreen(
    'Card layout',
    'Rounded camera card with flash and upload buttons beneath it.',
    Icons.view_agenda_rounded,
    _still,
  ),
  captureScreen(
    'Capture layout',
    'Camera-style screen that scans when you press the shutter.',
    Icons.photo_camera_rounded,
    _still,
  ),
  imageScan(
    'Scan an image',
    'Finds codes in a picked image without opening the camera.',
    Icons.image_search_rounded,
    _still,
  ),
  headless(
    'Headless integration',
    'Builds a complete custom layout around the '
        'engine preview.',
    Icons.code_rounded,
    _still,
  ),
  playground(
    'Animation playground',
    'Change every animation, colour, and '
        'shape while the camera runs.',
    Icons.tune_rounded,
    _sweep,
  ),
  reducedMotion(
    'Reduced motion',
    'The same scanner with all animation '
        'suppressed.',
    Icons.motion_photos_off_rounded,
    _still,
  );

  const ScannerDemo(this.title, this.description, this.icon, this.style);

  final String title;
  final String description;
  final IconData icon;

  /// Overlay animation this demo opens with.
  final ScannerAnimationStyle style;

  /// Home page section this demo is listed under.
  DemoGroup get group => switch (this) {
    premium ||
    laser ||
    gradientSweep ||
    cornerPulse ||
    modeTransition => DemoGroup.effects,
    detectionBoxes ||
    tapToFocus ||
    resultSheet ||
    continuous => DemoGroup.results,
    gallery ||
    guide ||
    cardScreen ||
    captureScreen ||
    imageScan => DemoGroup.screens,
    headless || playground || reducedMotion => DemoGroup.custom,
  };

  /// Whether the demo renders its own layout instead of the packaged one.
  bool get isCustomLayout =>
      this == headless ||
      this == playground ||
      this == imageScan ||
      this == cardScreen ||
      this == captureScreen ||
      this == guide;

  /// Colours for the packaged scanner.
  ScannerThemeData themeFor({Color accent = exampleAccent}) => ScannerThemeData(
    accentColor: accent,
    successColor: accent,
    detectionColor: accent,
    controlBackgroundColor: const Color(0x99000000),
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
