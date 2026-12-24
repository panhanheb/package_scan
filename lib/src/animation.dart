import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'overlay.dart';

/// Returns true when animations should be suppressed for accessibility.
///
/// Honours the platform "reduce motion" setting through
/// [MediaQueryData.disableAnimations]. Pass [override] to force a value, which
/// is useful in tests and in golden rendering.
bool scannerReducedMotion(BuildContext context, {bool? override}) =>
    override ?? MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// How a detected barcode outline is drawn over the camera preview.
enum ScannerDetectionBoxStyle {
  /// Follow the four reported corner points, including perspective skew.
  polygon,

  /// Draw an axis-aligned rounded rectangle around the reported corners.
  rounded,

  /// Draw only corner marks around the reported bounds.
  corners,
}

/// Animated bounding boxes drawn around live barcode detections.
@immutable
class ScannerDetectionBoxConfig {
  const ScannerDetectionBoxConfig({
    this.enabled = false,
    this.style = ScannerDetectionBoxStyle.rounded,
    this.color = const Color(0xFF69F0AE),
    this.fillColor = const Color(0x2269F0AE),
    this.strokeWidth = 2.5,
    this.cornerRadius = 10,
    this.cornerLength = 14,
    this.glowRadius = 0,
    this.appearDuration = const Duration(milliseconds: 220),
    this.holdDuration = const Duration(milliseconds: 500),
    this.curve = Curves.easeOutBack,
  }) : assert(strokeWidth >= 0),
       assert(cornerRadius >= 0),
       assert(cornerLength >= 0),
       assert(glowRadius >= 0);

  final bool enabled;
  final ScannerDetectionBoxStyle style;
  final Color color;
  final Color fillColor;
  final double strokeWidth;
  final double cornerRadius;
  final double cornerLength;
  final double glowRadius;

  /// Grow-and-fade-in duration for a newly reported detection.
  final Duration appearDuration;

  /// How long a detection stays on screen after the last frame that saw it.
  final Duration holdDuration;
  final Curve curve;

  ScannerDetectionBoxConfig copyWith({
    bool? enabled,
    ScannerDetectionBoxStyle? style,
    Color? color,
    Color? fillColor,
    double? strokeWidth,
    double? cornerRadius,
    double? cornerLength,
    double? glowRadius,
    Duration? appearDuration,
    Duration? holdDuration,
    Curve? curve,
  }) => ScannerDetectionBoxConfig(
    enabled: enabled ?? this.enabled,
    style: style ?? this.style,
    color: color ?? this.color,
    fillColor: fillColor ?? this.fillColor,
    strokeWidth: strokeWidth ?? this.strokeWidth,
    cornerRadius: cornerRadius ?? this.cornerRadius,
    cornerLength: cornerLength ?? this.cornerLength,
    glowRadius: glowRadius ?? this.glowRadius,
    appearDuration: appearDuration ?? this.appearDuration,
    holdDuration: holdDuration ?? this.holdDuration,
    curve: curve ?? this.curve,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerDetectionBoxConfig &&
          other.enabled == enabled &&
          other.style == style &&
          other.color == color &&
          other.fillColor == fillColor &&
          other.strokeWidth == strokeWidth &&
          other.cornerRadius == cornerRadius &&
          other.cornerLength == cornerLength &&
          other.glowRadius == glowRadius &&
          other.appearDuration == appearDuration &&
          other.holdDuration == holdDuration &&
          other.curve == curve;

  @override
  int get hashCode => Object.hash(
    enabled,
    style,
    color,
    fillColor,
    strokeWidth,
    cornerRadius,
    cornerLength,
    glowRadius,
    appearDuration,
    holdDuration,
    curve,
  );
}

/// The one-shot animation played when a result passes validation.
@immutable
class ScannerSuccessAnimationConfig {
  const ScannerSuccessAnimationConfig({
    this.enabled = false,
    this.color = const Color(0xFF69F0AE),
    this.ringColor,
    this.duration = const Duration(milliseconds: 700),
    this.curve = Curves.easeOutCubic,
    this.strokeWidth = 4,
    this.size = 72,
    this.showCheckmark = true,
    this.showRing = true,
    this.dimColor = const Color(0x33000000),
  }) : assert(strokeWidth >= 0),
       assert(size > 0);

  final bool enabled;
  final Color color;

  /// Colour of the expanding ring. Defaults to [color] when null.
  final Color? ringColor;
  final Duration duration;
  final Curve curve;
  final double strokeWidth;
  final double size;
  final bool showCheckmark;
  final bool showRing;

  /// Tint laid over the preview for the duration of the animation.
  final Color dimColor;

