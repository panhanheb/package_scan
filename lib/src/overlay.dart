import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Shape used for the visible scanner opening.
enum ScannerOverlayShape { square, rectangle, circle, roundedRectangle, custom }

/// Draw a complete frame or only its corner marks.
enum ScannerOverlayBorderStyle { full, corners }

/// Travel direction for laser and gradient sweep animations.
enum ScannerLaserDirection {
  topToBottom,
  bottomToTop,
  leftToRight,
  rightToLeft,
}

/// Scanner animation type.
///
/// Styles added after `0.1.1` are appended to the end of this enum so that
/// existing ordinal-free usage keeps working. Code that switches over this
/// enum should include a default branch.
enum ScannerAnimationStyle {
  none,
  verticalLaser,
  horizontalLaser,
  pulse,
  border,
  success,
  error,

  /// A soft gradient band that sweeps across the scan window.
  gradientSweep,

  /// Two laser lines travelling in opposite directions.
  dualLaser,

  /// Corner marks that pulse and glow in place.
  cornerPulse,

  /// The whole frame breathes between a dim and a bright state.
  breathing,
}

/// Immutable visual settings for the scanner opening.
@immutable
class ScannerOverlayConfig {
  const ScannerOverlayConfig({
    this.enabled = true,
    this.width = 280,
    this.height = 220,
    this.alignment = Alignment.center,
    this.shape = ScannerOverlayShape.roundedRectangle,
    this.borderStyle = ScannerOverlayBorderStyle.corners,
    this.borderColor = Colors.white,
    this.borderWidth = 3,
    this.cornerRadius = 16,
    this.cornerLength = 28,
    this.backgroundColor = const Color(0x99000000),
    this.opacity = 0.6,
    this.animation = const ScannerAnimationConfig(),
    this.borderGradient,
    this.frameGlowColor,
    this.frameGlowRadius = 0,
    this.dashLength = 0,
    this.dashGap = 6,
    this.roundedCorners = false,
  }) : assert(width > 0),
       assert(height > 0),
       assert(borderWidth >= 0),
       assert(cornerRadius >= 0),
       assert(cornerLength >= 0),
       assert(frameGlowRadius >= 0),
       assert(dashLength >= 0),
       assert(dashGap >= 0),
       assert(opacity >= 0 && opacity <= 1);

  final bool enabled;
  final double width;
  final double height;
  final AlignmentGeometry alignment;
  final ScannerOverlayShape shape;
  final ScannerOverlayBorderStyle borderStyle;
  final Color borderColor;
  final double borderWidth;
  final double cornerRadius;
  final double cornerLength;
  final Color backgroundColor;
  final double opacity;
  final ScannerAnimationConfig animation;

  /// Optional gradient painted along the frame instead of [borderColor].
  final List<Color>? borderGradient;

  /// Outer glow colour for the frame. Defaults to [borderColor] when null and
  /// [frameGlowRadius] is greater than zero.
  final Color? frameGlowColor;

  /// Blur sigma of the frame glow. Zero disables the glow.
  final double frameGlowRadius;

  /// Length of each dash along the frame. Zero draws an unbroken line.
  ///
  /// Applies to the corner marks and to the full border alike.
  final double dashLength;

  /// Gap between dashes. Ignored while [dashLength] is zero.
  final double dashGap;

  /// Bends the corner marks along [cornerRadius] instead of drawing them
  /// square. Applies to [ScannerOverlayShape.roundedRectangle] only.
  final bool roundedCorners;

