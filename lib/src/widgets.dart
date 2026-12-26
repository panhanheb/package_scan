import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'animation.dart';
import 'config.dart';
import 'controller.dart';
import 'engine.dart';
import 'glass.dart';
import 'image_preview.dart';
import 'models.dart';
import 'overlay.dart';
import 'platform_image.dart';

typedef ScannerAppBarBuilder = PreferredSizeWidget Function(
  BuildContext context,
  FlexibleScannerController controller,
  ScannerState state,
);
typedef ScannerWidgetBuilder = Widget Function(
  BuildContext context,
  FlexibleScannerController controller,
  ScannerState state,
);
typedef ScannerCameraBuilder = Widget Function(
  BuildContext context,
  ScannerEngine engine,
  FlexibleScannerController controller,
  BoxConstraints constraints,
);
typedef ScannerOverlayBuilder = Widget Function(
  BuildContext context,
  BoxConstraints constraints,
  ScannerState state,
);
typedef ScannerControlBuilder = Widget Function(
  BuildContext context,
  FlexibleScannerController controller,
  ScannerControlStyle style,
  VoidCallback onPressed,
);
typedef ScannerZoomBuilder = Widget Function(
  BuildContext context,
  FlexibleScannerController controller,
  ScannerSnapshot snapshot,
  ScannerControlStyle style,
);
typedef ScannerResultBuilder = Widget Function(
  BuildContext context,
  FlexibleScannerController controller,
  ScannerResult result,
);
typedef ScannerSuccessBuilder = Widget Function(
  BuildContext context,
  FlexibleScannerController controller,
  ScannerResult result,
);
typedef ScannerDetectionBuilder = Widget Function(
  BuildContext context,
  FlexibleScannerController controller,
  ScannerDetectionFrame frame,
);
typedef ScannerAnimationBuilder = Widget Function(
  BuildContext context,
  FlexibleScannerController controller,
  ScannerAnimationConfig config,
  Widget child,
);

/// Per-control defaults. A custom control builder receives this entire value.
@immutable
class ScannerControlStyle {
  const ScannerControlStyle({
    this.visible = true,
    this.enabled = true,
    this.icon,
    this.label,
    this.color,
    this.iconSize,
    this.size,
    this.padding = const EdgeInsets.all(8),
    this.position,
  });

  final bool visible;
  final bool enabled;
  final IconData? icon;
  final String? label;
  final Color? color;
  final double? iconSize;
  final double? size;
  final EdgeInsetsGeometry padding;

  /// Optional horizontal alignment override in the control row.
  final AlignmentGeometry? position;

  ScannerControlStyle copyWith({
    bool? visible,
    bool? enabled,
    IconData? icon,
    String? label,
    Color? color,
    double? iconSize,
    double? size,
    EdgeInsetsGeometry? padding,
    AlignmentGeometry? position,
  }) => ScannerControlStyle(
    visible: visible ?? this.visible,
    enabled: enabled ?? this.enabled,
    icon: icon ?? this.icon,
    label: label ?? this.label,
    color: color ?? this.color,
    iconSize: iconSize ?? this.iconSize,
    size: size ?? this.size,
    padding: padding ?? this.padding,
    position: position ?? this.position,
  );
}

/// Builders for replacing any package-owned scanner component.
@immutable
class ScannerBuilders {
  const ScannerBuilders({
    this.layoutBuilder,
    this.appBarBuilder,
    this.overlayBuilder,
    this.cameraBuilder,
    this.controlsBuilder,
    this.flashlightBuilder,
    this.cameraSwitchBuilder,
    this.galleryBuilder,
    this.zoomBuilder,
    this.manualEntryBuilder,
    this.closeBuilder,
    this.loadingBuilder,
    this.permissionBuilder,
    this.errorBuilder,
    this.resultBuilder,
    this.instructionBuilder,
    this.animationBuilder,
    this.successBuilder,
    this.detectionBuilder,
    this.flashlight = const ScannerControlStyle(),
    this.cameraSwitch = const ScannerControlStyle(),
    this.gallery = const ScannerControlStyle(),
    this.zoom = const ScannerControlStyle(),
    this.manualEntry = const ScannerControlStyle(),
    this.close = const ScannerControlStyle(),
  });