  ScannerSuccessAnimationConfig copyWith({
    bool? enabled,
    Color? color,
    Color? ringColor,
    Duration? duration,
    Curve? curve,
    double? strokeWidth,
    double? size,
    bool? showCheckmark,
    bool? showRing,
    Color? dimColor,
    bool clearRingColor = false,
  }) => ScannerSuccessAnimationConfig(
    enabled: enabled ?? this.enabled,
    color: color ?? this.color,
    ringColor: clearRingColor ? null : ringColor ?? this.ringColor,
    duration: duration ?? this.duration,
    curve: curve ?? this.curve,
    strokeWidth: strokeWidth ?? this.strokeWidth,
    size: size ?? this.size,
    showCheckmark: showCheckmark ?? this.showCheckmark,
    showRing: showRing ?? this.showRing,
    dimColor: dimColor ?? this.dimColor,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerSuccessAnimationConfig &&
          other.enabled == enabled &&
          other.color == color &&
          other.ringColor == ringColor &&
          other.duration == duration &&
          other.curve == curve &&
          other.strokeWidth == strokeWidth &&
          other.size == size &&
          other.showCheckmark == showCheckmark &&
          other.showRing == showRing &&
          other.dimColor == dimColor;

  @override
  int get hashCode => Object.hash(
    enabled,
    color,
    ringColor,
    duration,
    curve,
    strokeWidth,
    size,
    showCheckmark,
    showRing,
    dimColor,
  );
}

/// The reticle drawn where the user taps to focus the camera.
///
/// The visual is always available. Moving the camera's focus point is only
/// supported by the default engine on Android and iOS; see
/// [ScannerSnapshot.supportsFocusPoint].
@immutable
class ScannerFocusAnimationConfig {
  const ScannerFocusAnimationConfig({
    this.enabled = false,
    this.tapToFocus = true,
    this.color = Colors.white,
    this.size = 84,
    this.strokeWidth = 1.6,
    this.duration = const Duration(milliseconds: 900),
    this.curve = Curves.easeOutCubic,
    this.showCorners = true,
  }) : assert(size > 0),
       assert(strokeWidth >= 0);

  final bool enabled;

  /// Forward the tap to the engine as a focus point when the platform
  /// supports it. The reticle is drawn either way.
  final bool tapToFocus;
  final Color color;
  final double size;
  final double strokeWidth;
  final Duration duration;
  final Curve curve;
  final bool showCorners;

  ScannerFocusAnimationConfig copyWith({
    bool? enabled,
    bool? tapToFocus,
    Color? color,
    double? size,
    double? strokeWidth,
    Duration? duration,
    Curve? curve,
    bool? showCorners,
  }) => ScannerFocusAnimationConfig(
    enabled: enabled ?? this.enabled,
    tapToFocus: tapToFocus ?? this.tapToFocus,
    color: color ?? this.color,
    size: size ?? this.size,
    strokeWidth: strokeWidth ?? this.strokeWidth,
    duration: duration ?? this.duration,
    curve: curve ?? this.curve,
    showCorners: showCorners ?? this.showCorners,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerFocusAnimationConfig &&
          other.enabled == enabled &&
          other.tapToFocus == tapToFocus &&
          other.color == color &&
          other.size == size &&
          other.strokeWidth == strokeWidth &&
          other.duration == duration &&
          other.curve == curve &&
          other.showCorners == showCorners;

  @override
  int get hashCode => Object.hash(
    enabled,
    tapToFocus,
    color,
    size,
    strokeWidth,
    duration,
    curve,
    showCorners,
  );
}

/// Timing for transitions between scanner overlay configurations and modes.
@immutable
class ScannerTransitionConfig {
  const ScannerTransitionConfig({
    this.enabled = true,
    this.duration = const Duration(milliseconds: 420),
    this.curve = Curves.easeOutCubic,
    this.controlDuration = const Duration(milliseconds: 220),
    this.controlCurve = Curves.easeOut,
  });

  final bool enabled;

  /// Duration used when the overlay frame morphs into a new configuration.
  final Duration duration;
  final Curve curve;

  /// Duration used by control icons, badges, and status chips.
  final Duration controlDuration;
  final Curve controlCurve;

  ScannerTransitionConfig copyWith({
    bool? enabled,
    Duration? duration,
    Curve? curve,
    Duration? controlDuration,
    Curve? controlCurve,
  }) => ScannerTransitionConfig(
    enabled: enabled ?? this.enabled,
    duration: duration ?? this.duration,
    curve: curve ?? this.curve,
    controlDuration: controlDuration ?? this.controlDuration,
    controlCurve: controlCurve ?? this.controlCurve,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerTransitionConfig &&
          other.enabled == enabled &&
          other.duration == duration &&
          other.curve == curve &&
          other.controlDuration == controlDuration &&
          other.controlCurve == controlCurve;

  @override
  int get hashCode =>
      Object.hash(enabled, duration, curve, controlDuration, controlCurve);
}

/// Appearance and motion of the default animated result bottom sheet.
@immutable
class ScannerResultSheetConfig {
  const ScannerResultSheetConfig({
    this.duration = const Duration(milliseconds: 360),
    this.curve = Curves.easeOutCubic,
    this.backgroundColor,
    this.barrierColor = const Color(0x66000000),
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(26)),
    this.padding = const EdgeInsets.fromLTRB(24, 12, 24, 24),
    this.showHandle = true,
    this.showSuccessIcon = true,
    this.isDismissible = true,
  });

  final Duration duration;
  final Curve curve;