  ScannerOverlayConfig copyWith({
    bool? enabled,
    double? width,
    double? height,
    AlignmentGeometry? alignment,
    ScannerOverlayShape? shape,
    ScannerOverlayBorderStyle? borderStyle,
    Color? borderColor,
    double? borderWidth,
    double? cornerRadius,
    double? cornerLength,
    Color? backgroundColor,
    double? opacity,
    ScannerAnimationConfig? animation,
    List<Color>? borderGradient,
    Color? frameGlowColor,
    double? frameGlowRadius,
    double? dashLength,
    double? dashGap,
    bool? roundedCorners,
    bool clearBorderGradient = false,
    bool clearFrameGlowColor = false,
  }) => ScannerOverlayConfig(
    enabled: enabled ?? this.enabled,
    width: width ?? this.width,
    height: height ?? this.height,
    alignment: alignment ?? this.alignment,
    shape: shape ?? this.shape,
    borderStyle: borderStyle ?? this.borderStyle,
    borderColor: borderColor ?? this.borderColor,
    borderWidth: borderWidth ?? this.borderWidth,
    cornerRadius: cornerRadius ?? this.cornerRadius,
    cornerLength: cornerLength ?? this.cornerLength,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    opacity: opacity ?? this.opacity,
    animation: animation ?? this.animation,
    borderGradient: clearBorderGradient
        ? null
        : borderGradient ?? this.borderGradient,
    frameGlowColor: clearFrameGlowColor
        ? null
        : frameGlowColor ?? this.frameGlowColor,
    frameGlowRadius: frameGlowRadius ?? this.frameGlowRadius,
    dashLength: dashLength ?? this.dashLength,
    dashGap: dashGap ?? this.dashGap,
    roundedCorners: roundedCorners ?? this.roundedCorners,
  );

  /// Interpolate two overlay configurations.
  ///
  /// Discrete values such as [shape] and [borderStyle] snap at the midpoint,
  /// which keeps scanner mode transitions readable instead of morphing through
  /// invalid intermediate shapes.
  static ScannerOverlayConfig lerp(
    ScannerOverlayConfig a,
    ScannerOverlayConfig b,
    double t,
  ) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    final past = t < 0.5;
    return ScannerOverlayConfig(
      enabled: past ? a.enabled : b.enabled,
      width: ui.lerpDouble(a.width, b.width, t)!,
      height: ui.lerpDouble(a.height, b.height, t)!,
      alignment: AlignmentGeometry.lerp(a.alignment, b.alignment, t)!,
      shape: past ? a.shape : b.shape,
      borderStyle: past ? a.borderStyle : b.borderStyle,
      borderColor: Color.lerp(a.borderColor, b.borderColor, t)!,
      borderWidth: ui.lerpDouble(a.borderWidth, b.borderWidth, t)!,
      cornerRadius: ui.lerpDouble(a.cornerRadius, b.cornerRadius, t)!,
      cornerLength: ui.lerpDouble(a.cornerLength, b.cornerLength, t)!,
      backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t)!,
      opacity: ui.lerpDouble(a.opacity, b.opacity, t)!.clamp(0.0, 1.0),
      animation: ScannerAnimationConfig.lerp(a.animation, b.animation, t),
      borderGradient: past ? a.borderGradient : b.borderGradient,
      frameGlowColor: Color.lerp(
        a.frameGlowColor ?? a.borderColor.withValues(alpha: 0),
        b.frameGlowColor ?? b.borderColor.withValues(alpha: 0),
        t,
      ),
      frameGlowRadius: ui.lerpDouble(a.frameGlowRadius, b.frameGlowRadius, t)!,
      dashLength: ui.lerpDouble(a.dashLength, b.dashLength, t)!,
      dashGap: ui.lerpDouble(a.dashGap, b.dashGap, t)!,
      roundedCorners: past ? a.roundedCorners : b.roundedCorners,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerOverlayConfig &&
          other.enabled == enabled &&
          other.width == width &&
          other.height == height &&
          other.alignment == alignment &&
          other.shape == shape &&
          other.borderStyle == borderStyle &&
          other.borderColor == borderColor &&
          other.borderWidth == borderWidth &&
          other.cornerRadius == cornerRadius &&
          other.cornerLength == cornerLength &&
          other.backgroundColor == backgroundColor &&
          other.opacity == opacity &&
          other.animation == animation &&
          listEquals(other.borderGradient, borderGradient) &&
          other.frameGlowColor == frameGlowColor &&
          other.frameGlowRadius == frameGlowRadius &&
          other.dashLength == dashLength &&
          other.dashGap == dashGap &&
          other.roundedCorners == roundedCorners;

