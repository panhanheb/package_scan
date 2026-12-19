import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'catalog.dart';

/// Runs one [ScannerDemo] with the packaged scanner UI.
///
/// The page owns its controller, so it is disposed here and never by the
/// widgets it is handed to.
class DemoPage extends StatefulWidget {
  const DemoPage({required this.demo, super.key});

  final ScannerDemo demo;

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  /// Scan frames cycled through by the mode-transition demo.
  static const List<(String, double, double, ScannerOverlayShape)> _frames = [
    ('QR', 260, 260, ScannerOverlayShape.roundedRectangle),
    ('Barcode', 320, 150, ScannerOverlayShape.rectangle),
    ('Document', 330, 230, ScannerOverlayShape.roundedRectangle),
    ('Round', 250, 250, ScannerOverlayShape.circle),
  ];

  late final ScannerConfig _config = widget.demo.buildConfig();
  late final FlexibleScannerController _controller = FlexibleScannerController(
    config: _config,
  );
  late final StreamSubscription<ScannerResult> _results;
  int _frameIndex = 0;

  bool get _isModeTransition => widget.demo == ScannerDemo.modeTransition;

  @override
  void initState() {
    super.initState();
    _results = _controller.results.listen((result) {
      if (!mounted || !result.isValid) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Scanned a ${result.format.name} code'),
          ),
        );
    });
  }

  /// The live overlay configuration, which the mode-transition demo changes.
  ScannerOverlayConfig get _overlay {
    if (!_isModeTransition) return _config.overlay;
    final (_, double width, double height, ScannerOverlayShape shape) =
        _frames[_frameIndex];
    return _config.overlay.copyWith(width: width, height: height, shape: shape);
  }

  @override
  Widget build(BuildContext context) => FlexibleScanner(
    controller: _controller,
    title: widget.demo.title,
    theme: const ScannerThemeData(
      accentColor: exampleAccent,
      successColor: exampleAccent,
      detectionColor: exampleAccent,
      controlBackgroundColor: Color(0x99000000),
    ),
    localization: const ScannerLocalization(
      instruction: 'Hold a code inside the frame',
    ),
    reducedMotion: widget.demo == ScannerDemo.reducedMotion ? true : null,
    builders: ScannerBuilders(
      // Rebuilt from `_overlay` so the mode-transition demo can morph the
      // frame while the camera keeps running.
      overlayBuilder: (context, constraints, state) => ScannerAnimatedOverlay(
        config: _overlay,
        transition: _config.motion.transition,
      ),
      layoutBuilder: widget.demo == ScannerDemo.headless
          ? (context, controller, state) => _HeadlessLayout(
              controller: controller,
              state: state,
              onClose: () => Navigator.maybePop(context),
            )
          : null,
      controlsBuilder: _isModeTransition
          ? (context, controller, state) => _FrameSwitcher(
              labels: <String>[for (final frame in _frames) frame.$1],
              index: _frameIndex,
              onChanged: (index) => setState(() => _frameIndex = index),
            )
          : null,
    ),
    onClose: () => Navigator.maybePop(context),
  );

  @override
  void dispose() {
    unawaited(_results.cancel());
    unawaited(_controller.dispose());
    super.dispose();
  }
}

/// Segmented control that morphs the scan frame between modes.
class _FrameSwitcher extends StatelessWidget {
  const _FrameSwitcher({
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.black.withValues(alpha: 0.6),
    borderRadius: BorderRadius.circular(30),
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          foregroundColor: Colors.white,
          selectedForegroundColor: Colors.black,
          selectedBackgroundColor: exampleAccent,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
        ),
        segments: <ButtonSegment<int>>[
          for (var i = 0; i < labels.length; i++)
            ButtonSegment<int>(value: i, label: Text(labels[i])),
        ],
        selected: <int>{index},
        onSelectionChanged: (selection) => onChanged(selection.first),
      ),
    ),
  );
}

/// A fully custom layout built directly on the engine preview.
class _HeadlessLayout extends StatelessWidget {
  const _HeadlessLayout({
    required this.controller,
    required this.state,
    required this.onClose,
  });

  static const Color _accent = Colors.cyanAccent;

  final FlexibleScannerController controller;
  final ScannerState state;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      ScannerFocusReticle(
        config: const ScannerFocusAnimationConfig(enabled: true),
        onFocusRequest: (point) => unawaited(
          controller.setFocusPoint(point).catchError((Object _) {}),
        ),
        child: controller.engine.buildCameraView(),
      ),
      IgnorePointer(
        child: ScannerDetectionBoxes(
          detections: controller.detections,
          config: const ScannerDetectionBoxConfig(
            enabled: true,
            style: ScannerDetectionBoxStyle.polygon,
            color: _accent,
            fillColor: Color(0x2200E5FF),
            glowRadius: 8,
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 28,
        child: Column(
          children: <Widget>[
            Text(
              state == ScannerState.scanning
                  ? 'Custom camera UI is active'
                  : 'Preparing scanner…',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<ScannerSnapshot>(
              valueListenable: controller.snapshot,
              builder: (context, snapshot, _) => ScannerFlashlightButton(
                enabled: snapshot.torchAvailable,
                isOn: snapshot.torchEnabled,
                onPressed: () => unawaited(
                  controller.toggleTorch().catchError((Object _) {}),
                ),
                glowColor: _accent,
                tooltip: 'Toggle flashlight',
              ),
            ),
          ],
        ),
      ),
      Positioned(
        top: 8,
        left: 8,
        child: IconButton(
          tooltip: 'Close scanner',
          color: Colors.white,
          onPressed: onClose,
          icon: const Icon(Icons.close),
        ),
      ),
    ],
  );
}