  final ScannerWidgetBuilder? layoutBuilder;
  final ScannerAppBarBuilder? appBarBuilder;
  final ScannerOverlayBuilder? overlayBuilder;
  final ScannerCameraBuilder? cameraBuilder;
  final ScannerWidgetBuilder? controlsBuilder;
  final ScannerControlBuilder? flashlightBuilder;
  final ScannerControlBuilder? cameraSwitchBuilder;
  final ScannerControlBuilder? galleryBuilder;
  final ScannerZoomBuilder? zoomBuilder;
  final ScannerControlBuilder? manualEntryBuilder;
  final ScannerControlBuilder? closeBuilder;
  final ScannerWidgetBuilder? loadingBuilder;
  final ScannerWidgetBuilder? permissionBuilder;
  final ScannerWidgetBuilder? errorBuilder;
  final ScannerResultBuilder? resultBuilder;
  final ScannerWidgetBuilder? instructionBuilder;
  final ScannerAnimationBuilder? animationBuilder;

  /// Replaces the default success animation layer.
  final ScannerSuccessBuilder? successBuilder;

  /// Replaces the default live detection outline layer.
  final ScannerDetectionBuilder? detectionBuilder;

  final ScannerControlStyle flashlight;
  final ScannerControlStyle cameraSwitch;
  final ScannerControlStyle gallery;
  final ScannerControlStyle zoom;
  final ScannerControlStyle manualEntry;
  final ScannerControlStyle close;
}

/// Full-screen, ready-to-use scanner scaffold.
class FlexibleScanner extends StatelessWidget {
  const FlexibleScanner({
    this.controller,
    this.config = const ScannerConfig(),
    this.builders = const ScannerBuilders(),
    this.theme = const ScannerThemeData(),
    this.localization = const ScannerLocalization(),
    this.title,
    this.showAppBar = true,
    this.showControls = true,
    this.safeArea = true,
    this.backgroundColor = Colors.black,
    this.previewFit = BoxFit.cover,
    this.reducedMotion,
    this.onClose,
    super.key,
  });

  final FlexibleScannerController? controller;

  /// Used when this widget creates its own controller.
  final ScannerConfig config;
  final ScannerBuilders builders;
  final ScannerThemeData theme;
  final ScannerLocalization localization;
  final String? title;
  final bool showAppBar;
  final bool showControls;
  final bool safeArea;
  final Color backgroundColor;

  /// How the camera preview fills the available space.
  final BoxFit previewFit;

  /// Override the platform reduced-motion setting. Null respects MediaQuery.
  final bool? reducedMotion;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => _ScannerScreen(
    controller: controller,
    config: config,
    builders: builders,
    theme: theme,
    localization: localization,
    title: title,
    showAppBar: showAppBar,
    showControls: showControls,
    safeArea: safeArea,
    backgroundColor: backgroundColor,
    previewFit: previewFit,
    reducedMotion: reducedMotion,
    onClose: onClose,
  );
}

class _ScannerScreen extends StatefulWidget {
  const _ScannerScreen({
    required this.controller,
    required this.config,
    required this.builders,
    required this.theme,
    required this.localization,
    required this.title,
    required this.showAppBar,
    required this.showControls,
    required this.safeArea,
    required this.backgroundColor,
    required this.previewFit,
    required this.reducedMotion,
    required this.onClose,
  });

  final FlexibleScannerController? controller;
  final ScannerConfig config;
  final ScannerBuilders builders;
  final ScannerThemeData theme;
  final ScannerLocalization localization;
  final String? title;
  final bool showAppBar;
  final bool showControls;
  final bool safeArea;
  final Color backgroundColor;
  final BoxFit previewFit;
  final bool? reducedMotion;
  final VoidCallback? onClose;

  @override
  State<_ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<_ScannerScreen> {
  late FlexibleScannerController _controller;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? FlexibleScannerController(config: widget.config);
  }

