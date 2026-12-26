import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'animation.dart';

/// Which palette a [GlassTheme] resolves to.
enum GlassBrightness {
  /// Pale tint and dark text, for glass over bright content.
  light,

  /// Dark tint and light text, for glass over dark content such as a camera.
  dark,

  /// Follow the ambient [Theme] brightness.
  system,
}

/// Resolved colours for one glass surface.
///
/// Produced by [GlassTheme.resolve]; useful when drawing a custom surface that
/// has to match the package's glass widgets.
@immutable
class GlassColors {
  const GlassColors({
    required this.tint,
    required this.foreground,
    required this.borderColors,
    required this.shadowColor,
  });

  /// Fill painted over the blurred backdrop.
  final Color tint;

  /// Icon and text colour that reads against [tint].
  final Color foreground;

  /// Stops of the hairline gradient border, from top-left to bottom-right.
  final List<Color> borderColors;
  final Color shadowColor;
}

/// Appearance of the Liquid Glass surfaces: translucency, blur, border, shadow.
///
/// Glass is opt-in. [ScannerThemeData.glass] is null by default, which leaves
/// the scanner rendering exactly as it did before this type existed. Set it to
/// turn the packaged chrome into glass:
///
/// ```dart
/// FlexibleScanner(
///   theme: const ScannerThemeData(glass: GlassTheme()),
/// )
/// ```
@immutable
class GlassTheme {
  const GlassTheme({
    this.blur = 18,
    this.opacity = 0.18,
    this.tint,
    this.foregroundColor,
    this.borderRadius = 24,
    this.borderWidth = 1,
    this.borderGradient,
    this.elevation = 18,
    this.shadowColor,
    this.brightness = GlassBrightness.dark,
    this.haptics = true,
    this.pressScale = 0.94,
    this.pressDuration = const Duration(milliseconds: 160),
    this.pressCurve = Curves.easeOutBack,
  }) : assert(blur >= 0, 'blur cannot be negative'),
       assert(opacity >= 0 && opacity <= 1, 'opacity must be between 0 and 1'),
       assert(
         pressScale > 0 && pressScale <= 1,
         'pressScale must be between 0 and 1',
       );

  /// Frosted surface over dark content. The default for scanner chrome.
  const GlassTheme.dark()
    : this(brightness: GlassBrightness.dark, opacity: 0.18, blur: 18);

  /// Frosted surface over bright content.
  const GlassTheme.light()
    : this(brightness: GlassBrightness.light, opacity: 0.42, blur: 22);

  /// Cheap preset: no backdrop blur, slightly more opaque to compensate.
  ///
  /// Use on low-end devices or where many glass surfaces overlap, since each
  /// [BackdropFilter] forces the layer beneath it to be rasterized.
  const GlassTheme.performance() : this(blur: 0, opacity: 0.34, elevation: 8);

  /// Backdrop blur sigma. Zero skips the [BackdropFilter] entirely.
  final double blur;

  /// Opacity of the tint painted over the blurred backdrop.
  final double opacity;

  /// Tint colour before [opacity] is applied. Defaults to the palette for
  /// [brightness].
  final Color? tint;

  /// Icon and text colour. Defaults to the palette for [brightness].
  final Color? foregroundColor;

  final double borderRadius;

  /// Hairline border width. Zero removes the border.
  final double borderWidth;

  /// Border gradient stops. Defaults to a subtle sheen for [brightness].
  final List<Color>? borderGradient;

  /// Drop shadow blur radius. Zero removes the shadow.
  final double elevation;
  final Color? shadowColor;

  final GlassBrightness brightness;

  /// Whether glass buttons fire [HapticFeedback] when pressed.
  final bool haptics;

  /// Scale a glass button settles to while held.
  final double pressScale;
  final Duration pressDuration;
  final Curve pressCurve;

