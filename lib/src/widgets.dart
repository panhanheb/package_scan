import 'dart:async';

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'animation.dart';
import 'config.dart';
import 'controller.dart';
import 'engine.dart';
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

/// Full-screen scanner with the camera on a rounded card, a title and close
/// button over it, and labelled flash and upload buttons on a bar beneath.
///
/// The upload button appears when [ScannerConfig.imagePicker] is set and the
/// engine can analyze images. Labels, icons, and visibility of the two buttons
/// follow [ScannerBuilders.flashlight] and [ScannerBuilders.gallery].
class ScannerCardScreen extends StatefulWidget {
  const ScannerCardScreen({
    this.controller,
    this.config = const ScannerConfig(overlay: defaultOverlay),
    this.builders = const ScannerBuilders(),
    this.theme = const ScannerThemeData(),
    this.localization = const ScannerLocalization(),
    this.title,
    this.backgroundColor = Colors.black,
    this.buttonColor = const Color(0xFF262626),
    this.cardRadius = 34,
    this.previewFit = BoxFit.cover,
    this.reducedMotion,
    this.onClose,
    super.key,
  });

  /// The curved, undimmed frame this screen is designed around. Pass it to
  /// [ScannerConfig.overlay] when supplying a config or controller.
  static const ScannerOverlayConfig defaultOverlay = ScannerOverlayConfig(
    width: 241,
    height: 241,
    alignment: Alignment(0, 0.2),
    borderWidth: 4,
    cornerRadius: 28,
    cornerLength: 45,
    roundedCorners: true,
    opacity: 0,
  );

  final FlexibleScannerController? controller;

  /// Used when this widget creates its own controller.
  final ScannerConfig config;
  final ScannerBuilders builders;
  final ScannerThemeData theme;
  final ScannerLocalization localization;
  final String? title;
  final Color backgroundColor;
  final Color buttonColor;

  /// Radius of the camera card's bottom corners.
  final double cardRadius;
  final BoxFit previewFit;

  /// Override the platform reduced-motion setting. Null respects MediaQuery.
  final bool? reducedMotion;
  final VoidCallback? onClose;

  @override
  State<ScannerCardScreen> createState() => _ScannerCardScreenState();
}