  /// Defaults to the ambient [ColorScheme.surface] when null.
  final Color? backgroundColor;
  final Color barrierColor;
  final BorderRadiusGeometry borderRadius;
  final EdgeInsetsGeometry padding;
  final bool showHandle;
  final bool showSuccessIcon;
  final bool isDismissible;

  ScannerResultSheetConfig copyWith({
    Duration? duration,
    Curve? curve,
    Color? backgroundColor,
    Color? barrierColor,
    BorderRadiusGeometry? borderRadius,
    EdgeInsetsGeometry? padding,
    bool? showHandle,
    bool? showSuccessIcon,
    bool? isDismissible,
    bool clearBackgroundColor = false,
  }) => ScannerResultSheetConfig(
    duration: duration ?? this.duration,
    curve: curve ?? this.curve,
    backgroundColor: clearBackgroundColor
        ? null
        : backgroundColor ?? this.backgroundColor,
    barrierColor: barrierColor ?? this.barrierColor,
    borderRadius: borderRadius ?? this.borderRadius,
    padding: padding ?? this.padding,
    showHandle: showHandle ?? this.showHandle,
    showSuccessIcon: showSuccessIcon ?? this.showSuccessIcon,
    isDismissible: isDismissible ?? this.isDismissible,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerResultSheetConfig &&
          other.duration == duration &&
          other.curve == curve &&
          other.backgroundColor == backgroundColor &&
          other.barrierColor == barrierColor &&
          other.borderRadius == borderRadius &&
          other.padding == padding &&
          other.showHandle == showHandle &&
          other.showSuccessIcon == showSuccessIcon &&
          other.isDismissible == isDismissible;

  @override
  int get hashCode => Object.hash(
    duration,
    curve,
    backgroundColor,
    barrierColor,
    borderRadius,
    padding,
    showHandle,
    showSuccessIcon,
    isDismissible,
  );
}

/// Every motion feature of the default scanner UI, in one immutable value.
///
/// Set [enabled] to false to turn the whole package's motion off while keeping
/// the same static layout. [respectReducedMotion] additionally suppresses
/// motion when the platform asks for reduced motion.
@immutable
class ScannerMotionConfig {
  const ScannerMotionConfig({
    this.enabled = true,
    this.respectReducedMotion = true,
    this.detectionBox = const ScannerDetectionBoxConfig(),
    this.success = const ScannerSuccessAnimationConfig(),
    this.focus = const ScannerFocusAnimationConfig(),
    this.transition = const ScannerTransitionConfig(),
    this.resultSheet = const ScannerResultSheetConfig(),
  });

  /// A tuned, premium-feeling preset: gradient sweep with a glowing frame,
  /// live detection boxes, a success burst, and a tap-to-focus reticle.
  factory ScannerMotionConfig.premium({
    Color accent = const Color(0xFF69F0AE),
  }) => ScannerMotionConfig(
    detectionBox: ScannerDetectionBoxConfig(
      enabled: true,
      color: accent,
      fillColor: accent.withValues(alpha: 0.14),
      glowRadius: 6,
    ),
    success: ScannerSuccessAnimationConfig(enabled: true, color: accent),
    focus: const ScannerFocusAnimationConfig(enabled: true),
  );

  final bool enabled;
  final bool respectReducedMotion;
  final ScannerDetectionBoxConfig detectionBox;
  final ScannerSuccessAnimationConfig success;
  final ScannerFocusAnimationConfig focus;
  final ScannerTransitionConfig transition;
  final ScannerResultSheetConfig resultSheet;

  /// Motion configuration with every animation switched off.
  static const ScannerMotionConfig none = ScannerMotionConfig(
    enabled: false,
    transition: ScannerTransitionConfig(enabled: false),
  );

  /// Whether motion should run at all for [context].
  bool isActive(BuildContext context, {bool? reducedMotionOverride}) {
    if (!enabled) return false;
    if (!respectReducedMotion) return true;
    return !scannerReducedMotion(context, override: reducedMotionOverride);
  }

  ScannerMotionConfig copyWith({
    bool? enabled,
    bool? respectReducedMotion,
    ScannerDetectionBoxConfig? detectionBox,
    ScannerSuccessAnimationConfig? success,
    ScannerFocusAnimationConfig? focus,
    ScannerTransitionConfig? transition,
    ScannerResultSheetConfig? resultSheet,
  }) => ScannerMotionConfig(
    enabled: enabled ?? this.enabled,
    respectReducedMotion: respectReducedMotion ?? this.respectReducedMotion,
    detectionBox: detectionBox ?? this.detectionBox,
    success: success ?? this.success,
    focus: focus ?? this.focus,
    transition: transition ?? this.transition,
    resultSheet: resultSheet ?? this.resultSheet,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerMotionConfig &&
          other.enabled == enabled &&
          other.respectReducedMotion == respectReducedMotion &&
          other.detectionBox == detectionBox &&
          other.success == success &&
          other.focus == focus &&
          other.transition == transition &&
          other.resultSheet == resultSheet;

  @override
  int get hashCode => Object.hash(
    enabled,
    respectReducedMotion,
    detectionBox,
    success,
    focus,
    transition,
    resultSheet,
  );
}

/// Maps camera-input coordinates onto preview coordinates.
///
/// The default scanner preview uses [BoxFit.cover], which crops the camera
/// image. This helper reproduces that transform so overlays line up with the
/// pixels the user sees.
@immutable
class ScannerPreviewTransform {
  const ScannerPreviewTransform({
    required this.scale,
    required this.offset,
    required this.swapAxes,
    required this.imageSize,
  });

