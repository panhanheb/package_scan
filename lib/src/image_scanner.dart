import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'controller.dart';
import 'engine.dart';
import 'image_preview.dart';
import 'models.dart';
import 'platform_image.dart';

/// Builds one entry in the result list of a [FlexibleImageScanner].
typedef ScannerImageResultBuilder = Widget Function(
  BuildContext context,
  ScannerResult result,
);

enum _ImageScanStatus { idle, scanning, done, failed }

/// Scans codes from a picked image without ever opening the camera.
///
/// The user picks an image, sees it, and gets every code found in it. Picking
/// is supplied by the application through [imagePicker], so the package needs
/// no picker dependency and no camera permission is requested here.
///
/// Image analysis depends on the engine. Where it is unavailable, such as the
/// default engine on the web, the widget says so and disables picking.
class FlexibleImageScanner extends StatefulWidget {
  const FlexibleImageScanner({
    required this.imagePicker,
    this.onResults,
    this.config = const ScannerConfig(),
    this.engine,
    this.theme = const ScannerThemeData(),
    this.localization = const ScannerLocalization(),
    this.resultBuilder,
    this.title,
    this.showAppBar = true,
    this.backgroundColor = Colors.black,
    this.reducedMotion,
    this.onClose,
    super.key,
  });

  /// Returns the path of the chosen image, or null when cancelled.
  final Future<String?> Function() imagePicker;

  /// Called once per image that contains at least one code. Check
  /// [ScannerResult.isValid] when [ScannerConfig.validator] is set.
  final ValueChanged<List<ScannerResult>>? onResults;

  /// Supplies formats, validation, feedback, and multiple-code behaviour.
  /// Camera, overlay, and result presentation options have no effect, and each
  /// image is scanned afresh regardless of mode and duplicate window.
  final ScannerConfig config;

  /// An engine owned by the caller, who must dispose it. When null, the widget
  /// creates and disposes its own.
  final ScannerEngine? engine;

  final ScannerThemeData theme;
  final ScannerLocalization localization;

  /// Replaces the default presentation of each result.
  final ScannerImageResultBuilder? resultBuilder;

  final String? title;
  final bool showAppBar;
  final Color backgroundColor;

  /// Override the platform reduced-motion setting. Null respects MediaQuery.
  final bool? reducedMotion;
  final VoidCallback? onClose;

  @override
  State<FlexibleImageScanner> createState() => _FlexibleImageScannerState();
}

class _FlexibleImageScannerState extends State<FlexibleImageScanner> {
  late FlexibleScannerController _controller;

  /// The pick and scan in progress, if any.
  Future<void>? _active;
  _ImageScanStatus _status = _ImageScanStatus.idle;
  String? _path;
  List<ScannerResult> _results = const <ScannerResult>[];

  @override
  void initState() {
    super.initState();
    _controller = _createController();
  }

  FlexibleScannerController _createController() => FlexibleScannerController(
    // Continuous mode keeps an accepted code from blocking the next image. A
    // zero window still removes repeats within one image, but lets the same
    // image be scanned again.
    config: widget.config.copyWith(
      mode: ScannerMode.continuous,
      autoStart: false,
      duplicateWindow: Duration.zero,
    ),
    engine: widget.engine,
    ownsEngine: widget.engine == null,
  );