class _ScannerCardScreenState extends State<ScannerCardScreen> {
  final GlobalKey<_FlexibleScannerViewState> _view =
      GlobalKey<_FlexibleScannerViewState>();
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
  void didUpdateWidget(covariant ScannerCardScreen oldWidget) {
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

  void _close() {
    final onClose = widget.onClose;
    if (onClose != null) {
      onClose();
    } else {
      unawaited(Navigator.maybePop(context));
    }
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Material(
      color: widget.backgroundColor,
      child: Column(
        children: <Widget>[
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(widget.cardRadius),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  FlexibleScannerView(
                    key: _view,
                    controller: _controller,
                    builders: widget.builders,
                    theme: widget.theme,
                    localization: widget.localization,
                    safeArea: false,
                    showControls: false,
                    showInstructions: false,
                    previewFit: widget.previewFit,
                    reducedMotion: widget.reducedMotion,
                    onClose: _close,
                  ),
                  Align(alignment: Alignment.topCenter, child: _header()),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: ValueListenableBuilder<ScannerSnapshot>(
                valueListenable: _controller.snapshot,
                builder: (context, snapshot, _) => _bar(snapshot),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _header() => SafeArea(
    bottom: false,
    child: SizedBox(
      height: 48,
      child: NavigationToolbar(
        middle: Text(
          widget.title ?? widget.localization.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ).merge(widget.theme.textStyle),
        ),
        trailing: Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: IconButton(
            tooltip: widget.localization.close,
            color: widget.theme.primaryColor,
            icon: const Icon(Icons.close),
            onPressed: _close,
          ),
        ),
      ),
    ),
  );

  Widget _bar(ScannerSnapshot snapshot) {
    final flash = widget.builders.flashlight;
    final gallery = widget.builders.gallery;
    final buttons = <Widget>[
      if (flash.visible)
        _button(
          style: flash,
          icon: Icons.flashlight_on_outlined,
          label: widget.localization.flashButton,
          selected: snapshot.torchEnabled,
          onPressed: snapshot.torchAvailable
              ? () => unawaited(
                  _controller.toggleTorch().catchError((Object _) {}),
                )
              : null,
        ),
      if (gallery.visible &&
          snapshot.supportsImageAnalysis &&
          _controller.config.imagePicker != null)
        _button(
          style: gallery,
          icon: Icons.photo_library_outlined,
          label: widget.localization.uploadImage,
          onPressed: () => unawaited(_view.currentState?._pickImage()),
        ),
    ];
    return Row(
      children: <Widget>[
        for (var i = 0; i < buttons.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 40),
          Expanded(child: buttons[i]),
        ],
      ],
    );
  }

  /// A pill button. [selected] is null for a plain action and inverts the
  /// colours of a toggle that is on.
  Widget _button({
    required ScannerControlStyle style,
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    bool? selected,
  }) {
    final on = selected ?? false;
    final foreground = on
        ? widget.buttonColor
        : style.color ?? widget.theme.primaryColor;
    return MergeSemantics(
      child: Semantics(
        toggled: selected,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            backgroundColor: on
                ? widget.theme.primaryColor
                : widget.buttonColor,
            foregroundColor: foreground,
            disabledBackgroundColor: widget.buttonColor,
            disabledForegroundColor: widget.theme.primaryColor.withValues(
              alpha: 0.38,
            ),
            minimumSize: Size.fromHeight(style.size ?? 44),
            padding: style.padding,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            // Built on the ambient style: a bare one would drop the
            // application's font family.
            textStyle:
                (Theme.of(context).textTheme.labelLarge ?? const TextStyle())
                    .copyWith(fontSize: 13, fontWeight: FontWeight.w500)
                    .merge(widget.theme.textStyle),
          ),
          onPressed: style.enabled ? onPressed : null,
          icon: Icon(style.icon ?? icon, size: style.iconSize ?? 18),
          label: Text(
            style.label ?? label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    if (_ownsController) unawaited(_controller.dispose());
    super.dispose();
  }
}

/// One zoom choice on a [ScannerCaptureScreen].
@immutable
class ScannerZoomPreset {
  const ScannerZoomPreset({required this.label, required this.zoom})
    : assert(zoom >= 0 && zoom <= 1, 'zoom must be between 0 and 1');

  final String label;

  /// Normalized zoom from 0, the widest view, to 1. The magnification this
  /// gives depends on the device, so avoid labels that promise an exact one.
  final double zoom;
}

/// Full-screen scanner laid out like a camera app: a flash switch on top, and
/// zoom choices, a shutter, and import and manual entry buttons underneath.
///
/// With [ScannerConfig.manualCapture] set, as in [defaultConfig], codes are
/// accepted only when the shutter is pressed. Without it the shutter is hidden
/// and codes are accepted as soon as they are seen. The shutter accepts the
/// code in view; it does not save a photo.
///
/// Buttons the device or configuration cannot support are hidden or disabled.
/// Icons, labels, and visibility follow the control styles in
/// [ScannerBuilders].
class ScannerCaptureScreen extends StatefulWidget {
  const ScannerCaptureScreen({
    this.controller,
    this.config = defaultConfig,
    this.builders = const ScannerBuilders(),
    this.theme = const ScannerThemeData(),
    this.localization = const ScannerLocalization(),
    this.title,
    this.description,
    this.zoomPresets,
    this.backgroundColor = Colors.black,
    this.previewFit = BoxFit.cover,
    this.reducedMotion,
    this.onClose,
    super.key,
  });

  /// The curved frame and scan line this screen is designed around.
  static const ScannerOverlayConfig defaultOverlay = ScannerOverlayConfig(
    width: 264,
    height: 264,
    alignment: Alignment(0, -0.25),
    borderWidth: 5,
    cornerRadius: 26,
    cornerLength: 46,
    roundedCorners: true,
    opacity: 0,
    animation: ScannerAnimationConfig(
      enabled: true,
      style: ScannerAnimationStyle.verticalLaser,
      color: Colors.white,
      thickness: 3,
      duration: Duration(milliseconds: 2200),
    ),
  );

  /// Scans when the shutter is pressed. Start from this with
  /// [ScannerConfig.copyWith] to add an image picker or a validator.
  static const ScannerConfig defaultConfig = ScannerConfig(
    manualCapture: true,
    overlay: defaultOverlay,
  );

  final FlexibleScannerController? controller;

  /// Used when this widget creates its own controller.
  final ScannerConfig config;
  final ScannerBuilders builders;
  final ScannerThemeData theme;
  final ScannerLocalization localization;

  /// Falls back to [ScannerLocalization.title].
  final String? title;

  /// Falls back to [ScannerLocalization.captureInstruction], or to
  /// [ScannerLocalization.instruction] without a shutter.
  final String? description;

  /// Zoom choices. Null offers a wide and a close view; empty hides them.
  final List<ScannerZoomPreset>? zoomPresets;
  final Color backgroundColor;
  final BoxFit previewFit;

  /// Override the platform reduced-motion setting. Null respects MediaQuery.
  final bool? reducedMotion;
  final VoidCallback? onClose;

  @override
  State<ScannerCaptureScreen> createState() => _ScannerCaptureScreenState();
}

class _ScannerCaptureScreenState extends State<ScannerCaptureScreen> {
  final GlobalKey<_FlexibleScannerViewState> _view =
      GlobalKey<_FlexibleScannerViewState>();
  late FlexibleScannerController _controller;
  late bool _ownsController;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? FlexibleScannerController(config: widget.config);
  }

  @override
  void didUpdateWidget(covariant ScannerCaptureScreen oldWidget) {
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

  void _close() {
    final onClose = widget.onClose;
    if (onClose != null) {
      onClose();
    } else {
      unawaited(Navigator.maybePop(context));
    }
  }

  Future<void> _capture() async {
    if (_capturing) return;
    setState(() => _capturing = true);
    await _view.currentState?._capture();
    if (mounted) setState(() => _capturing = false);
  }

  /// Text in the application's own font family.
  TextStyle _text(double size, FontWeight weight) =>
      (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
          .copyWith(fontSize: size, fontWeight: weight)
          .merge(widget.theme.textStyle);

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Material(
      color: widget.backgroundColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Room for the frame matters more than the text on a short screen.
          final showText = constraints.maxHeight >= 600;
          final textHeight = MediaQuery.textScalerOf(context).scale(60);
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              FlexibleScannerView(
                key: _view,
                controller: _controller,
                builders: widget.builders,
                theme: widget.theme,
                localization: widget.localization,
                safeArea: false,
                showControls: false,
                showInstructions: false,
                messageInset:
                    MediaQuery.paddingOf(context).bottom +
                    176 +
                    (showText ? textHeight : 0),
                previewFit: widget.previewFit,
                reducedMotion: widget.reducedMotion,
                onClose: _close,
              ),
              if (_controller.config.overlay.enabled &&
                  widget.builders.overlayBuilder == null)
                _frameLine(),
              ValueListenableBuilder<ScannerSnapshot>(
                valueListenable: _controller.snapshot,
                builder: (context, snapshot, _) => Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _topBar(snapshot),
                    _bottomBar(snapshot, showText),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  /// A faint line joining the corner marks.
  Widget _frameLine() {
    final overlay = _controller.config.overlay;
    return IgnorePointer(
      child: ScannerOverlay(
        config: overlay.copyWith(
          borderStyle: ScannerOverlayBorderStyle.full,
          borderColor: overlay.borderColor.withValues(alpha: 0.28),
          borderWidth: 2,
          opacity: 0,
          frameGlowRadius: 0,
          clearBorderGradient: true,
          animation: const ScannerAnimationConfig(),
        ),
      ),
    );
  }

  Widget _topBar(ScannerSnapshot snapshot) {
    final flash = widget.builders.flashlight;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(
          children: <Widget>[
            if (flash.visible)
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _flashSwitch(flash, snapshot),
                ),
              )
            else
              const Spacer(),
            if (widget.builders.close.visible)
              IconButton(
                tooltip:
                    widget.builders.close.label ?? widget.localization.close,
                style: IconButton.styleFrom(
                  backgroundColor: widget.theme.controlBackgroundColor,
                  foregroundColor: widget.theme.primaryColor,
                ),
                icon: Icon(widget.builders.close.icon ?? Icons.close_rounded),
                onPressed: _close,
              ),
          ],
        ),
      ),
    );
  }

  Widget _flashSwitch(ScannerControlStyle style, ScannerSnapshot snapshot) {
    final enabled = style.enabled && snapshot.torchAvailable;
    void set(bool on) {
      if (on == snapshot.torchEnabled) return;
      unawaited(_controller.toggleTorch().catchError((Object _) {}));
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: widget.theme.controlBackgroundColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
            child: Icon(
              style.icon ?? Icons.bolt_rounded,
              size: 20,
              color: style.color ?? widget.theme.primaryColor,
              semanticLabel: style.label ?? widget.localization.flashButton,
            ),
          ),
          for (final on in <bool>[true, false])
            Flexible(
              child: _choice(
                label: on
                    ? widget.localization.flashOn
                    : widget.localization.flashOff,
                selected:
                    snapshot.torchAvailable && snapshot.torchEnabled == on,
                onTap: enabled ? () => set(on) : null,
              ),
            ),
        ],
      ),
    );
  }

  /// One option of the flash or zoom row. The selected one is filled.
  Widget _choice({
    required String label,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    final foreground = selected
        ? ThemeData.estimateBrightnessForColor(widget.theme.primaryColor) ==
                  Brightness.dark
              ? Colors.white
              : Colors.black
        : widget.theme.primaryColor;
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: foreground,
            disabledForegroundColor: widget.theme.primaryColor.withValues(
              alpha: 0.45,
            ),
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          onPressed: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? widget.theme.primaryColor : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _text(
                  13,
                  FontWeight.w600,
                ).copyWith(color: onTap == null ? null : foreground),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(ScannerSnapshot snapshot, bool showText) {
    final text = widget.localization;
    final manual = _controller.config.manualCapture;
    final gallery = widget.builders.gallery;
    final entry = widget.builders.manualEntry;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0x00000000), Color(0xB3000000)],
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showText) ...<Widget>[
                Text(
                  widget.title ?? text.title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(17, FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.description ??
                      (manual ? text.captureInstruction : text.instruction),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _text(13, FontWeight.w400),
                ),
                const SizedBox(height: 6),
              ],
              _zoomRow(snapshot),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Expanded(
                    child:
                        gallery.visible &&
                            snapshot.supportsImageAnalysis &&
                            _controller.config.imagePicker != null
                        ? _action(
                            style: gallery,
                            icon: Icons.add_photo_alternate_outlined,
                            label: text.importImage,
                            onPressed: () =>
                                unawaited(_view.currentState?._pickImage()),
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox.square(
                    dimension: 76,
                    child: manual ? _shutter(snapshot.isRunning) : null,
                  ),
                  Expanded(
                    child: entry.visible
                        ? _action(
                            style: entry,
                            icon: Icons.keyboard_outlined,
                            label: text.enterCode,
                            onPressed: () =>
                                unawaited(_view.currentState?._manualEntry()),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _zoomRow(ScannerSnapshot snapshot) {
    final presets =
        widget.zoomPresets ??
        <ScannerZoomPreset>[
          ScannerZoomPreset(label: widget.localization.zoomWide, zoom: 0),
          ScannerZoomPreset(label: widget.localization.zoomClose, zoom: 0.3),
        ];
    if (!widget.builders.zoom.visible ||
        !snapshot.supportsZoom ||
        presets.isEmpty) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (final preset in presets)
          Flexible(
            child: _choice(
              label: preset.label,
              selected: (snapshot.zoom - preset.zoom).abs() < 0.02,
              onTap: widget.builders.zoom.enabled && snapshot.isRunning
                  ? () => unawaited(
                      _controller
                          .setZoom(preset.zoom)
                          .catchError((Object _) {}),
                    )
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _shutter(bool running) {
    final enabled = running && !_capturing;
    final color = widget.theme.primaryColor.withValues(
      alpha: running ? 1 : 0.45,
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.localization.capture,
      child: Material(
        color: Colors.transparent,
        shape: CircleBorder(side: BorderSide(color: color, width: 4)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? () => unawaited(_capture()) : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );
  }

  Widget _action({
    required ScannerControlStyle style,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) => TextButton(
    style: TextButton.styleFrom(
      foregroundColor: style.color ?? widget.theme.primaryColor,
      disabledForegroundColor: widget.theme.primaryColor.withValues(
        alpha: 0.45,
      ),
      padding: style.padding,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    onPressed: style.enabled ? onPressed : null,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: style.size ?? 44,
          height: style.size ?? 44,
          decoration: BoxDecoration(
            color: widget.theme.controlBackgroundColor,
            shape: BoxShape.circle,
          ),
          child: Icon(style.icon ?? icon, size: style.iconSize ?? 22),
        ),
        const SizedBox(height: 6),
        Text(
          style.label ?? label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _text(13, FontWeight.w500),
        ),
      ],
    ),
  );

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
    this.messageInset,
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

  /// Distance of result and error messages from the bottom edge. Null leaves
  /// room for the packaged controls when they are shown.
  final double? messageInset;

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

  /// Set while the shutter found nothing. Clears itself.
  Timer? _captureEmptyTimer;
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
      _clearCaptureEmpty();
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
    if (_captureEmptyTimer != null) {
      panel = _messageCard(widget.localization.captureEmpty);
      key = 'capture-empty';
    } else if (_showEmptyResult) {
      panel = _messageCard(widget.localization.emptyResult);
      key = 'empty';
    } else if (last != null && !last.isValid) {
      panel = _messageCard(
        widget.localization.invalid,
        color: widget.theme.errorColor.withValues(alpha: 0.92),
      );
      key = 'invalid';
    } else if (_showResult && last != null) {
      panel = Material(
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
      bottom: widget.messageInset ?? (widget.showControls ? 90 : 20),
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

  /// A packaged chrome surface.
  Widget _chrome({
    required Widget child,
    required double borderRadius,
    required EdgeInsetsGeometry padding,
    Key? key,
  }) {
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

  void _clearCaptureEmpty() {
    _captureEmptyTimer?.cancel();
    _captureEmptyTimer = null;
  }

  /// Accepts the code in view, or says briefly that there is none.
  Future<void> _capture() async {
    try {
      final results = await _controller.capture();
      if (!mounted) return;
      setState(() {
        _clearCaptureEmpty();
        if (results.isNotEmpty) return;
        _captureEmptyTimer = Timer(const Duration(seconds: 2), () {
          if (mounted) setState(_clearCaptureEmpty);
        });
      });
    } catch (_) {
      // The controller exposes the failure in its error state.
    }
  }

  Future<void> _pickImage() async {
    final picker = _config.imagePicker;
    if (picker == null) return;
    try {
      final path = await picker();
      if (path == null || path.isEmpty) return;
      if (_config.previewPickedImage && mounted) {
        await ScannerImagePreview.show(
          context,
          image: scannerImageFromPath(path),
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
    final value = await showDialog<String>(
      context: context,
      builder: (context) =>
          _ManualEntryDialog(localization: widget.localization),
    );
    if (value == null || !mounted) return;
    try {
      await _controller.submitCode(value);
    } catch (_) {
      // The controller exposes the failure in its error state.
    }
  }

  @override
  void dispose() {
    _captureEmptyTimer?.cancel();
    unawaited(_resultSubscription?.cancel());
    if (_ownsController) unawaited(_controller.dispose());
    super.dispose();
  }
}

/// Asks for a code. Owns its text controller, which has to outlive the closing
/// animation of the dialog.
class _ManualEntryDialog extends StatefulWidget {
  const _ManualEntryDialog({required this.localization});

  final ScannerLocalization localization;

  @override
  State<_ManualEntryDialog> createState() => _ManualEntryDialogState();
}

class _ManualEntryDialogState extends State<_ManualEntryDialog> {
  final TextEditingController _input = TextEditingController();

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.localization.manualEntry),
    content: TextField(
      controller: _input,
      autofocus: true,
      onSubmitted: (value) => Navigator.pop(context, value),
    ),
    actions: <Widget>[
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.localization.cancel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _input.text),
        child: Text(widget.localization.submit),
      ),
    ],
  );

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }
}
