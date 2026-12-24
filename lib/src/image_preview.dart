import 'package:material_ui/material_ui.dart';

import 'animation.dart';
import 'glass.dart';

/// Crossfades between images, scaling the incoming one up as it arrives.
///
/// Accepts any [ImageProvider], so it works with the file paths the scanner's
/// gallery picker returns as well as asset, network, and memory images. A null
/// [image] shows [emptyBuilder] instead, which makes this safe to mount before
/// anything has been picked.
class AnimatedImageSwitcher extends StatelessWidget {
  const AnimatedImageSwitcher({
    required this.image,
    this.duration = const Duration(milliseconds: 280),
    this.curve = Curves.easeOutCubic,
    this.fit = BoxFit.contain,
    this.heroTag,
    this.emptyBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.reducedMotion,
    super.key,
  }) : assert(
         duration >= const Duration(milliseconds: 150) &&
             duration <= const Duration(milliseconds: 400),
         'duration should stay within the 150ms-400ms interaction band',
       );

  /// The image to show, or null for the empty state.
  final ImageProvider? image;

  final Duration duration;
  final Curve curve;

  /// Defaults to [BoxFit.contain], which preserves the source aspect ratio.
  final BoxFit fit;

  /// Wraps the image in a [Hero] when set, for fullscreen transitions.
  final Object? heroTag;

  final WidgetBuilder? emptyBuilder;
  final WidgetBuilder? loadingBuilder;

  /// Called when the image fails to decode or its file is missing.
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  final bool? reducedMotion;

  @override
  Widget build(BuildContext context) {
    final ImageProvider? provider = image;
    final Widget child = provider == null
        ? KeyedSubtree(
            key: const ValueKey<String>('empty'),
            child: emptyBuilder?.call(context) ?? const SizedBox.expand(),
          )
        : KeyedSubtree(
            key: ValueKey<Object>(provider),
            child: _image(context, provider),
          );

    if (scannerReducedMotion(context, override: reducedMotion)) return child;

    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: curve,
      switchOutCurve: curve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: child,
    );
  }

  Widget _image(BuildContext context, ImageProvider provider) {
    final Widget image = Image(
      image: provider,
      fit: fit,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        return loadingBuilder?.call(context) ??
            const Center(child: GlassLoadingIndicator());
      },
      errorBuilder: (context, error, stackTrace) =>
          errorBuilder?.call(context, error) ??
          const Center(child: Icon(Icons.broken_image_outlined, size: 44)),
    );
    if (heroTag == null) return image;
    return Hero(tag: heroTag!, child: image);
  }
}

/// A fullscreen glass image viewer with pinch-to-zoom, pan, and Hero entry.
///
/// Use [show] to push it as a route, or mount it directly for an embedded
/// viewer. Actions render as glass icon buttons in a floating toolbar.
class GlassImagePreview extends StatefulWidget {
  const GlassImagePreview({
    required this.image,
    this.theme = const GlassTheme(),
    this.title,
    this.actions = const <Widget>[],
    this.onClose,
    this.heroTag,
    this.minScale = 1,
    this.maxScale = 5,
    this.backgroundColor = const Color(0xF2090C10),
    this.closeTooltip = 'Close preview',
    this.emptyLabel = 'No image selected',
    this.errorLabel = 'This image could not be opened',
    this.reducedMotion,
    super.key,
  }) : assert(minScale > 0, 'minScale must be positive'),
       assert(maxScale >= minScale, 'maxScale must be at least minScale');

  /// The image to display, or null for the empty state.
  final ImageProvider? image;

  final GlassTheme theme;
  final String? title;

  /// Extra controls shown beside the close button, typically [GlassIconButton].
  final List<Widget> actions;

  final VoidCallback? onClose;

  /// Must match the tag of the thumbnail this preview expands from.
  final Object? heroTag;

  final double minScale;
  final double maxScale;
  final Color backgroundColor;

  final String closeTooltip;
  final String emptyLabel;
  final String errorLabel;
  final bool? reducedMotion;

  /// Pushes the preview as a fullscreen route with a fading barrier.
  static Future<void> show(
    BuildContext context, {
    required ImageProvider? image,
    GlassTheme theme = const GlassTheme(),
    String? title,
    List<Widget> actions = const <Widget>[],
    Object? heroTag,
    String closeTooltip = 'Close preview',
    String emptyLabel = 'No image selected',
    String errorLabel = 'This image could not be opened',
    bool? reducedMotion,
  }) => Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: const Color(0x00000000),
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) =>
          GlassImagePreview(
            image: image,
            theme: theme,
            title: title,
            actions: actions,
            heroTag: heroTag,
            closeTooltip: closeTooltip,
            emptyLabel: emptyLabel,
            errorLabel: errorLabel,
            reducedMotion: reducedMotion,
            onClose: () => Navigator.of(context).maybePop(),
          ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );

  @override
  State<GlassImagePreview> createState() => _GlassImagePreviewState();
}

class _GlassImagePreviewState extends State<GlassImagePreview> {
  final TransformationController _transform = TransformationController();

  @override
  void didUpdateWidget(GlassImagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new image starts unzoomed; keeping the old matrix would crop it.
    if (oldWidget.image != widget.image) _transform.value = Matrix4.identity();
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlassColors colors = widget.theme.resolve(context);
    return Material(
      color: widget.backgroundColor,
      child: SafeArea(
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: widget.image == null
                  ? _message(colors, Icons.image_outlined, widget.emptyLabel)
                  : InteractiveViewer(
                      transformationController: _transform,
                      minScale: widget.minScale,
                      maxScale: widget.maxScale,
                      child: AnimatedImageSwitcher(
                        image: widget.image,
                        heroTag: widget.heroTag,
                        reducedMotion: widget.reducedMotion,
                        errorBuilder: (context, error) => _message(
                          colors,
                          Icons.broken_image_outlined,
                          widget.errorLabel,
                        ),
                      ),
                    ),
            ),
            if (widget.title != null)
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Center(
                  child: GlassContainer(
                    theme: widget.theme,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    child: Text(
                      widget.title!,
                      style: TextStyle(color: colors.foreground, fontSize: 15),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Center(
                child: GlassToolbar(
                  theme: widget.theme,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    ...widget.actions,
                    GlassIconButton(
                      icon: Icons.close,
                      theme: widget.theme,
                      tooltip: widget.closeTooltip,
                      semanticLabel: widget.closeTooltip,
                      reducedMotion: widget.reducedMotion,
                      onPressed: widget.onClose,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(GlassColors colors, IconData icon, String label) => Center(
    child: GlassContainer(
      theme: widget.theme,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 40, color: colors.foreground),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.foreground, fontSize: 15),
          ),
        ],
      ),
    ),
  );
}