  @override
  int get hashCode => Object.hash(
    enabled,
    width,
    height,
    alignment,
    shape,
    borderStyle,
    borderColor,
    borderWidth,
    cornerRadius,
    cornerLength,
    backgroundColor,
    opacity,
    animation,
    borderGradient == null ? null : Object.hashAll(borderGradient!),
    frameGlowColor,
    frameGlowRadius,
    dashLength,
    dashGap,
    roundedCorners,
  );
}

/// Animation behavior for the default overlay.
@immutable
class ScannerAnimationConfig {
  const ScannerAnimationConfig({
    this.enabled = false,
    this.style = ScannerAnimationStyle.none,
    this.duration = const Duration(milliseconds: 1600),
    this.curve = Curves.easeInOut,
    this.color = Colors.redAccent,
    this.thickness = 2,
    this.direction = ScannerLaserDirection.topToBottom,
    this.bounce = true,
    this.gradientColors,
    this.glowRadius = 0,
    this.sweepExtent = 56,
    this.trailExtent = 0,
  }) : assert(thickness >= 0),
       assert(glowRadius >= 0),
       assert(sweepExtent >= 0),
       assert(trailExtent >= 0);

  final bool enabled;
  final ScannerAnimationStyle style;
  final Duration duration;
  final Curve curve;
  final Color color;
  final double thickness;

  /// Travel direction for laser and gradient sweep styles.
  final ScannerLaserDirection direction;

  /// Reverse at each end of the cycle instead of restarting from the beginning.
  final bool bounce;

  /// Colours of the gradient band for [ScannerAnimationStyle.gradientSweep].
  /// Defaults to a transparent-to-[color]-to-transparent ramp when null.
  final List<Color>? gradientColors;

  /// Blur sigma for the laser glow. Zero disables the glow pass.
  final double glowRadius;

  /// Thickness of the gradient band, in logical pixels.
  final double sweepExtent;

  /// Length of the fading trail drawn behind a laser line.
  final double trailExtent;

  ScannerAnimationConfig copyWith({
    bool? enabled,
    ScannerAnimationStyle? style,
    Duration? duration,
    Curve? curve,
    Color? color,
    double? thickness,
    ScannerLaserDirection? direction,
    bool? bounce,
    List<Color>? gradientColors,
    double? glowRadius,
    double? sweepExtent,
    double? trailExtent,
    bool clearGradientColors = false,
  }) => ScannerAnimationConfig(
    enabled: enabled ?? this.enabled,
    style: style ?? this.style,
    duration: duration ?? this.duration,
    curve: curve ?? this.curve,
    color: color ?? this.color,
    thickness: thickness ?? this.thickness,
    direction: direction ?? this.direction,
    bounce: bounce ?? this.bounce,
    gradientColors: clearGradientColors
        ? null
        : gradientColors ?? this.gradientColors,
    glowRadius: glowRadius ?? this.glowRadius,
    sweepExtent: sweepExtent ?? this.sweepExtent,
    trailExtent: trailExtent ?? this.trailExtent,
  );