  @override
  void didUpdateWidget(FlexibleImageScanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config == widget.config &&
        oldWidget.engine == widget.engine) {
      return;
    }
    final previous = _controller;
    _controller = _createController();
    // Let a scan that is already running finish on the controller it started
    // with; disposing that one now would report the image as empty.
    final active = _active;
    if (active == null) {
      unawaited(previous.dispose());
    } else {
      unawaited(active.whenComplete(previous.dispose));
    }
  }

  void _pick() {
    if (_active != null) return;
    final run = _pickAndScan(_controller);
    setState(() {
      _active = run;
    });
    unawaited(
      run.whenComplete(() {
        _active = null;
        if (mounted) setState(() {});
      }),
    );
  }

  Future<void> _pickAndScan(FlexibleScannerController controller) async {
    final List<ScannerResult> results;
    try {
      final path = await widget.imagePicker();
      if (!mounted || path == null || path.isEmpty) return;
      setState(() {
        _path = path;
        _results = const <ScannerResult>[];
        _status = _ImageScanStatus.scanning;
      });
      results = await controller.scanImage(path);
    } catch (_) {
      if (mounted) setState(() => _status = _ImageScanStatus.failed);
      return;
    }
    if (!mounted) return;
    setState(() {
      _results = results;
      _status = _ImageScanStatus.done;
    });
    if (results.isNotEmpty) widget.onResults?.call(results);
  }

  void _openPreview(String path) => unawaited(
    ScannerImagePreview.show(
      context,
      image: scannerImageFromPath(path),
      title: widget.localization.imagePreview,
      heroTag: path,
      closeTooltip: widget.localization.closePreview,
      emptyLabel: widget.localization.imagePreviewEmpty,
      errorLabel: widget.localization.imagePreviewError,
      reducedMotion: widget.reducedMotion,
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: widget.backgroundColor,
    appBar: widget.showAppBar
        ? AppBar(
            title: Text(widget.title ?? widget.localization.imageScanTitle),
            backgroundColor: widget.backgroundColor,
            foregroundColor: widget.theme.primaryColor,
            elevation: 0,
            leading: IconButton(
              tooltip: widget.localization.close,
              icon: const Icon(Icons.close),
              onPressed: widget.onClose ?? () => Navigator.maybePop(context),
            ),
          )
        : null,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              ValueListenableBuilder<ScannerSnapshot>(
                valueListenable: _controller.snapshot,
                builder: (context, snapshot, _) {
                  final supported = snapshot.supportsImageAnalysis;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(child: _image()),
                      const SizedBox(height: 16),
                      if (_results.isEmpty)
                        _message(supported)
                      else
                        // Capped rather than flexible, so a short list gives its
                        // spare room to the image and the button stays put.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight * 0.4,
                          ),
                          child: _resultList(),
                        ),
                      const SizedBox(height: 16),
                      Center(child: _pickButton(supported)),
                    ],
                  );
                },
              ),
        ),
      ),
    ),
  );

  Widget _image() {
    final path = _path;
    final image = AnimatedImageSwitcher(
      image: path == null ? null : scannerImageFromPath(path),
      heroTag: path,
      reducedMotion: widget.reducedMotion,
      emptyBuilder: (context) => Center(
        child: Icon(
          Icons.image_search,
          size: 72,
          color: widget.theme.primaryColor.withValues(alpha: 0.4),
        ),
      ),
      errorBuilder: (context, _) => Center(
        child: Text(
          widget.localization.imagePreviewError,
          textAlign: TextAlign.center,
          style: widget.theme.textStyle,
        ),
      ),
    );
    if (path == null) return image;
    return Semantics(
      button: true,
      label: widget.localization.imagePreview,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openPreview(path),
        child: image,
      ),
    );
  }

  Widget _message(bool supported) {
    final text = widget.localization;
    final isError = !supported || _status == _ImageScanStatus.failed;
    final label = !supported
        ? text.imageScanUnsupported
        : switch (_status) {
            _ImageScanStatus.idle => text.imageScanInstruction,
            _ImageScanStatus.scanning => text.imageScanning,
            _ImageScanStatus.done => text.emptyResult,
            _ImageScanStatus.failed => text.imageScanError,
          };
    return Semantics(
      liveRegion: true,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: isError
            ? widget.theme.textStyle.copyWith(color: widget.theme.errorColor)
            : widget.theme.textStyle,
      ),
    );
  }

  Widget _resultList() => ListView.separated(
    shrinkWrap: true,
    itemCount: _results.length,
    separatorBuilder: (_, _) => const SizedBox(height: 8),
    itemBuilder: (context, index) {
      final result = _results[index];
      return widget.resultBuilder?.call(context, result) ?? _result(result);
    },
  );

  Widget _result(ScannerResult result) {
    final theme = widget.theme;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          result.isValid
              ? widget.localization.success
              : widget.localization.invalid,
          style: theme.textStyle.copyWith(
            color: result.isValid ? theme.successColor : theme.errorColor,
          ),
        ),
        const SizedBox(height: 4),
        SelectableText(result.value, style: theme.textStyle),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(padding: const EdgeInsets.all(12), child: content),
    );
  }

  Widget _pickButton(bool supported) {
    final onPressed = supported && _active == null ? _pick : null;
    final label = _path == null
        ? widget.localization.pickImage
        : widget.localization.pickAnotherImage;
    final accent = widget.theme.accentColor;
    final onAccent =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: onAccent,
        disabledBackgroundColor: accent.withValues(alpha: 0.3),
        disabledForegroundColor: widget.theme.primaryColor.withValues(
          alpha: 0.6,
        ),
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.photo_library_outlined),
      label: Text(label),
    );
  }

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }
}