  /// Resolves the palette, consulting the ambient theme when [brightness] is
  /// [GlassBrightness.system].
  GlassColors resolve(BuildContext context) {
    final bool isDark = switch (brightness) {
      GlassBrightness.dark => true,
      GlassBrightness.light => false,
      GlassBrightness.system => Theme.of(context).brightness == Brightness.dark,
    };
    final Color base =
        tint ?? (isDark ? const Color(0xFF0E1216) : const Color(0xFFFFFFFF));
    return GlassColors(
      tint: base.withValues(alpha: opacity),
      foreground:
          foregroundColor ??
          (isDark ? const Color(0xFFF2F5F8) : const Color(0xFF11161C)),
      borderColors:
          borderGradient ??
          (isDark
              ? const <Color>[Color(0x59FFFFFF), Color(0x0DFFFFFF)]
              : const <Color>[Color(0xB3FFFFFF), Color(0x1AFFFFFF)]),
      shadowColor:
          shadowColor ??
          (isDark ? const Color(0x73000000) : const Color(0x26000000)),
    );
  }

  GlassTheme copyWith({
    double? blur,
    double? opacity,
    Color? tint,
    Color? foregroundColor,
    double? borderRadius,
    double? borderWidth,
    List<Color>? borderGradient,
    double? elevation,
    Color? shadowColor,
    GlassBrightness? brightness,
    bool? haptics,
    double? pressScale,
    Duration? pressDuration,
    Curve? pressCurve,
  }) => GlassTheme(
    blur: blur ?? this.blur,
    opacity: opacity ?? this.opacity,
    tint: tint ?? this.tint,
    foregroundColor: foregroundColor ?? this.foregroundColor,
    borderRadius: borderRadius ?? this.borderRadius,
    borderWidth: borderWidth ?? this.borderWidth,
    borderGradient: borderGradient ?? this.borderGradient,
    elevation: elevation ?? this.elevation,
    shadowColor: shadowColor ?? this.shadowColor,
    brightness: brightness ?? this.brightness,
    haptics: haptics ?? this.haptics,
    pressScale: pressScale ?? this.pressScale,
    pressDuration: pressDuration ?? this.pressDuration,
    pressCurve: pressCurve ?? this.pressCurve,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassTheme &&
          other.blur == blur &&
          other.opacity == opacity &&
          other.tint == tint &&
          other.foregroundColor == foregroundColor &&
          other.borderRadius == borderRadius &&
          other.borderWidth == borderWidth &&
          listEquals(other.borderGradient, borderGradient) &&
          other.elevation == elevation &&
          other.shadowColor == shadowColor &&
          other.brightness == brightness &&
          other.haptics == haptics &&
          other.pressScale == pressScale &&
          other.pressDuration == pressDuration &&
          other.pressCurve == pressCurve;

  @override
  int get hashCode => Object.hash(
    blur,
    opacity,
    tint,
    foregroundColor,
    borderRadius,
    borderWidth,
    borderGradient == null ? null : Object.hashAll(borderGradient!),
    elevation,
    shadowColor,
    brightness,
    haptics,
    pressScale,
    pressDuration,
    pressCurve,
  );
}

/// A translucent, blurred surface with a gradient hairline border.
///
/// The blur is the expensive part, so the [BackdropFilter] is skipped entirely
/// when [GlassTheme.blur] is zero, and the whole surface sits behind a
/// [RepaintBoundary] so a repaint of the content does not re-blur the backdrop.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    required this.child,
    this.theme = const GlassTheme(),
    this.padding = const EdgeInsets.all(12),
    this.margin,
    this.borderRadius,
    this.width,
    this.height,
    this.alignment,
    super.key,
  });

  final Widget child;
  final GlassTheme theme;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  /// Overrides [GlassTheme.borderRadius] for this surface alone.
  final double? borderRadius;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    final GlassColors colors = theme.resolve(context);
    final BorderRadius radius = BorderRadius.circular(
      borderRadius ?? theme.borderRadius,
    );

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(color: colors.tint, borderRadius: radius),
      child: Padding(padding: padding, child: child),
    );

    if (theme.blur > 0) {
      surface = BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: theme.blur, sigmaY: theme.blur),
        child: surface,
      );
    }

    Widget result = ClipRRect(borderRadius: radius, child: surface);

    if (theme.borderWidth > 0) {
      result = CustomPaint(
        foregroundPainter: _GlassBorderPainter(
          radius: radius,
          width: theme.borderWidth,
          colors: colors.borderColors,
        ),
        child: result,
      );
    }

    if (theme.elevation > 0) {
      result = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: colors.shadowColor,
              blurRadius: theme.elevation,
              spreadRadius: -theme.elevation / 5,
              offset: Offset(0, theme.elevation / 3),
            ),
          ],
        ),
        child: result,
      );
    }

    return RepaintBoundary(
      child: Container(
        width: width,
        height: height,
        margin: margin,
        alignment: alignment,
        child: result,
      ),
    );
  }
}