  /// Interpolate two animation configurations. Discrete values snap at the
  /// midpoint so a transition never renders a meaningless hybrid style.
  static ScannerAnimationConfig lerp(
    ScannerAnimationConfig a,
    ScannerAnimationConfig b,
    double t,
  ) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    final past = t < 0.5;
    return ScannerAnimationConfig(
      enabled: a.enabled || b.enabled,
      style: past ? a.style : b.style,
      duration: past ? a.duration : b.duration,
      curve: past ? a.curve : b.curve,
      color: Color.lerp(a.color, b.color, t)!,
      thickness: ui.lerpDouble(a.thickness, b.thickness, t)!,
      direction: past ? a.direction : b.direction,
      bounce: past ? a.bounce : b.bounce,
      gradientColors: past ? a.gradientColors : b.gradientColors,
      glowRadius: ui.lerpDouble(a.glowRadius, b.glowRadius, t)!,
      sweepExtent: ui.lerpDouble(a.sweepExtent, b.sweepExtent, t)!,
      trailExtent: ui.lerpDouble(a.trailExtent, b.trailExtent, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannerAnimationConfig &&
          other.enabled == enabled &&
          other.style == style &&
          other.duration == duration &&
          other.curve == curve &&
          other.color == color &&
          other.thickness == thickness &&
          other.direction == direction &&
          other.bounce == bounce &&
          listEquals(other.gradientColors, gradientColors) &&
          other.glowRadius == glowRadius &&
          other.sweepExtent == sweepExtent &&
          other.trailExtent == trailExtent;

  @override
  int get hashCode => Object.hash(
    enabled,
    style,
    duration,
    curve,
    color,
    thickness,
    direction,
    bounce,
    gradientColors == null ? null : Object.hashAll(gradientColors!),
    glowRadius,
    sweepExtent,
    trailExtent,
  );
}

/// Paints a dimmed preview with a transparent scan opening and a frame.
///
/// The painter is isolated in a [RepaintBoundary] so that a running animation
/// repaints only the overlay layer and never the camera preview beneath it.
class ScannerOverlay extends StatefulWidget {
  const ScannerOverlay({
    required this.config,
    this.customPathBuilder,
    this.reducedMotion,
    super.key,
  });

  final ScannerOverlayConfig config;

  /// Return a cutout path in the overlay's local coordinate space.
  final Path Function(Size size)? customPathBuilder;

  /// Override reduced-motion detection. By default MediaQuery is respected.
  final bool? reducedMotion;

  @override
  State<ScannerOverlay> createState() => _ScannerOverlayState();
}

class _ScannerOverlayState extends State<ScannerOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.config.animation.duration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimation();
  }

  @override
  void didUpdateWidget(covariant ScannerOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.animation.duration !=
        widget.config.animation.duration) {
      _controller.duration = widget.config.animation.duration;
      if (_controller.isAnimating) {
        _controller
          ..stop()
          ..value = 0;
      }
    }
    _updateAnimation();
  }

  void _updateAnimation() {
    final reducedMotion =
        widget.reducedMotion ?? MediaQuery.disableAnimationsOf(context);
    final animation = widget.config.animation;
    final shouldRun =
        widget.config.enabled &&
        animation.enabled &&
        animation.style != ScannerAnimationStyle.none &&
        !reducedMotion;
    if (shouldRun) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: animation.bounce);
      }
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => CustomPaint(
        painter: ScannerOverlayPainter(
          config: widget.config,
          progress: widget.config.animation.curve.transform(_controller.value),
          customPathBuilder: widget.customPathBuilder,
          textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
        ),
        size: Size.infinite,
      ),
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

/// Custom painter for [ScannerOverlay]. Can also be used directly in a custom UI.
class ScannerOverlayPainter extends CustomPainter {
  const ScannerOverlayPainter({
    required this.config,
    this.progress = 0,
    this.customPathBuilder,
    this.textDirection = TextDirection.ltr,
  });

  final ScannerOverlayConfig config;
  final double progress;
  final Path Function(Size size)? customPathBuilder;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (!config.enabled || size.isEmpty) return;

    final scanRect = scanRectFor(config, size, textDirection: textDirection);
    final opening = _openingPath(size, scanRect);
    final dimPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addPath(opening, Offset.zero);
    canvas.drawPath(
      dimPath,
      Paint()..color = config.backgroundColor.withValues(alpha: config.opacity),
    );