  /// Build a transform for an [imageSize] drawn into [previewSize] with [fit].
  ///
  /// When the image and the preview disagree about orientation — which happens
  /// on Android, where the sensor reports a landscape buffer for a portrait
  /// preview — the image axes are swapped before fitting.
  factory ScannerPreviewTransform.fit({
    required Size imageSize,
    required Size previewSize,
    BoxFit fit = BoxFit.cover,
  }) {
    if (imageSize.isEmpty || previewSize.isEmpty) {
      return const ScannerPreviewTransform(
        scale: Offset.zero,
        offset: Offset.zero,
        swapAxes: false,
        imageSize: Size.zero,
      );
    }
    final swap =
        (imageSize.width > imageSize.height) !=
        (previewSize.width > previewSize.height);
    final source = swap ? Size(imageSize.height, imageSize.width) : imageSize;
    final sizes = applyBoxFit(fit, source, previewSize);
    final scaleX = sizes.destination.width / sizes.source.width;
    final scaleY = sizes.destination.height / sizes.source.height;
    final drawn = Size(source.width * scaleX, source.height * scaleY);
    return ScannerPreviewTransform(
      scale: Offset(scaleX, scaleY),
      offset: Offset(
        (previewSize.width - drawn.width) / 2,
        (previewSize.height - drawn.height) / 2,
      ),
      swapAxes: swap,
      imageSize: imageSize,
    );
  }

  final Offset scale;
  final Offset offset;
  final bool swapAxes;
  final Size imageSize;

  bool get isIdentityless => imageSize.isEmpty;

  /// Convert one camera-input point into preview coordinates.
  Offset call(Offset point) {
    final p = swapAxes ? Offset(point.dy, point.dx) : point;
    return Offset(p.dx * scale.dx + offset.dx, p.dy * scale.dy + offset.dy);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerPreviewTransform &&
          other.scale == scale &&
          other.offset == offset &&
          other.swapAxes == swapAxes &&
          other.imageSize == imageSize;

  @override
  int get hashCode => Object.hash(scale, offset, swapAxes, imageSize);
}

/// Draws animated outlines around barcodes that are currently visible.
///
/// Listens to [FlexibleScannerController.detections]. Outlines grow in, hold
/// while the code stays visible, and fade out once the engine stops reporting
/// them. The widget paints inside its own [RepaintBoundary].
class ScannerDetectionBoxes extends StatefulWidget {
  const ScannerDetectionBoxes({
    required this.detections,
    this.config = const ScannerDetectionBoxConfig(),
    this.fit = BoxFit.cover,
    this.reducedMotion,
    super.key,
  });

  final ValueListenable<ScannerDetectionFrame> detections;
  final ScannerDetectionBoxConfig config;

  /// Must match the [BoxFit] the camera preview is drawn with.
  final BoxFit fit;
  final bool? reducedMotion;

  @override
  State<ScannerDetectionBoxes> createState() => _ScannerDetectionBoxesState();
}

class _ScannerDetectionBoxesState extends State<ScannerDetectionBoxes>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  ScannerDetectionFrame _frame = ScannerDetectionFrame.empty;

  /// Pending release of the current outlines. Replaced on every frame that
  /// still sees a code, so the outlines only fade once the engine goes quiet.
  Timer? _release;
  bool _holding = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.config.appearDuration,
    );
    widget.detections.addListener(_handleDetections);
    _frame = widget.detections.value;
  }

  @override
  void didUpdateWidget(covariant ScannerDetectionBoxes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detections != widget.detections) {
      oldWidget.detections.removeListener(_handleDetections);
      widget.detections.addListener(_handleDetections);
      _frame = widget.detections.value;
    }
    if (oldWidget.config.appearDuration != widget.config.appearDuration) {
      _controller.duration = widget.config.appearDuration;
    }
  }

  void _handleDetections() {
    if (!mounted) return;
    final frame = widget.detections.value;
    final reduced = scannerReducedMotion(
      context,
      override: widget.reducedMotion,
    );
    if (!frame.isEmpty) {
      setState(() {
        _frame = frame;
        _holding = true;
        if (reduced) {
          _controller.value = 1;
        } else if (!_controller.isAnimating && _controller.value < 1) {
          _controller.forward();
        }
      });
    }
    _scheduleRelease();
  }