  @override
  void didUpdateWidget(covariant _ScannerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        (widget.controller == null && oldWidget.config != widget.config)) {
      final previousController = _controller;
      final disposePrevious = _ownsController;
      _ownsController = widget.controller == null;
      _controller =
          widget.controller ?? FlexibleScannerController(config: widget.config);
      if (disposePrevious) unawaited(previousController.dispose());
    }
  }

  @override
  Widget build(BuildContext context) {
    final appBarBuilder = widget.builders.appBarBuilder;
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      appBar: widget.showAppBar
          ? appBarBuilder != null
                ? PreferredSize(
                    preferredSize: appBarBuilder(
                      context,
                      _controller,
                      _controller.state.value,
                    ).preferredSize,
                    child: ValueListenableBuilder<ScannerState>(
                      valueListenable: _controller.state,
                      builder: (context, state, _) =>
                          appBarBuilder(context, _controller, state),
                    ),
                  )
                : AppBar(
                    title: Text(widget.title ?? widget.localization.title),
                    backgroundColor: widget.backgroundColor,
                    foregroundColor: widget.theme.primaryColor,
                    elevation: 0,
                    leading: IconButton(
                      tooltip: widget.localization.close,
                      icon: const Icon(Icons.close),
                      onPressed:
                          widget.onClose ?? () => Navigator.maybePop(context),
                    ),
                  )
          : null,
      body: FlexibleScannerView(
        controller: _controller,
        config: _controller.config,
        builders: widget.builders,
        theme: widget.theme,
        localization: widget.localization,
        safeArea: widget.safeArea,
        showControls: widget.showControls,
        previewFit: widget.previewFit,
        reducedMotion: widget.reducedMotion,
        onClose: widget.onClose ?? () => Navigator.maybePop(context),
      ),
    );
  }

  @override
  void dispose() {
    if (_ownsController) unawaited(_controller.dispose());
    super.dispose();
  }
}

/// Camera preview, overlay, messages, and controls without a [Scaffold].
class FlexibleScannerView extends StatefulWidget {
  const FlexibleScannerView({
    this.controller,
    this.config = const ScannerConfig(),
    this.builders = const ScannerBuilders(),
    this.theme = const ScannerThemeData(),
    this.localization = const ScannerLocalization(),
    this.safeArea = true,
    this.showControls = true,
    this.showInstructions = true,
    this.previewFit = BoxFit.cover,
    this.reducedMotion,
    this.onClose,
    super.key,
  });

  final FlexibleScannerController? controller;

  /// Used when this widget creates its own controller.
  final ScannerConfig config;
  final ScannerBuilders builders;
  final ScannerThemeData theme;
  final ScannerLocalization localization;
  final bool safeArea;
  final bool showControls;
  final bool showInstructions;

  /// How the camera preview fills the available space. Detection outlines are
  /// mapped with the same fit.
  final BoxFit previewFit;

  /// Override the platform reduced-motion setting. Null respects MediaQuery.
  final bool? reducedMotion;
  final VoidCallback? onClose;

  @override
  State<FlexibleScannerView> createState() => _FlexibleScannerViewState();
}

class _FlexibleScannerViewState extends State<FlexibleScannerView> {
  late FlexibleScannerController _controller;
  late bool _ownsController;
  StreamSubscription<ScannerResult>? _resultSubscription;
  ScannerResult? _lastResult;

  /// Set to the most recent validated result so the success animation can
  /// replay. Cleared when the animation finishes.
  ScannerResult? _successResult;
  bool _showResult = false;
  bool _showEmptyResult = false;
  bool _resultUiOpen = false;

