import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'controller.dart';
import 'engine.dart';
import 'models.dart';
import 'overlay.dart';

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
  final VoidCallback? onClose;

  @override
  State<FlexibleScannerView> createState() => _FlexibleScannerViewState();
}

class _FlexibleScannerViewState extends State<FlexibleScannerView> {
  late FlexibleScannerController _controller;
  late bool _ownsController;
  StreamSubscription<ScannerResult>? _resultSubscription;
  ScannerResult? _lastResult;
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
          showModalBottomSheet<void>(
            context: context,
            builder: (context) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _resultWidget(result),
              ),
            ),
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.localization.success,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        SelectableText(result.value),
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
        final cameraBuilder = widget.builders.cameraBuilder;
        final camera = cameraBuilder == null
            ? _controller.engine.buildCameraView(
                scanWindow: _controller.snapshot.value.supportsScanWindow
                    ? _config.scanWindow ?? _scanWindowFor(constraints)
                    : null,
              )
            : cameraBuilder(
                context,
                _controller.engine,
                _controller,
                constraints,
              );
        final overlayBuilder = widget.builders.overlayBuilder;
        final overlay = overlayBuilder == null
            ? ScannerOverlay(config: _config.overlay)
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
            if (_config.overlay.enabled) animatedOverlay,
            if (widget.showInstructions) _buildInstruction(context),
            if (widget.showControls) _buildControls(context),
            ValueListenableBuilder<ScannerState>(
              valueListenable: _controller.state,
              builder: (context, state, _) => _buildStatus(context, state),
            ),
            if (_showResult && _lastResult != null)
              Positioned(
                left: 20,
                right: 20,
                bottom: widget.showControls ? 90 : 20,
                child: Material(
                  color: widget.theme.controlBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: _resultWidget(_lastResult!),
                  ),
                ),
              ),
            if (_lastResult case final result? when !result.isValid)
              Positioned(
                left: 20,
                right: 20,
                bottom: widget.showControls ? 90 : 20,
                child: Material(
                  color: Colors.red.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      widget.localization.invalid,
                      style: widget.theme.textStyle,
                    ),
                  ),
                ),
              ),
            if (_showEmptyResult)
              Positioned(
                left: 20,
                right: 20,
                bottom: widget.showControls ? 90 : 20,
                child: Material(
                  color: widget.theme.controlBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      widget.localization.emptyResult,
                      textAlign: TextAlign.center,
                      style: widget.theme.textStyle,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
    return widget.safeArea ? SafeArea(child: body) : body;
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
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.theme.controlBackgroundColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Text(
              widget.localization.instruction,
              style: widget.theme.textStyle,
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
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: widget.theme.controlBackgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: widget.theme.textStyle,
        ),
      ),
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
        builder: (context, snapshot, _) => Material(
          color: widget.theme.controlBackgroundColor,
          borderRadius: BorderRadius.circular(32),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                if (_style(
                  widget.builders.flashlight,
                  enabled: snapshot.torchAvailable,
                ).visible)
                  _control(
                    context,
                    'flashlight',
                    _style(
                      widget.builders.flashlight,
                      enabled: snapshot.torchAvailable,
                    ),
                    snapshot.torchEnabled
                        ? Icons.flashlight_on
                        : Icons.flashlight_off,
                    widget.localization.flashlight,
                    _controller.toggleTorch,
                  ),
                if (widget.builders.cameraSwitch.visible)
                  _control(
                    context,
                    'cameraSwitch',
                    widget.builders.cameraSwitch.copyWith(
                      enabled: (snapshot.availableCameras ?? 0) > 1,
                    ),
                    Icons.cameraswitch,
                    widget.localization.switchCamera,
                    _controller.switchCamera,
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
      ),
    );
  }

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
        child: IconButton(
          tooltip: label,
          onPressed: style.enabled ? action : null,
          padding: style.padding,
          iconSize: style.iconSize ?? widget.theme.iconSize,
          color: style.color ?? widget.theme.primaryColor,
          icon: Icon(style.icon ?? defaultIcon),
          constraints: BoxConstraints.tightFor(width: size, height: size),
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
                    ? (value) => _controller.setZoom(value)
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