    _drawFrameGlow(canvas, scanRect, opening);
    _drawBorder(canvas, scanRect, opening);
    if (config.animation.enabled &&
        config.animation.style != ScannerAnimationStyle.none) {
      canvas
        ..save()
        ..clipPath(opening);
      _drawAnimation(canvas, scanRect);
      canvas.restore();
    }
  }

  /// Resolve the scan opening rectangle for [config] inside [size].
  ///
  /// Exposed so a custom UI can align its own decorations, or a scan window,
  /// with the rectangle the default overlay paints.
  static Rect scanRectFor(
    ScannerOverlayConfig config,
    Size size, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    var width = config.width.clamp(0.0, size.width);
    var height = config.height.clamp(0.0, size.height);
    if (config.shape == ScannerOverlayShape.square ||
        config.shape == ScannerOverlayShape.circle) {
      width = height = width < height ? width : height;
    }
    final alignment = config.alignment.resolve(textDirection);
    final dx = (size.width - width) / 2 * alignment.x;
    final dy = (size.height - height) / 2 * alignment.y;
    return Rect.fromLTWH(
      (size.width - width) / 2 + dx,
      (size.height - height) / 2 + dy,
      width,
      height,
    );
  }

  Paint _strokePaint(Rect rect, {double alpha = 1, double? width}) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width ?? config.borderWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final gradient = config.borderGradient;
    if (gradient != null && gradient.length >= 2) {
      paint.shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, <Color>[
        for (final color in gradient) color.withValues(alpha: color.a * alpha),
      ]);
    } else {
      paint.color = config.borderColor.withValues(
        alpha: config.borderColor.a * alpha,
      );
    }
    return paint;
  }

  void _drawFrameGlow(Canvas canvas, Rect rect, Path opening) {
    if (config.frameGlowRadius <= 0) return;
    final color = config.frameGlowColor ?? config.borderColor;
    canvas.drawPath(
      opening,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = config.borderWidth
        ..color = color
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          config.frameGlowRadius,
        ),
    );
  }

  Path _openingPath(Size size, Rect rect) {
    if (config.shape == ScannerOverlayShape.custom &&
        customPathBuilder != null) {
      return customPathBuilder!(size);
    }
    return switch (config.shape) {
      ScannerOverlayShape.circle => Path()..addOval(rect),
      ScannerOverlayShape.roundedRectangle =>
        Path()..addRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(config.cornerRadius)),
        ),
      ScannerOverlayShape.custom ||
      ScannerOverlayShape.rectangle ||
      ScannerOverlayShape.square => Path()..addRect(rect),
    };
  }

  void _drawBorder(Canvas canvas, Rect rect, Path opening) {
    if (config.borderWidth <= 0) return;
    var alpha = 1.0;
    var scale = 1.0;
    final animation = config.animation;
    if (animation.enabled) {
      if (animation.style == ScannerAnimationStyle.breathing) {
        alpha = 0.45 + 0.55 * progress;
        scale = 1 + 0.015 * progress;
      } else if (animation.style == ScannerAnimationStyle.cornerPulse) {
        alpha = 0.55 + 0.45 * progress;
      }
    }
    final paint = _strokePaint(rect, alpha: alpha);
    if (config.borderStyle == ScannerOverlayBorderStyle.full ||
        config.shape == ScannerOverlayShape.circle ||
        config.shape == ScannerOverlayShape.custom) {
      if (scale == 1) {
        canvas.drawPath(_dashed(opening), paint);
        return;
      }
      canvas
        ..save()
        ..translate(rect.center.dx, rect.center.dy)
        ..scale(scale)
        ..translate(-rect.center.dx, -rect.center.dy)
        ..drawPath(_dashed(opening), paint)
        ..restore();
      return;
    }
    var length = config.cornerLength.clamp(0.0, rect.shortestSide / 2);
    if (animation.enabled &&
        animation.style == ScannerAnimationStyle.cornerPulse) {
      length = (length * (0.82 + 0.18 * progress)).clamp(
        0.0,
        rect.shortestSide / 2,
      );
    }
    for (final path in _cornerPaths(rect, length)) {
      canvas.drawPath(_dashed(path), paint);
    }
  }

  /// Breaks [source] into dashes when [ScannerOverlayConfig.dashLength] is set.
  ///
  /// Returns the path untouched otherwise, so the common solid case does not
  /// pay for path metrics on every frame.
  Path _dashed(Path source) {
    final double dash = config.dashLength;
    if (dash <= 0) return source;
    final double gap = config.dashGap;
    final Path result = Path();
    for (final ui.PathMetric metric in source.computeMetrics()) {
      double start = 0;
      while (start < metric.length) {
        final double end = math.min(start + dash, metric.length);
        result.addPath(metric.extractPath(start, end), Offset.zero);
        // A zero gap would never advance past the dash, so step by a dash.
        start = end + (gap > 0 ? gap : dash);
      }
    }
    return result;
  }

  List<Path> _cornerPaths(Rect rect, double length) {
    if (!config.roundedCorners ||
        config.shape != ScannerOverlayShape.roundedRectangle) {
      return _squareCornerPaths(rect, length);
    }
    final double r = math.min(config.cornerRadius, length);
    final Radius radius = Radius.circular(r);
    return <Path>[
      Path()
        ..moveTo(rect.left, rect.top + length)
        ..lineTo(rect.left, rect.top + r)
        ..arcToPoint(Offset(rect.left + r, rect.top), radius: radius)
        ..lineTo(rect.left + length, rect.top),
      Path()
        ..moveTo(rect.right - length, rect.top)
        ..lineTo(rect.right - r, rect.top)
        ..arcToPoint(Offset(rect.right, rect.top + r), radius: radius)
        ..lineTo(rect.right, rect.top + length),
      Path()
        ..moveTo(rect.right, rect.bottom - length)
        ..lineTo(rect.right, rect.bottom - r)
        ..arcToPoint(Offset(rect.right - r, rect.bottom), radius: radius)
        ..lineTo(rect.right - length, rect.bottom),
      Path()
        ..moveTo(rect.left + length, rect.bottom)
        ..lineTo(rect.left + r, rect.bottom)
        ..arcToPoint(Offset(rect.left, rect.bottom - r), radius: radius)
        ..lineTo(rect.left, rect.bottom - length),
    ];
  }

  List<Path> _squareCornerPaths(Rect rect, double length) => <Path>[
    Path()
      ..moveTo(rect.left, rect.top + length)
      ..lineTo(rect.left, rect.top)
      ..lineTo(rect.left + length, rect.top),
    Path()
      ..moveTo(rect.right - length, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.top + length),
    Path()
      ..moveTo(rect.right, rect.bottom - length)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.right - length, rect.bottom),
    Path()
      ..moveTo(rect.left + length, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.bottom - length),
  ];

  void _drawAnimation(Canvas canvas, Rect rect) {
    final animation = config.animation;
    final t = progress.clamp(0.0, 1.0);
    switch (animation.style) {
      case ScannerAnimationStyle.verticalLaser:
        _drawLaser(canvas, rect, t, ScannerLaserDirection.topToBottom);
      case ScannerAnimationStyle.horizontalLaser:
        _drawLaser(canvas, rect, t, ScannerLaserDirection.leftToRight);
      case ScannerAnimationStyle.dualLaser:
        _drawLaser(canvas, rect, t, animation.direction);
        _drawLaser(canvas, rect, 1 - t, animation.direction);
      case ScannerAnimationStyle.gradientSweep:
        _drawGradientSweep(canvas, rect, t);
      case ScannerAnimationStyle.pulse:
        final inset = (1 - t) * 10;
        canvas.drawRect(rect.deflate(inset), _animationPaint());
      case ScannerAnimationStyle.cornerPulse:
        _drawCornerGlow(canvas, rect, t);
      case ScannerAnimationStyle.border:
      case ScannerAnimationStyle.success:
      case ScannerAnimationStyle.error:
        final paint = _animationPaint()
          ..color = animation.color.withValues(alpha: 0.4 + 0.6 * t);
        canvas.drawPath(
          _openingPath(rect.size, Offset.zero & rect.size).shift(rect.topLeft),
          paint,
        );
      case ScannerAnimationStyle.breathing:
      case ScannerAnimationStyle.none:
        break;
    }
  }

  Paint _animationPaint() => Paint()
    ..color = config.animation.color
    ..strokeWidth = config.animation.thickness
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  /// Position along the travel axis for [direction] at progress [t].
  static double _axisPosition(
    Rect rect,
    double t,
    ScannerLaserDirection direction,
  ) => switch (direction) {
    ScannerLaserDirection.topToBottom => rect.top + rect.height * t,
    ScannerLaserDirection.bottomToTop => rect.bottom - rect.height * t,
    ScannerLaserDirection.leftToRight => rect.left + rect.width * t,
    ScannerLaserDirection.rightToLeft => rect.right - rect.width * t,
  };

  static bool _isVertical(ScannerLaserDirection direction) =>
      direction == ScannerLaserDirection.topToBottom ||
      direction == ScannerLaserDirection.bottomToTop;

  void _drawLaser(
    Canvas canvas,
    Rect rect,
    double t,
    ScannerLaserDirection direction,
  ) {
    final animation = config.animation;
    final vertical = _isVertical(direction);
    final position = _axisPosition(rect, t, direction);
    final start = vertical
        ? Offset(rect.left, position)
        : Offset(position, rect.top);
    final end = vertical
        ? Offset(rect.right, position)
        : Offset(position, rect.bottom);

    if (animation.trailExtent > 0) {
      _drawTrail(canvas, rect, position, direction);
    }
    if (animation.glowRadius > 0) {
      canvas.drawLine(
        start,
        end,
        _animationPaint()
          ..strokeWidth = animation.thickness * 2.2
          ..color = animation.color.withValues(alpha: animation.color.a * 0.6)
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            animation.glowRadius,
          ),
      );
    }
    canvas.drawLine(start, end, _animationPaint());
  }

  void _drawTrail(
    Canvas canvas,
    Rect rect,
    double position,
    ScannerLaserDirection direction,
  ) {
    final animation = config.animation;
    final extent = animation.trailExtent;
    final vertical = _isVertical(direction);
    final forward =
        direction == ScannerLaserDirection.topToBottom ||
        direction == ScannerLaserDirection.leftToRight;
    final from = forward ? position - extent : position;
    final band = vertical
        ? Rect.fromLTWH(rect.left, from, rect.width, extent)
        : Rect.fromLTWH(from, rect.top, extent, rect.height);
    final tail = animation.color.withValues(alpha: 0);
    final head = animation.color.withValues(alpha: animation.color.a * 0.45);
    canvas.drawRect(
      band.intersect(rect),
      Paint()
        ..shader = ui.Gradient.linear(
          vertical ? band.topCenter : band.centerLeft,
          vertical ? band.bottomCenter : band.centerRight,
          forward ? <Color>[tail, head] : <Color>[head, tail],
        ),
    );
  }

  void _drawGradientSweep(Canvas canvas, Rect rect, double t) {
    final animation = config.animation;
    final vertical = _isVertical(animation.direction);
    final extent = math.min(
      animation.sweepExtent,
      vertical ? rect.height : rect.width,
    );
    if (extent <= 0) return;
    final center = _axisPosition(rect, t, animation.direction);
    final band = vertical
        ? Rect.fromLTWH(rect.left, center - extent / 2, rect.width, extent)
        : Rect.fromLTWH(center - extent / 2, rect.top, extent, rect.height);
    final colors =
        animation.gradientColors ??
        <Color>[
          animation.color.withValues(alpha: 0),
          animation.color.withValues(alpha: animation.color.a * 0.55),
          animation.color.withValues(alpha: 0),
        ];
    canvas.drawRect(
      band,
      Paint()
        ..shader = ui.Gradient.linear(
          vertical ? band.topCenter : band.centerLeft,
          vertical ? band.bottomCenter : band.centerRight,
          colors,
          colors.length == 1
              ? null
              : <double>[
                  for (var i = 0; i < colors.length; i++)
                    i / (colors.length - 1),
                ],
        ),
    );
  }

  void _drawCornerGlow(Canvas canvas, Rect rect, double t) {
    final animation = config.animation;
    final length = config.cornerLength.clamp(0.0, rect.shortestSide / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = animation.thickness + config.borderWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = animation.color.withValues(
        alpha: animation.color.a * (0.2 + 0.8 * t),
      )
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        animation.glowRadius > 0 ? animation.glowRadius : 4,
      );
    for (final path in _cornerPaths(rect, length)) {
      canvas.drawPath(_dashed(path), paint);
    }
  }

  /// The overlay is decoration: it must never swallow taps aimed at the
  /// camera preview, such as a tap-to-focus gesture.
  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) =>
      oldDelegate.config != config ||
      oldDelegate.progress != progress ||
      oldDelegate.textDirection != textDirection ||
      oldDelegate.customPathBuilder != customPathBuilder;
}