  void _scheduleRelease() {
    _release?.cancel();
    _release = Timer(widget.config.holdDuration, () {
      _release = null;
      if (!mounted || !_holding) return;
      if (!widget.detections.value.isEmpty) return;
      setState(() {
        _holding = false;
        _frame = ScannerDetectionFrame.empty;
        _controller.value = 0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.config.enabled) return const SizedBox.shrink();
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => CustomPaint(
          size: Size.infinite,
          painter: ScannerDetectionBoxPainter(
            frame: _holding ? _frame : ScannerDetectionFrame.empty,
            config: widget.config,
            fit: widget.fit,
            progress: widget.config.curve
                .transform(_controller.value)
                .clamp(0.0, 1.5),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _release?.cancel();
    widget.detections.removeListener(_handleDetections);
    _controller.dispose();
    super.dispose();
  }
}

/// Paints the outlines produced by [ScannerDetectionBoxes].
class ScannerDetectionBoxPainter extends CustomPainter {
  const ScannerDetectionBoxPainter({
    required this.frame,
    required this.config,
    this.fit = BoxFit.cover,
    this.progress = 1,
  });

  final ScannerDetectionFrame frame;
  final ScannerDetectionBoxConfig config;
  final BoxFit fit;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (frame.isEmpty || size.isEmpty || progress <= 0) return;
    final transform = ScannerPreviewTransform.fit(
      imageSize: frame.imageSize,
      previewSize: size,
      fit: fit,
    );
    if (transform.isIdentityless) return;

    final alpha = progress.clamp(0.0, 1.0);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = config.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = config.color.withValues(alpha: config.color.a * alpha);
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = config.fillColor.withValues(alpha: config.fillColor.a * alpha);
    final glow = config.glowRadius <= 0
        ? null
        : (Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = config.strokeWidth
            ..color = config.color.withValues(alpha: config.color.a * alpha)
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              config.glowRadius,
            ));

    for (final detection in frame.detections) {
      if (detection.corners.length < 3) continue;
      final points = <Offset>[
        for (final corner in detection.corners) transform(corner),
      ];
      final path = _pathFor(points);
      // Grow the outline out of its own centre so it never jumps into place.
      final centre = _centroid(points);
      final scale = 0.88 + 0.12 * progress.clamp(0.0, 1.0);
      canvas
        ..save()
        ..translate(centre.dx, centre.dy)
        ..scale(scale)
        ..translate(-centre.dx, -centre.dy);
      if (fill.color.a > 0) canvas.drawPath(path, fill);
      if (glow != null) canvas.drawPath(path, glow);
      canvas
        ..drawPath(path, stroke)
        ..restore();
    }
  }

  Path _pathFor(List<Offset> points) {
    switch (config.style) {
      case ScannerDetectionBoxStyle.polygon:
        return Path()..addPolygon(points, true);
      case ScannerDetectionBoxStyle.rounded:
        return Path()..addRRect(
          RRect.fromRectAndRadius(
            _bounds(points),
            Radius.circular(config.cornerRadius),
          ),
        );
      case ScannerDetectionBoxStyle.corners:
        final rect = _bounds(points);
        final length = config.cornerLength.clamp(0.0, rect.shortestSide / 2);
        return Path()
          ..moveTo(rect.left, rect.top + length)
          ..lineTo(rect.left, rect.top)
          ..lineTo(rect.left + length, rect.top)
          ..moveTo(rect.right - length, rect.top)
          ..lineTo(rect.right, rect.top)
          ..lineTo(rect.right, rect.top + length)
          ..moveTo(rect.right, rect.bottom - length)
          ..lineTo(rect.right, rect.bottom)
          ..lineTo(rect.right - length, rect.bottom)
          ..moveTo(rect.left + length, rect.bottom)
          ..lineTo(rect.left, rect.bottom)
          ..lineTo(rect.left, rect.bottom - length);
    }
  }

  static Rect _bounds(List<Offset> points) {
    var left = points.first.dx;
    var top = points.first.dy;
    var right = left;
    var bottom = top;
    for (final point in points) {
      left = math.min(left, point.dx);
      top = math.min(top, point.dy);
      right = math.max(right, point.dx);
      bottom = math.max(bottom, point.dy);
    }
    return Rect.fromLTRB(left, top, right, bottom);
  }

  static Offset _centroid(List<Offset> points) {
    var dx = 0.0;
    var dy = 0.0;
    for (final point in points) {
      dx += point.dx;
      dy += point.dy;
    }
    return Offset(dx / points.length, dy / points.length);
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant ScannerDetectionBoxPainter oldDelegate) =>
      oldDelegate.frame != frame ||
      oldDelegate.config != config ||
      oldDelegate.fit != fit ||
      oldDelegate.progress != progress;
}

/// Plays a one-shot success animation whenever [trigger] changes to a new
/// non-null value.
///
/// Pass the scanned result, or any value that changes once per accepted scan.
/// The animation is skipped, and [onCompleted] still runs, when motion is
/// disabled or reduced.
class ScannerSuccessAnimation extends StatefulWidget {
  const ScannerSuccessAnimation({
    required this.trigger,
    this.config = const ScannerSuccessAnimationConfig(),
    this.reducedMotion,
    this.onCompleted,
    this.semanticLabel,
    super.key,
  });

  final Object? trigger;
  final ScannerSuccessAnimationConfig config;
  final bool? reducedMotion;
  final VoidCallback? onCompleted;

  /// Announced to screen readers while the animation plays.
  final String? semanticLabel;

  @override
  State<ScannerSuccessAnimation> createState() =>
      _ScannerSuccessAnimationState();
}

class _ScannerSuccessAnimationState extends State<ScannerSuccessAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.config.duration,
    );
    _controller.addStatusListener(_handleStatus);
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _controller.value = 0;
      widget.onCompleted?.call();
    }
  }