/// Strokes the hairline gradient edge that gives glass its lit rim.
class _GlassBorderPainter extends CustomPainter {
  const _GlassBorderPainter({
    required this.radius,
    required this.width,
    required this.colors,
  });

  final BorderRadius radius;
  final double width;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty) return;
    final Rect bounds = Offset.zero & size;
    final RRect rrect = radius.toRRect(bounds).deflate(width / 2);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors.length == 1
              ? <Color>[colors.first, colors.first]
              : colors,
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_GlassBorderPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.width != width ||
      !listEquals(oldDelegate.colors, colors);
}

/// Scales its child down while held, with a spring settle on release.
///
/// Collapses to a plain [GestureDetector] when the platform asks for reduced
/// motion, so the press still works but nothing moves.
class _PressSpring extends StatefulWidget {
  const _PressSpring({
    required this.child,
    required this.theme,
    this.onPressed,
    this.reducedMotion,
  });

  final Widget child;
  final GlassTheme theme;
  final VoidCallback? onPressed;
  final bool? reducedMotion;

  @override
  State<_PressSpring> createState() => _PressSpringState();
}

class _PressSpringState extends State<_PressSpring>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.theme.pressDuration,
    value: 0,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setPressed(bool pressed) {
    if (pressed) {
      _controller.animateTo(1, curve: Curves.easeOut);
    } else {
      _controller.animateBack(0, curve: widget.theme.pressCurve);
    }
  }

  void _activate() {
    if (widget.onPressed == null) return;
    if (widget.theme.haptics) unawaited(HapticFeedback.lightImpact());
    widget.onPressed!.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;
    final bool animate =
        enabled &&
        !scannerReducedMotion(context, override: widget.reducedMotion);

    final Widget target = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? _activate : null,
      onTapDown: animate ? (_) => _setPressed(true) : null,
      onTapUp: animate ? (_) => _setPressed(false) : null,
      onTapCancel: animate ? () => _setPressed(false) : null,
      child: widget.child,
    );

    if (!animate) return target;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.scale(
        scale: 1 - (1 - widget.theme.pressScale) * _controller.value,
        child: child,
      ),
      child: target,
    );
  }
}

