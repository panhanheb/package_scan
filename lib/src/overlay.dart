import 'package:material_ui/material_ui.dart';

/// Shape used for the visible scanner opening.
enum ScannerOverlayShape { square, rectangle, circle, roundedRectangle, custom }

/// Draw a complete frame or only its corner marks.
enum ScannerOverlayBorderStyle { full, corners }

/// Scanner animation type.
enum ScannerAnimationStyle {
  none,
  verticalLaser,
  horizontalLaser,
  pulse,
  border,
  success,
  error,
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
  }) : assert(width > 0),
       assert(height > 0),
       assert(borderWidth >= 0),
       assert(cornerRadius >= 0),
       assert(cornerLength >= 0),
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
  }) : assert(thickness >= 0);

  final bool enabled;
  final ScannerAnimationStyle style;
  final Duration duration;
  final Curve curve;
  final Color color;
  final double thickness;

  ScannerAnimationConfig copyWith({
    bool? enabled,
    ScannerAnimationStyle? style,
    Duration? duration,
    Curve? curve,
    Color? color,
    double? thickness,
  }) => ScannerAnimationConfig(
    enabled: enabled ?? this.enabled,
    style: style ?? this.style,
    duration: duration ?? this.duration,
    curve: curve ?? this.curve,
    color: color ?? this.color,
    thickness: thickness ?? this.thickness,
  );
}

/// Paints a dimmed preview with a transparent scan opening and a frame.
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
    }
    _updateAnimation();
  }

  void _updateAnimation() {
    final reducedMotion =
        widget.reducedMotion ?? MediaQuery.disableAnimationsOf(context);
    final animation = widget.config.animation;
    if (widget.config.enabled && animation.enabled && !reducedMotion) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => CustomPaint(
      painter: ScannerOverlayPainter(
        config: widget.config,
        progress: widget.config.animation.curve.transform(_controller.value),
        customPathBuilder: widget.customPathBuilder,
      ),
      size: Size.infinite,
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
  });

  final ScannerOverlayConfig config;
  final double progress;
  final Path Function(Size size)? customPathBuilder;

  @override
  void paint(Canvas canvas, Size size) {
    if (!config.enabled || size.isEmpty) return;

    final scanRect = _scanRect(size);
    final opening = _openingPath(size, scanRect);
    final dimPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addPath(opening, Offset.zero);
    canvas.drawPath(
      dimPath,
      Paint()..color = config.backgroundColor.withValues(alpha: config.opacity),
    );

    final borderPaint = Paint()
      ..color = config.borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = config.borderWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    _drawBorder(canvas, scanRect, opening, borderPaint);
    _drawAnimation(canvas, scanRect, borderPaint);
  }

  Rect _scanRect(Size size) {
    var width = config.width.clamp(0.0, size.width);
    var height = config.height.clamp(0.0, size.height);
    if (config.shape == ScannerOverlayShape.square ||
        config.shape == ScannerOverlayShape.circle) {
      width = height = width < height ? width : height;
    }
    final alignment = config.alignment.resolve(TextDirection.ltr);
    final dx = (size.width - width) / 2 * alignment.x;
    final dy = (size.height - height) / 2 * alignment.y;
    return Rect.fromLTWH(
      (size.width - width) / 2 + dx,
      (size.height - height) / 2 + dy,
      width,
      height,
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

  void _drawBorder(Canvas canvas, Rect rect, Path opening, Paint paint) {
    if (config.borderStyle == ScannerOverlayBorderStyle.full ||
        config.shape == ScannerOverlayShape.circle ||
        config.shape == ScannerOverlayShape.custom) {
      canvas.drawPath(opening, paint);
      return;
    }
    final length = config.cornerLength.clamp(0.0, rect.shortestSide / 2);
    final paths = <Path>[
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
    for (final path in paths) {
      canvas.drawPath(path, paint);
    }
  }

  void _drawAnimation(Canvas canvas, Rect rect, Paint borderPaint) {
    final animation = config.animation;
    if (!animation.enabled || animation.style == ScannerAnimationStyle.none) {
      return;
    }
    final paint = Paint()
      ..color = animation.color
      ..strokeWidth = animation.thickness
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final t = progress.clamp(0.0, 1.0);
    switch (animation.style) {
      case ScannerAnimationStyle.verticalLaser:
        final y = rect.top + rect.height * t;
        canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), paint);
      case ScannerAnimationStyle.horizontalLaser:
        final x = rect.left + rect.width * t;
        canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), paint);
      case ScannerAnimationStyle.pulse:
        final inset = (1 - t) * 10;
        canvas.drawRect(rect.deflate(inset), paint);
      case ScannerAnimationStyle.border:
      case ScannerAnimationStyle.success:
      case ScannerAnimationStyle.error:
        paint.color = animation.color.withValues(alpha: 0.4 + 0.6 * t);
        canvas.drawPath(
          _openingPath(rect.size, Offset.zero & rect.size).shift(rect.topLeft),
          paint,
        );
      case ScannerAnimationStyle.none:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) =>
      oldDelegate.config != config ||
      oldDelegate.progress != progress ||
      oldDelegate.customPathBuilder != customPathBuilder;
}