  @override
  void didUpdateWidget(covariant ScannerSuccessAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.duration != widget.config.duration) {
      _controller.duration = widget.config.duration;
    }
    if (oldWidget.trigger == widget.trigger || widget.trigger == null) return;
    if (!widget.config.enabled ||
        scannerReducedMotion(context, override: widget.reducedMotion)) {
      widget.onCompleted?.call();
      return;
    }
    _controller
      ..value = 0
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.config.enabled) return const SizedBox.shrink();
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          if (_controller.value == 0) return const SizedBox.shrink();
          return IgnorePointer(
            child: Semantics(
              container: true,
              liveRegion: true,
              label: widget.semanticLabel,
              child: CustomPaint(
                size: Size.infinite,
                painter: ScannerSuccessPainter(
                  config: widget.config,
                  progress: widget.config.curve.transform(_controller.value),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatus)
      ..dispose();
    super.dispose();
  }
}

/// Paints the expanding ring and checkmark of [ScannerSuccessAnimation].
class ScannerSuccessPainter extends CustomPainter {
  const ScannerSuccessPainter({required this.config, required this.progress});

  final ScannerSuccessAnimationConfig config;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress <= 0) return;
    final t = progress.clamp(0.0, 1.0);
    final centre = size.center(Offset.zero);
    // Fade the whole animation out over the last third of its run.
    final fade = t < 0.66 ? 1.0 : 1 - (t - 0.66) / 0.34;

    if (config.dimColor.a > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = config.dimColor.withValues(
            alpha: config.dimColor.a * fade * 0.9,
          ),
      );
    }

    if (config.showRing) {
      final ringColor = config.ringColor ?? config.color;
      final radius = config.size / 2 * (0.6 + 1.4 * t);
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = config.strokeWidth
          ..color = ringColor.withValues(alpha: ringColor.a * (1 - t) * fade),
      );
    }

    if (!config.showCheckmark) return;
    final badge = config.size / 2;
    final pop = Curves.easeOutBack.transform(math.min(1, t / 0.45));
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..scale(pop.clamp(0.0, 1.2))
      ..translate(-centre.dx, -centre.dy)
      ..drawCircle(
        centre,
        badge,
        Paint()..color = config.color.withValues(alpha: config.color.a * fade),
      );

    // Draw the tick progressively over the second half of the animation.
    final tick = ((t - 0.25) / 0.45).clamp(0.0, 1.0);
    if (tick > 0) {
      final a = centre + Offset(-badge * 0.38, badge * 0.02);
      final b = centre + Offset(-badge * 0.1, badge * 0.3);
      final c = centre + Offset(badge * 0.4, -badge * 0.26);
      final path = Path()..moveTo(a.dx, a.dy);
      if (tick <= 0.5) {
        final p = Offset.lerp(a, b, tick / 0.5)!;
        path.lineTo(p.dx, p.dy);
      } else {
        path.lineTo(b.dx, b.dy);
        final p = Offset.lerp(b, c, (tick - 0.5) / 0.5)!;
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = config.strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = _onColor(config.color).withValues(alpha: fade),
      );
    }
    canvas.restore();
  }

  static Color _onColor(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? Colors.white
      : Colors.black;

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant ScannerSuccessPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.config != config;
}