/// A glass pill with a label, an optional leading icon, and a spring press.
class GlassButton extends StatelessWidget {
  const GlassButton({
    required this.label,
    this.onPressed,
    this.icon,
    this.theme = const GlassTheme(),
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.textStyle,
    this.semanticLabel,
    this.reducedMotion,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GlassTheme theme;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;
  final String? semanticLabel;

  /// Overrides the platform reduced-motion setting for the press animation.
  final bool? reducedMotion;

  @override
  Widget build(BuildContext context) {
    final GlassColors colors = theme.resolve(context);
    final bool enabled = onPressed != null;
    final Color foreground = enabled
        ? colors.foreground
        : colors.foreground.withValues(alpha: 0.38);

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: _PressSpring(
          theme: theme,
          onPressed: onPressed,
          reducedMotion: reducedMotion,
          child: GlassContainer(
            theme: theme,
            padding: padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: (textStyle ?? const TextStyle(fontSize: 15)).copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A circular glass icon button with a spring press and haptic feedback.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    required this.icon,
    this.onPressed,
    this.theme = const GlassTheme(),
    this.size = 48,
    this.iconSize = 24,
    this.color,
    this.tooltip,
    this.semanticLabel,
    this.reducedMotion,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final GlassTheme theme;
  final double size;
  final double iconSize;
  final Color? color;
  final String? tooltip;
  final String? semanticLabel;
  final bool? reducedMotion;

  @override
  Widget build(BuildContext context) {
    final GlassColors colors = theme.resolve(context);
    final bool enabled = onPressed != null;
    final Color foreground = (color ?? colors.foreground).withValues(
      alpha: enabled ? 1 : 0.38,
    );

    Widget button = _PressSpring(
      theme: theme,
      onPressed: onPressed,
      reducedMotion: reducedMotion,
      child: GlassContainer(
        theme: theme,
        borderRadius: size / 2,
        padding: EdgeInsets.zero,
        width: size,
        height: size,
        alignment: Alignment.center,
        child: Icon(icon, size: iconSize, color: foreground),
      ),
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? tooltip,
      child: ExcludeSemantics(child: button),
    );
  }
}

/// A floating glass bar that groups controls.
class GlassToolbar extends StatelessWidget {
  const GlassToolbar({
    required this.children,
    this.theme = const GlassTheme(),
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    this.spacing = 4,
    this.mainAxisAlignment = MainAxisAlignment.spaceEvenly,
    super.key,
  });

  final List<Widget> children;
  final GlassTheme theme;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) => GlassContainer(
    theme: theme,
    padding: padding,
    child: Row(
      mainAxisAlignment: mainAxisAlignment,
      children: <Widget>[
        for (int i = 0; i < children.length; i++) ...<Widget>[
          if (i > 0) SizedBox(width: spacing),
          children[i],
        ],
      ],
    ),
  );
}

/// A glass puck holding a progress spinner and an optional label.
class GlassLoadingIndicator extends StatelessWidget {
  const GlassLoadingIndicator({
    this.theme = const GlassTheme(),
    this.label,
    this.size = 22,
    this.strokeWidth = 2.4,
    this.color,
    super.key,
  });

  final GlassTheme theme;
  final String? label;
  final double size;
  final double strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final GlassColors colors = theme.resolve(context);
    final Color foreground = color ?? colors.foreground;
    return GlassContainer(
      theme: theme,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: strokeWidth,
              color: foreground,
            ),
          ),
          if (label != null) ...<Widget>[
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                label!,
                style: TextStyle(color: foreground, fontSize: 15),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A pill of mutually exclusive choices, rendered on one glass surface.
///
/// Mirrors the mode switcher a camera app puts above the shutter: the
/// selected item sits in a raised pill, the rest recede.
class GlassSegmentedControl extends StatelessWidget {
  const GlassSegmentedControl({
    required this.items,
    required this.selectedIndex,
    this.onChanged,
    this.theme = const GlassTheme(),
    this.duration = const Duration(milliseconds: 220),
    this.curve = Curves.easeOutCubic,
    this.textStyle,
    this.reducedMotion,
    super.key,
    // No assert on items.length or selectedIndex against it: reading
    // List.length is not a constant expression, and that would cost every
    // caller the ability to build this control as a const.
    // No assert on the duration band either: comparing Durations is not a
    // constant expression. Keep [duration] within 150-400ms, as the rest of
    // the package's motion does.
  }) : assert(selectedIndex >= 0);

  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int>? onChanged;
  final GlassTheme theme;
  final Duration duration;
  final Curve curve;

  /// Base style for the labels. Size and weight are kept; the colour is
  /// driven by selection.
  final TextStyle? textStyle;
  final bool? reducedMotion;

  @override
  Widget build(BuildContext context) {
    final GlassColors colors = theme.resolve(context);
    final bool animate = !scannerReducedMotion(
      context,
      override: reducedMotion,
    );
    final Duration effective = animate ? duration : Duration.zero;

    // A dark foreground means the surface itself is light, so the selected
    // pill has to be lighter than the bar rather than darker.
    final bool onLight = colors.foreground.computeLuminance() < 0.5;
    final Color selectedFill = onLight
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.82)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.18);

    // Built from the theme, not the inherited DefaultTextStyle: a glass
    // surface need not sit under a Material, and without one the inherited
    // style is DefaultTextStyle.fallback, which paints oversized glyphs.
    final TextStyle base =
        (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
            .merge(
              textStyle ??
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            )
            .copyWith(decoration: TextDecoration.none);

    return GlassContainer(
      theme: theme,
      borderRadius: 28,
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int index = 0; index < items.length; index++)
            _item(index, colors, selectedFill, effective, base),
        ],
      ),
    );
  }

  Widget _item(
    int index,
    GlassColors colors,
    Color selectedFill,
    Duration duration,
    TextStyle base,
  ) {
    final bool selected = index == selectedIndex;

    return Semantics(
      button: true,
      selected: selected,
      label: items[index],
      child: ExcludeSemantics(
        child: _PressSpring(
          theme: theme,
          onPressed: onChanged == null ? null : () => onChanged!(index),
          reducedMotion: reducedMotion,
          child: AnimatedContainer(
            duration: duration,
            curve: curve,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? selectedFill : const Color(0x00000000),
              borderRadius: BorderRadius.circular(24),
            ),
            child: AnimatedDefaultTextStyle(
              duration: duration,
              curve: curve,
              style: base.copyWith(
                color: colors.foreground.withValues(alpha: selected ? 1 : 0.62),
                fontWeight: selected ? FontWeight.w600 : base.fontWeight,
              ),
              child: Text(items[index]),
            ),
          ),
        ),
      ),
    );
  }
}