  ScannerConfig get _config => _controller.config;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? FlexibleScannerController(config: widget.config);
    _attachController();
  }

  void _attachController() {
    _resultSubscription = _controller.results.listen(_handleResult);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final startup = _config.autoStart
          ? _controller.start()
          : _controller.initialize();
      startup.catchError((Object _) {});
    });
  }

  @override
  void didUpdateWidget(covariant FlexibleScannerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        (widget.controller == null && oldWidget.config != widget.config)) {
      final previousController = _controller;
      final disposePrevious = _ownsController;
      unawaited(_resultSubscription?.cancel());
      _ownsController = widget.controller == null;
      _controller =
          widget.controller ?? FlexibleScannerController(config: widget.config);
      _lastResult = null;
      _successResult = null;
      _showResult = false;
      _showEmptyResult = false;
      _attachController();
      if (disposePrevious) unawaited(previousController.dispose());
    }
  }

  void _handleResult(ScannerResult result) {
    if (!mounted) return;
    setState(() {
      _lastResult = result;
      _showEmptyResult = false;
      if (result.isValid) _successResult = result;
      _showResult =
          result.isValid &&
          _config.resultPresentation == ScannerResultPresentation.overlay;
    });
    if (!result.isValid) return;
    switch (_config.resultPresentation) {
      case ScannerResultPresentation.none:
      case ScannerResultPresentation.overlay:
        break;
      case ScannerResultPresentation.dialog:
        if (_resultUiOpen) break;
        _resultUiOpen = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              content: _resultWidget(result),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(widget.localization.close),
                ),
              ],
            ),
          ).then((_) {
            _resultUiOpen = false;
            _maybeAutoClose();
          });
        });
        break;
      case ScannerResultPresentation.bottomSheet:
        if (_resultUiOpen) break;
        _resultUiOpen = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showScannerResultSheet<void>(
            context: context,
            config: _config.motion.resultSheet,
            accentColor: widget.theme.successColor,
            title: Text(widget.localization.resultTitle),
            barrierLabel: widget.localization.resultTitle,
            builder: (context) => _resultWidget(result),
          ).then((_) {
            _resultUiOpen = false;
            _maybeAutoClose();
          });
        });
        break;
    }
    if (_config.autoCloseOnResult &&
        _config.resultPresentation != ScannerResultPresentation.dialog &&
        _config.resultPresentation != ScannerResultPresentation.bottomSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAutoClose());
    }
  }

  void _maybeAutoClose() {
    if (mounted && _config.autoCloseOnResult) Navigator.maybePop(context);
  }

  Widget _resultWidget(ScannerResult result) {
    final builder = widget.builders.resultBuilder;
    if (builder != null) return builder(context, _controller, result);
    // Colour comes from the scanner theme, not the ambient Material theme.
    // The panel is dark by default, so inheriting a light application's
    // near-black body text would leave the result unreadable.
    final TextStyle base = widget.theme.textStyle;
    final TextStyle title =
        (Theme.of(context).textTheme.titleMedium ??
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))
            .merge(base);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(widget.localization.success, style: title),
        const SizedBox(height: 8),
        SelectableText(result.value, style: base),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final customLayout = widget.builders.layoutBuilder;
    if (customLayout != null) {
      return ValueListenableBuilder<ScannerState>(
        valueListenable: _controller.state,
        builder: (context, state, _) =>
            customLayout(context, _controller, state),
      );
    }
    final body = LayoutBuilder(
      builder: (context, constraints) {
        final motion = _config.motion;
        final motionActive = motion.isActive(
          context,
          reducedMotionOverride: widget.reducedMotion,
        );
        final cameraBuilder = widget.builders.cameraBuilder;
        Widget camera = cameraBuilder == null
            ? _controller.engine.buildCameraView(
                scanWindow: _controller.snapshot.value.supportsScanWindow
                    ? _config.scanWindow ?? _scanWindowFor(constraints)
                    : null,
                fit: widget.previewFit,
              )
            : cameraBuilder(
                context,
                _controller.engine,
                _controller,
                constraints,
              );
        if (motion.focus.enabled) {
          camera = ScannerFocusReticle(
            config: motion.focus,
            reducedMotion: motionActive ? widget.reducedMotion : true,
            semanticLabel: widget.localization.focus,
            onFocusRequest: (point) => unawaited(
              _controller.setFocusPoint(point).catchError((Object _) {}),
            ),
            child: camera,
          );
        }

        final overlayBuilder = widget.builders.overlayBuilder;
        final overlay = overlayBuilder == null
            ? (motion.transition.enabled
                  ? ScannerAnimatedOverlay(
                      config: _config.overlay,
                      transition: motion.transition,
                      reducedMotion: motionActive ? widget.reducedMotion : true,
                    )
                  : ScannerOverlay(
                      config: _config.overlay,
                      reducedMotion: motionActive ? widget.reducedMotion : true,
                    ))
            : overlayBuilder(context, constraints, _controller.state.value);
        final animationBuilder = widget.builders.animationBuilder;
        final animatedOverlay = animationBuilder == null
            ? overlay
            : animationBuilder(
                context,
                _controller,
                _config.overlay.animation,
                overlay,
              );

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            camera,
            _buildDetectionLayer(context, motionActive),
            if (_config.overlay.enabled) animatedOverlay,
            if (widget.showInstructions) _buildInstruction(context),
            if (widget.showControls) _buildControls(context),
            ValueListenableBuilder<ScannerState>(
              valueListenable: _controller.state,
              builder: (context, state, _) => _buildStatus(context, state),
            ),
            _buildMessagePanel(context),
            _buildSuccessLayer(context, motionActive),
          ],
        );
      },
    );
    return widget.safeArea ? SafeArea(child: body) : body;
  }

  /// Live outlines for codes currently visible to the engine.
  Widget _buildDetectionLayer(BuildContext context, bool motionActive) {
    final builder = widget.builders.detectionBuilder;
    if (builder != null) {
      return ValueListenableBuilder<ScannerDetectionFrame>(
        valueListenable: _controller.detections,
        builder: (context, frame, _) => builder(context, _controller, frame),
      );
    }
    final config = _config.motion.detectionBox;
    if (!config.enabled || !motionActive) return const SizedBox.shrink();
    return IgnorePointer(
      child: ScannerDetectionBoxes(
        detections: _controller.detections,
        fit: widget.previewFit,
        reducedMotion: widget.reducedMotion,
        config: config.copyWith(
          color: widget.theme.detectionColor ?? config.color,
        ),
      ),
    );
  }

  /// The one-shot success animation played over a validated result.
  Widget _buildSuccessLayer(BuildContext context, bool motionActive) {
    final result = _successResult;
    final builder = widget.builders.successBuilder;
    if (builder != null) {
      return result == null
          ? const SizedBox.shrink()
          : builder(context, _controller, result);
    }
    final config = _config.motion.success;
    if (!config.enabled) return const SizedBox.shrink();
    return ScannerSuccessAnimation(
      trigger: result,
      reducedMotion: motionActive ? widget.reducedMotion : true,
      semanticLabel: widget.localization.success,
      config: config.copyWith(color: widget.theme.successColor),
    );
  }

  /// Result, invalid, and empty-result messages, cross-faded as they change.
  Widget _buildMessagePanel(BuildContext context) {
    final transition = _config.motion.transition;
    Widget? panel;
    String? key;
    final last = _lastResult;
    if (_showEmptyResult) {
      panel = _messageCard(widget.localization.emptyResult);
      key = 'empty';
    } else if (last != null && !last.isValid) {
      panel = _messageCard(
        widget.localization.invalid,
        color: widget.theme.errorColor.withValues(alpha: 0.92),
      );
      key = 'invalid';
    } else if (_showResult && last != null) {
      final GlassTheme? glass = widget.theme.glass;
      panel = glass != null
          ? GlassContainer(
              theme: glass,
              borderRadius: 16,
              padding: const EdgeInsets.all(14),
              child: _glassText(_resultWidget(last)),
            )
          : Material(
              color: widget.theme.controlBackgroundColor,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: _resultWidget(last),
              ),
            );
      key = 'result:${last.timestamp.microsecondsSinceEpoch}';
    }

    return Positioned(
      left: 20,
      right: 20,
      bottom: widget.showControls ? 90 : 20,
      child: AnimatedSwitcher(
        duration: transition.enabled
            ? transition.controlDuration
            : Duration.zero,
        switchInCurve: transition.controlCurve,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.25),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: panel == null
            ? const SizedBox.shrink(key: ValueKey<String>('none'))
            : KeyedSubtree(key: ValueKey<String>(key!), child: panel),
      ),
    );
  }

  /// Glass for a surface already sitting inside another glass surface.
  ///
  /// Blur and shadow are dropped: a [BackdropFilter] inside a [BackdropFilter]
  /// rasterizes the layer twice for no visible gain, and the tint alone reads
  /// correctly against the bar behind it. Null when glass is not enabled.
  GlassTheme? get _nestedGlass {
    final GlassTheme? glass = widget.theme.glass;
    if (glass == null) return null;
    return glass.copyWith(blur: 0, elevation: 0, opacity: glass.opacity * 0.55);
  }

  /// Supplies a concrete text style to a surface that is not [Material].
  ///
  /// A [Material] ancestor is what normally installs a [DefaultTextStyle].
  /// Glass surfaces are plain painted boxes, so text inside one would fall
  /// back to [DefaultTextStyle.fallback] and paint oversized glyphs with a
  /// yellow double underline wherever a style does not set a size.
  Widget _glassText(Widget child) => DefaultTextStyle(
    style:
        (Theme.of(context).textTheme.bodyMedium ??
                const TextStyle(fontSize: 14))
            .merge(widget.theme.textStyle),
    child: child,
  );

  /// A packaged chrome surface: glass when opted in, the original flat
  /// container otherwise.
  Widget _chrome({
    required Widget child,
    required double borderRadius,
    required EdgeInsetsGeometry padding,
    Key? key,
  }) {
    final GlassTheme? glass = widget.theme.glass;
    if (glass != null) {
      return GlassContainer(
        key: key,
        theme: glass,
        borderRadius: borderRadius,
        padding: padding,
        child: _glassText(child),
      );
    }
    return DecoratedBox(
      key: key,
      decoration: BoxDecoration(
        color: widget.theme.controlBackgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Padding(padding: padding, child: child),
    );
  }

  Widget _messageCard(String message, {Color? color}) {
    final Widget label = Text(
      message,
      textAlign: TextAlign.center,
      style: widget.theme.textStyle,
    );
    final GlassTheme? glass = widget.theme.glass;
    // An explicit colour is a deliberate override, so it keeps the flat card.
    if (glass != null && color == null) {
      return GlassContainer(
        theme: glass,
        borderRadius: 16,
        padding: const EdgeInsets.all(14),
        child: _glassText(label),
      );
    }
    return Material(
      color: color ?? widget.theme.controlBackgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: Padding(padding: const EdgeInsets.all(14), child: label),
    );
  }

  Rect? _scanWindowFor(BoxConstraints constraints) {
    final overlay = _config.overlay;
    if (!overlay.enabled) return null;
    final size = constraints.biggest;
    if (!size.width.isFinite || !size.height.isFinite) return null;
    final width = overlay.width.clamp(0.0, size.width);
    final height = overlay.height.clamp(0.0, size.height);
    final alignment = overlay.alignment.resolve(Directionality.of(context));
    final left = (size.width - width) / 2 * (1 + alignment.x);
    final top = (size.height - height) / 2 * (1 + alignment.y);
    return Rect.fromLTWH(left, top, width, height);
  }

  Widget _buildInstruction(BuildContext context) {
    final builder = widget.builders.instructionBuilder;
    if (builder != null) {
      return Positioned(
        left: 16,
        right: 16,
        bottom: widget.showControls ? 78 : 16,
        child: Center(
          child: builder(context, _controller, _controller.state.value),
        ),
      );
    }
    return Positioned(
      left: 16,
      right: 16,
      bottom: widget.showControls ? 78 : 16,
      child: Center(
        child: Semantics(
          container: true,
          label: widget.localization.instruction,
          hint: _config.motion.focus.enabled ? widget.localization.focus : null,
          child: ExcludeSemantics(
            child: _chrome(
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Text(
                widget.localization.instruction,
                style: widget.theme.textStyle,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatus(BuildContext context, ScannerState state) {
    if (state == ScannerState.scanning ||
        state == ScannerState.paused ||
        state == ScannerState.stopped) {
      return const SizedBox.shrink();
    }
    final ScannerWidgetBuilder? builder;
    final String message;
    switch (state) {
      case ScannerState.initializing:
        builder = widget.builders.loadingBuilder;
        message = widget.localization.loading;
        break;
      case ScannerState.permissionDenied:
        builder = widget.builders.permissionBuilder;
        message = widget.localization.permission;
        break;
      case ScannerState.error:
        builder = widget.builders.errorBuilder;
        message = widget.localization.error;
        break;
      case ScannerState.idle:
        if (_config.autoStart) return const SizedBox.shrink();
        builder = widget.builders.loadingBuilder;
        message = widget.localization.loading;
        break;
      case ScannerState.scanning:
      case ScannerState.paused:
      case ScannerState.stopped:
      case ScannerState.disposed:
        return const SizedBox.shrink();
    }
    if (builder != null) {
      return Center(child: builder(context, _controller, state));
    }
    return Center(child: _statusCard(state, message));
  }

  /// A status chip that fades and scales in as the scanner changes state.
  Widget _statusCard(ScannerState state, String message) {
    final transition = _config.motion.transition;
    final card = _chrome(
      key: ValueKey<ScannerState>(state),
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (state == ScannerState.initializing) ...<Widget>[
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: widget.theme.primaryColor,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: widget.theme.textStyle,
            ),
          ),
        ],
      ),
    );
    if (!transition.enabled) return card;
    return AnimatedSwitcher(
      duration: transition.controlDuration,
      switchInCurve: transition.controlCurve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: card,
    );
  }

  Widget _buildControls(BuildContext context) {
    final builder = widget.builders.controlsBuilder;
    if (builder != null) {
      return Positioned(
        left: 8,
        right: 8,
        bottom: 8,
        child: builder(context, _controller, _controller.state.value),
      );
    }
    return Positioned(
      left: 8,
      right: 8,
      bottom: 8,
      child: ValueListenableBuilder<ScannerSnapshot>(
        valueListenable: _controller.snapshot,
        builder: (context, snapshot, _) => _chrome(
          borderRadius: widget.theme.controlBorderRadius,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              if (widget.builders.flashlight.visible)
                _flashlightControl(context, snapshot),
              if (widget.builders.cameraSwitch.visible)
                _control(
                  context,
                  'cameraSwitch',
                  widget.builders.cameraSwitch.copyWith(
                    enabled: (snapshot.availableCameras ?? 0) > 1,
                  ),
                  Icons.cameraswitch,
                  widget.localization.switchCamera,
                  _switchCamera,
                ),
              if (snapshot.supportsImageAnalysis &&
                  _config.imagePicker != null &&
                  widget.builders.gallery.visible)
                _control(
                  context,
                  'gallery',
                  widget.builders.gallery,
                  Icons.photo_library,
                  widget.localization.gallery,
                  _pickImage,
                ),
              if (snapshot.supportsZoom && widget.builders.zoom.visible)
                _zoomControl(context, snapshot),
              if (widget.builders.manualEntry.visible)
                _control(
                  context,
                  'manualEntry',
                  widget.builders.manualEntry,
                  Icons.keyboard,
                  widget.localization.manualEntry,
                  _manualEntry,
                ),
              if (widget.onClose != null && widget.builders.close.visible)
                _control(
                  context,
                  'close',
                  widget.builders.close,
                  Icons.close,
                  widget.localization.close,
                  widget.onClose!,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The torch control, animated unless a custom flashlight builder is set.
  Widget _flashlightControl(BuildContext context, ScannerSnapshot snapshot) {
    final style = _style(
      widget.builders.flashlight,
      enabled: widget.builders.flashlight.enabled && snapshot.torchAvailable,
    );
    final builder = widget.builders.flashlightBuilder;
    final label = style.label ?? widget.localization.flashlight;
    final motion = _config.motion;
    final child = builder != null
        ? builder(context, _controller, style, _toggleTorch)
        : motion.isActive(context, reducedMotionOverride: widget.reducedMotion)
        ? ScannerFlashlightButton(
            enabled: style.enabled,
            isOn: snapshot.torchEnabled,
            onPressed: _toggleTorch,
            color: style.color ?? widget.theme.primaryColor,
            glowColor: widget.theme.accentColor,
            iconSize: style.iconSize ?? widget.theme.iconSize,
            size: style.size ?? widget.theme.controlSize,
            padding: style.padding,
            tooltip: label,
            semanticLabel: label,
            onIcon: style.icon ?? Icons.flashlight_on,
            offIcon: style.icon ?? Icons.flashlight_off,
            transition: motion.transition,
            reducedMotion: widget.reducedMotion,
          )
        : IconButton(
            tooltip: label,
            onPressed: style.enabled ? _toggleTorch : null,
            padding: style.padding,
            iconSize: style.iconSize ?? widget.theme.iconSize,
            color: style.color ?? widget.theme.primaryColor,
            constraints: BoxConstraints.tightFor(
              width: style.size ?? widget.theme.controlSize,
              height: style.size ?? widget.theme.controlSize,
            ),
            icon: Icon(
              style.icon ??
                  (snapshot.torchEnabled
                      ? Icons.flashlight_on
                      : Icons.flashlight_off),
            ),
          );
    return Expanded(
      child: Align(
        alignment:
            style.position?.resolve(Directionality.of(context)) ??
            Alignment.center,
        child: child,
      ),
    );
  }

  void _toggleTorch() =>
      unawaited(_controller.toggleTorch().catchError((Object _) {}));

  void _switchCamera() =>
      unawaited(_controller.switchCamera().catchError((Object _) {}));

  ScannerControlStyle _style(ScannerControlStyle style, {bool? enabled}) =>
      ScannerControlStyle(
        visible: style.visible,
        enabled: enabled ?? style.enabled,
        icon: style.icon,
        label: style.label,
        color: style.color,
        iconSize: style.iconSize,
        size: style.size,
        padding: style.padding,
        position: style.position,
      );

  Widget _control(
    BuildContext context,
    String name,
    ScannerControlStyle style,
    IconData defaultIcon,
    String defaultLabel,
    VoidCallback action,
  ) {
    final controlBuilder = switch (name) {
      'flashlight' => widget.builders.flashlightBuilder,
      'cameraSwitch' => widget.builders.cameraSwitchBuilder,
      'gallery' => widget.builders.galleryBuilder,
      'manualEntry' => widget.builders.manualEntryBuilder,
      'close' => widget.builders.closeBuilder,
      _ => null,
    };
    if (controlBuilder != null) {
      return Expanded(
        child: Align(
          alignment:
              style.position?.resolve(Directionality.of(context)) ??
              Alignment.center,
          child: controlBuilder(context, _controller, style, action),
        ),
      );
    }
    final label = style.label ?? defaultLabel;
    final size = style.size ?? widget.theme.controlSize;
    return Expanded(
      child: Align(
        alignment:
            style.position?.resolve(Directionality.of(context)) ??
            Alignment.center,
        child: _nestedGlass == null
            ? IconButton(
                tooltip: label,
                onPressed: style.enabled ? action : null,
                padding: style.padding,
                iconSize: style.iconSize ?? widget.theme.iconSize,
                color: style.color ?? widget.theme.primaryColor,
                icon: Icon(style.icon ?? defaultIcon),
                constraints: BoxConstraints.tightFor(width: size, height: size),
              )
            : GlassIconButton(
                icon: style.icon ?? defaultIcon,
                theme: _nestedGlass!,
                onPressed: style.enabled ? action : null,
                size: size,
                iconSize: style.iconSize ?? widget.theme.iconSize,
                color: style.color,
                tooltip: label,
                semanticLabel: label,
                reducedMotion: widget.reducedMotion,
              ),
      ),
    );
  }

  Widget _zoomControl(BuildContext context, ScannerSnapshot snapshot) {
    final style = widget.builders.zoom;
    final builder = widget.builders.zoomBuilder;
    final child = builder != null
        ? builder(context, _controller, snapshot, style)
        : SizedBox(
            width: 112,
            child: Semantics(
              label: style.label ?? widget.localization.zoom,
              child: Slider(
                value: snapshot.zoom.clamp(0.0, 1.0),
                onChanged: style.enabled && snapshot.isRunning
                    ? (value) => unawaited(
                        _controller.setZoom(value).catchError((Object _) {}),
                      )
                    : null,
                activeColor: style.color ?? widget.theme.accentColor,
                inactiveColor: widget.theme.primaryColor.withValues(alpha: 0.4),
              ),
            ),
          );
    return Expanded(
      child: Align(
        alignment:
            style.position?.resolve(Directionality.of(context)) ??
            Alignment.center,
        child: child,
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = _config.imagePicker;
    if (picker == null) return;
    try {
      final path = await picker();
      if (path == null || path.isEmpty) return;
      if (_config.previewPickedImage && mounted) {
        await GlassImagePreview.show(
          context,
          image: scannerImageFromPath(path),
          theme: widget.theme.glass ?? const GlassTheme(),
          title: widget.localization.imagePreview,
          heroTag: path,
          closeTooltip: widget.localization.closePreview,
          emptyLabel: widget.localization.imagePreviewEmpty,
          errorLabel: widget.localization.imagePreviewError,
          reducedMotion: widget.reducedMotion,
        );
        if (!mounted) return;
      }
      final results = await _controller.scanImage(path);
      if (mounted && results.isEmpty) {
        setState(() => _showEmptyResult = true);
      }
    } catch (_) {
      // The controller exposes the platform failure in its error state.
    }
  }

  Future<void> _manualEntry() async {
    final input = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.localization.manualEntry),
        content: TextField(
          controller: input,
          autofocus: true,
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.localization.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, input.text),
            child: Text(widget.localization.submit),
          ),
        ],
      ),
    );
    input.dispose();
    if (value != null) await _controller.submitCode(value);
  }

  @override
  void dispose() {
    unawaited(_resultSubscription?.cancel());
    if (_ownsController) unawaited(_controller.dispose());
    super.dispose();
  }
}