/// Adds a tap-to-focus gesture and an animated focus reticle over [child].
///
/// The reticle is purely visual. [onFocusRequest] is called with the tap
/// position in normalized preview coordinates so the caller can forward it to
/// [FlexibleScannerController.setFocusPoint], which is a no-op on platforms
/// without focus-point support.
class ScannerFocusReticle extends StatefulWidget {
  const ScannerFocusReticle({
    required this.child,
    this.config = const ScannerFocusAnimationConfig(),
    this.onFocusRequest,
    this.reducedMotion,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final ScannerFocusAnimationConfig config;
  final ValueChanged<Offset>? onFocusRequest;
  final bool? reducedMotion;
  final String? semanticLabel;

  @override
  State<ScannerFocusReticle> createState() => _ScannerFocusReticleState();
}

class _ScannerFocusReticleState extends State<ScannerFocusReticle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Offset? _point;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.config.duration,
    );
  }

  @override
  void didUpdateWidget(covariant ScannerFocusReticle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.duration != widget.config.duration) {
      _controller.duration = widget.config.duration;
    }
  }

  void _handleTap(TapUpDetails details, Size size) {
    if (size.isEmpty) return;
    final local = details.localPosition;
    if (widget.config.tapToFocus) {
      widget.onFocusRequest?.call(
        Offset(
          (local.dx / size.width).clamp(0.0, 1.0),
          (local.dy / size.height).clamp(0.0, 1.0),
        ),
      );
    }
    if (scannerReducedMotion(context, override: widget.reducedMotion)) return;
    setState(() => _point = local);
    _controller
      ..value = 0
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.config.enabled) return widget.child;
    return LayoutBuilder(
      builder: (context, constraints) => Semantics(
        // The whole preview is the focus target, so the hint belongs here
        // rather than on any one painted layer.
        container: true,
        hint: widget.config.tapToFocus ? widget.semanticLabel : null,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapUp: (details) => _handleTap(details, constraints.biggest),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              widget.child,
              if (_point case final point?)
                RepaintBoundary(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) =>
                          _controller.value == 0 || _controller.isCompleted
                          ? const SizedBox.shrink()
                          : CustomPaint(
                              size: Size.infinite,
                              painter: ScannerFocusPainter(
                                config: widget.config,
                                point: point,
                                progress: widget.config.curve.transform(
                                  _controller.value,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

/// Paints the reticle drawn by [ScannerFocusReticle].
class ScannerFocusPainter extends CustomPainter {
  const ScannerFocusPainter({
    required this.config,
    required this.point,
    required this.progress,
  });

  final ScannerFocusAnimationConfig config;
  final Offset point;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress <= 0 || progress >= 1) return;
    // Snap in quickly, hold, then fade away.
    final settle = math.min(1, progress / 0.3);
    final fade = progress < 0.6 ? 1.0 : 1 - (progress - 0.6) / 0.4;
    final extent = config.size * (1.35 - 0.35 * settle);
    final rect = Rect.fromCenter(center: point, width: extent, height: extent);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = config.strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = config.color.withValues(alpha: config.color.a * fade);

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      paint,
    );
    if (config.showCorners) {
      final length = extent * 0.18;
      for (final (corner, dx, dy) in <(Offset, double, double)>[
        (rect.topLeft, 1, 1),
        (rect.topRight, -1, 1),
        (rect.bottomRight, -1, -1),
        (rect.bottomLeft, 1, -1),
      ]) {
        canvas
          ..drawLine(corner, corner + Offset(length * dx, 0), paint)
          ..drawLine(corner, corner + Offset(0, length * dy), paint);
      }
    }
    canvas.drawLine(
      point - const Offset(0, 5),
      point + const Offset(0, 5),
      paint,
    );
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant ScannerFocusPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.point != point ||
      oldDelegate.config != config;
}

/// A [ScannerOverlay] that animates between overlay configurations.
///
/// Use it instead of [ScannerOverlay] when the frame geometry, colours, or
/// animation style change at runtime — for instance when switching between a
/// QR frame and a wide barcode frame. Geometry and colours are interpolated;
/// discrete values such as the shape snap at the midpoint of the transition.
class ScannerAnimatedOverlay extends StatefulWidget {
  const ScannerAnimatedOverlay({
    required this.config,
    this.transition = const ScannerTransitionConfig(),
    this.customPathBuilder,
    this.reducedMotion,
    super.key,
  });

  final ScannerOverlayConfig config;
  final ScannerTransitionConfig transition;
  final Path Function(Size size)? customPathBuilder;
  final bool? reducedMotion;

  @override
  State<ScannerAnimatedOverlay> createState() => _ScannerAnimatedOverlayState();
}

class _ScannerAnimatedOverlayState extends State<ScannerAnimatedOverlay> {
  late ScannerOverlayConfig _from = widget.config;
  late ScannerOverlayConfig _to = widget.config;
  ScannerOverlayConfig? _current;
  int _generation = 0;

  @override
  void didUpdateWidget(covariant ScannerAnimatedOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config == widget.config) return;
    final animate =
        widget.transition.enabled &&
        !scannerReducedMotion(context, override: widget.reducedMotion);
    setState(() {
      _from = animate ? _current ?? _to : widget.config;
      _to = widget.config;
      _generation++;
    });
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey<int>(_generation),
    tween: Tween<double>(begin: 0, end: 1),
    duration: _from == _to ? Duration.zero : widget.transition.duration,
    curve: widget.transition.curve,
    builder: (context, t, child) {
      final config = ScannerOverlayConfig.lerp(_from, _to, t);
      _current = config;
      return ScannerOverlay(
        config: config,
        customPathBuilder: widget.customPathBuilder,
        reducedMotion: widget.reducedMotion,
      );
    },
  );
}

/// An animated torch toggle.
///
/// The icon cross-fades and rotates between its on and off states, and a halo
/// pulses while the torch is on. Disabled automatically when the engine reports
/// no torch on the active camera.
class ScannerFlashlightButton extends StatefulWidget {
  const ScannerFlashlightButton({
    required this.enabled,
    required this.isOn,
    required this.onPressed,
    this.color = Colors.white,
    this.glowColor,
    this.iconSize = 28,
    this.size = 48,
    this.padding = const EdgeInsets.all(8),
    this.tooltip,
    this.semanticLabel,
    this.onIcon = Icons.flashlight_on,
    this.offIcon = Icons.flashlight_off,
    this.transition = const ScannerTransitionConfig(),
    this.reducedMotion,
    super.key,
  });

  final bool enabled;
  final bool isOn;
  final VoidCallback onPressed;
  final Color color;

  /// Halo colour while the torch is on. Defaults to [color].
  final Color? glowColor;
  final double iconSize;
  final double size;
  final EdgeInsetsGeometry padding;
  final String? tooltip;
  final String? semanticLabel;
  final IconData onIcon;
  final IconData offIcon;
  final ScannerTransitionConfig transition;
  final bool? reducedMotion;

  @override
  State<ScannerFlashlightButton> createState() =>
      _ScannerFlashlightButtonState();
}

class _ScannerFlashlightButtonState extends State<ScannerFlashlightButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant ScannerFlashlightButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    final reduced = scannerReducedMotion(
      context,
      override: widget.reducedMotion,
    );
    if (widget.isOn && widget.enabled && !reduced) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final glow = widget.glowColor ?? widget.color;
    return Semantics(
      button: true,
      enabled: widget.enabled,
      toggled: widget.isOn,
      label: widget.semanticLabel ?? widget.tooltip,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) => DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: widget.isOn
                  ? <BoxShadow>[
                      BoxShadow(
                        color: glow.withValues(
                          alpha: 0.18 + 0.30 * _pulse.value,
                        ),
                        blurRadius: 12 + 10 * _pulse.value,
                        spreadRadius: 1 + 2 * _pulse.value,
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: child,
          ),
          child: IconButton(
            tooltip: widget.tooltip,
            onPressed: widget.enabled ? widget.onPressed : null,
            padding: widget.padding,
            iconSize: widget.iconSize,
            color: widget.color,
            constraints: BoxConstraints.tightFor(
              width: widget.size,
              height: widget.size,
            ),
            icon: AnimatedSwitcher(
              duration: widget.transition.controlDuration,
              switchInCurve: widget.transition.controlCurve,
              transitionBuilder: (child, animation) => RotationTransition(
                turns: Tween<double>(begin: 0.75, end: 1).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                widget.isOn ? widget.onIcon : widget.offIcon,
                key: ValueKey<bool>(widget.isOn),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }
}

/// The animated panel shown by [showScannerResultSheet].
///
/// Can also be embedded directly, for example inside a persistent panel.
class ScannerResultSheet extends StatelessWidget {
  const ScannerResultSheet({
    required this.child,
    this.config = const ScannerResultSheetConfig(),
    this.accentColor,
    this.title,
    super.key,
  });

  final Widget child;
  final ScannerResultSheetConfig config;
  final Color? accentColor;

  /// Optional heading rendered above [child].
  final Widget? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentColor ?? theme.colorScheme.primary;
    return Material(
      color: config.backgroundColor ?? theme.colorScheme.surface,
      borderRadius: config.borderRadius,
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: config.padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (config.showHandle)
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.4,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              if (config.showSuccessIcon)
                _AnimatedSheetBadge(color: accent, duration: config.duration),
              if (title != null) ...<Widget>[
                DefaultTextStyle.merge(
                  style: theme.textTheme.titleMedium,
                  child: title!,
                ),
                const SizedBox(height: 8),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedSheetBadge extends StatelessWidget {
  const _AnimatedSheetBadge({required this.color, required this.duration});

  final Color color;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final reduced = scannerReducedMotion(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: reduced ? 1 : 0, end: 1),
        duration: reduced ? Duration.zero : duration,
        curve: Curves.easeOutBack,
        builder: (context, t, child) => Transform.scale(
          scale: 0.6 + 0.4 * t.clamp(0.0, 1.2),
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        ),
        child: Center(
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, color: color, size: 26),
          ),
        ),
      ),
    );
  }
}

/// Show an animated scanner result sheet.
///
/// Wraps [showModalBottomSheet] with the package's own motion configuration so
/// that a result slides in with the same timing as the rest of the scanner UI.
/// Returns when the sheet is dismissed.
Future<T?> showScannerResultSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  ScannerResultSheetConfig config = const ScannerResultSheetConfig(),
  Color? accentColor,
  Widget? title,
  bool useRootNavigator = false,
  String? barrierLabel,
}) {
  final reduced = scannerReducedMotion(context);
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    isDismissible: config.isDismissible,
    enableDrag: config.isDismissible,
    barrierColor: config.barrierColor,
    barrierLabel: barrierLabel,
    backgroundColor: Colors.transparent,
    elevation: 0,
    sheetAnimationStyle: AnimationStyle(
      duration: reduced ? Duration.zero : config.duration,
      curve: config.curve,
      reverseDuration: reduced ? Duration.zero : config.duration * 0.75,
    ),
    builder: (context) => ScannerResultSheet(
      config: config,
      accentColor: accentColor,
      title: title,
      child: builder(context),
    ),
  );
}

/// Alias for [ScannerAnimatedOverlay].
///
/// The overlay was named before the glass components landed; this spelling
/// matches the `Animated…` prefix the other animated widgets use.
typedef AnimatedScannerOverlay = ScannerAnimatedOverlay;