/// The round capture button of a camera app: a ring with a filled core.
class GlassShutterButton extends StatelessWidget {
  const GlassShutterButton({
    this.onPressed,
    this.theme = const GlassTheme(),
    this.size = 72,
    this.color,
    this.semanticLabel,
    this.reducedMotion,
    super.key,
  }) : assert(size > 0);

  final VoidCallback? onPressed;
  final GlassTheme theme;
  final double size;

  /// Colour of the ring and the core. Defaults to the glass foreground.
  final Color? color;
  final String? semanticLabel;
  final bool? reducedMotion;

  @override
  Widget build(BuildContext context) {
    final GlassColors colors = theme.resolve(context);
    final bool enabled = onPressed != null;
    final Color base = (color ?? colors.foreground).withValues(
      alpha: enabled ? 1 : 0.38,
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: _PressSpring(
          theme: theme,
          onPressed: onPressed,
          reducedMotion: reducedMotion,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.square(size),
              painter: _ShutterPainter(base),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShutterPainter extends CustomPainter {
  const _ShutterPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset centre = size.center(Offset.zero);
    final double outer = size.shortestSide / 2;
    final double stroke = outer * 0.09;

    canvas.drawCircle(
      centre,
      outer - stroke / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = color.withValues(alpha: color.a * 0.9),
    );
    canvas.drawCircle(centre, outer - stroke * 2.1, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ShutterPainter oldDelegate) => oldDelegate.color != color;
}

/// A glass capture bar: an action, the shutter, and a second action.
///
/// [leading] and [trailing] take any widget, so a consumer can use
/// [GlassIconButton], a label, or nothing at all. Both sides reserve the same
/// width, which keeps the shutter centred however wide the actions are.
class GlassCaptureBar extends StatelessWidget {
  const GlassCaptureBar({
    this.onCapture,
    this.leading,
    this.trailing,
    this.theme = const GlassTheme(),
    this.shutterSize = 72,
    this.sideExtent = 72,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    this.borderRadius = 32,
    this.captureSemanticLabel,
    this.reducedMotion,
    super.key,
  }) : assert(shutterSize > 0),
       assert(sideExtent >= 0);

  final VoidCallback? onCapture;
  final Widget? leading;
  final Widget? trailing;
  final GlassTheme theme;
  final double shutterSize;

  /// Width reserved for [leading] and [trailing].
  final double sideExtent;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final String? captureSemanticLabel;
  final bool? reducedMotion;

  @override
  Widget build(BuildContext context) => GlassContainer(
    theme: theme,
    borderRadius: borderRadius,
    padding: padding,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        SizedBox(
          width: sideExtent,
          child: Align(alignment: Alignment.centerLeft, child: leading),
        ),
        GlassShutterButton(
          onPressed: onCapture,
          // The bar already draws the glass behind it; a second backdrop pass
          // here would rasterize the same pixels twice.
          theme: theme.copyWith(blur: 0, elevation: 0),
          size: shutterSize,
          semanticLabel: captureSemanticLabel,
          reducedMotion: reducedMotion,
        ),
        SizedBox(
          width: sideExtent,
          child: Align(alignment: Alignment.centerRight, child: trailing),
        ),
      ],
    ),
  );
}
