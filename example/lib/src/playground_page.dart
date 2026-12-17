import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'catalog.dart';

/// Interactive playground for every animation knob the package exposes.
///
/// Builds its own layout so the controls can sit over a live camera preview
/// while the overlay, detection boxes, and success animation keep running.
class PlaygroundPage extends StatefulWidget {
  const PlaygroundPage({super.key});

  @override
  State<PlaygroundPage> createState() => _PlaygroundPageState();
}

class _PlaygroundPageState extends State<PlaygroundPage> {
  static const List<(String, Color)> _accents = <(String, Color)>[
    ('Mint', Color(0xFF69F0AE)),
    ('Cyan', Color(0xFF18FFFF)),
    ('Amber', Color(0xFFFFD54F)),
    ('Pink', Color(0xFFFF4081)),
    ('White', Colors.white),
  ];

  late final FlexibleScannerController _controller = FlexibleScannerController(
    config: const ScannerConfig(
      mode: ScannerMode.continuous,
      duplicateWindow: Duration(seconds: 2),
      resultPresentation: ScannerResultPresentation.none,
    ),
  );
  late final StreamSubscription<ScannerResult> _results;

  Color _accent = exampleAccent;
  ScannerAnimationStyle _style = ScannerAnimationStyle.gradientSweep;
  ScannerLaserDirection _direction = ScannerLaserDirection.topToBottom;
  ScannerOverlayShape _shape = ScannerOverlayShape.roundedRectangle;
  ScannerOverlayBorderStyle _borderStyle = ScannerOverlayBorderStyle.corners;
  ScannerDetectionBoxStyle _boxStyle = ScannerDetectionBoxStyle.rounded;
  double _frameWidth = 280;
  double _frameHeight = 230;
  double _borderWidth = 3;
  double _opacity = 0.62;
  double _speed = 2.0;
  double _glow = 8;
  bool _bounce = false;
  bool _detectionBoxes = true;
  bool _focusReticle = true;
  bool _successAnimation = true;
  bool _motionEnabled = true;
  bool _controlsExpanded = true;
  ScannerResult? _success;

  @override
  void initState() {
    super.initState();
    _results = _controller.results.listen((result) {
      if (mounted && result.isValid) setState(() => _success = result);
    });
  }

  ScannerOverlayConfig get _overlay => ScannerOverlayConfig(
    width: _frameWidth,
    height: _frameHeight,
    shape: _shape,
    borderStyle: _borderStyle,
    borderColor: _accent,
    borderWidth: _borderWidth,
    opacity: _opacity,
    cornerRadius: 20,
    cornerLength: 32,
    frameGlowColor: _accent,
    frameGlowRadius: _glow,
    animation: ScannerAnimationConfig(
      enabled: _style != ScannerAnimationStyle.none,
      style: _style,
      color: _accent,
      direction: _direction,
      bounce: _bounce,
      duration: Duration(milliseconds: (_speed * 1000).round()),
      glowRadius: _glow,
      trailExtent: _style == ScannerAnimationStyle.verticalLaser ? 44 : 0,
      sweepExtent: 70,
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      title: const Text('Animation playground'),
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      actions: <Widget>[
        IconButton(
          tooltip: _controlsExpanded ? 'Hide controls' : 'Show controls',
          onPressed: () =>
              setState(() => _controlsExpanded = !_controlsExpanded),
          icon: Icon(_controlsExpanded ? Icons.expand_less : Icons.tune),
        ),
      ],
    ),
    body: FlexibleScannerView(
      controller: _controller,
      showControls: false,
      showInstructions: false,
      reducedMotion: _motionEnabled ? null : true,
      builders: ScannerBuilders(
        layoutBuilder: (context, controller, state) =>
            _buildLayout(controller, state),
      ),
    ),
  );

  Widget _buildLayout(
    FlexibleScannerController controller,
    ScannerState state,
  ) {
    final motion = ScannerMotionConfig(
      enabled: _motionEnabled,
      detectionBox: ScannerDetectionBoxConfig(
        enabled: _detectionBoxes,
        style: _boxStyle,
        color: _accent,
        fillColor: _accent.withValues(alpha: 0.14),
        glowRadius: _glow / 2,
      ),
      success: ScannerSuccessAnimationConfig(
        enabled: _successAnimation,
        color: _accent,
      ),
      focus: ScannerFocusAnimationConfig(
        enabled: _focusReticle,
        color: _accent,
      ),
    );
    final active = motion.isActive(context);

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ScannerFocusReticle(
          config: motion.focus,
          reducedMotion: active ? null : true,
          onFocusRequest: (point) => unawaited(
            controller.setFocusPoint(point).catchError((Object _) {}),
          ),
          child: controller.engine.buildCameraView(),
        ),
        if (active)
          IgnorePointer(
            child: ScannerDetectionBoxes(
              detections: controller.detections,
              config: motion.detectionBox,
            ),
          ),
        ScannerAnimatedOverlay(
          config: _overlay,
          transition: motion.transition,
          reducedMotion: active ? null : true,
        ),
        ScannerSuccessAnimation(
          trigger: _success,
          config: motion.success,
          reducedMotion: active ? null : true,
          onCompleted: () {
            if (mounted) setState(() => _success = null);
          },
        ),
        Positioned(
          left: 10,
          right: 10,
          bottom: 10,
          child: _controlsExpanded
              ? _ControlPanel(state: state, child: _controls())
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _controls() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      SwitchListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: const Text('Animations enabled'),
        subtitle: const Text('Mirrors the platform reduced-motion setting'),
        value: _motionEnabled,
        onChanged: (value) => setState(() => _motionEnabled = value),
      ),
      _dropdown<ScannerAnimationStyle>(
        'Overlay animation',
        _style,
        ScannerAnimationStyle.values,
        (value) => setState(() => _style = value),
      ),
      _dropdown<ScannerLaserDirection>(
        'Direction',
        _direction,
        ScannerLaserDirection.values,
        (value) => setState(() => _direction = value),
      ),
      _dropdown<ScannerOverlayShape>(
        'Frame shape',
        _shape,
        ScannerOverlayShape.values
            .where((shape) => shape != ScannerOverlayShape.custom)
            .toList(),
        (value) => setState(() => _shape = value),
      ),
      _dropdown<ScannerOverlayBorderStyle>(
        'Border style',
        _borderStyle,
        ScannerOverlayBorderStyle.values,
        (value) => setState(() => _borderStyle = value),
      ),
      _dropdown<ScannerDetectionBoxStyle>(
        'Detection box style',
        _boxStyle,
        ScannerDetectionBoxStyle.values,
        (value) => setState(() => _boxStyle = value),
      ),
      _slider('Speed (s)', _speed, 0.4, 5, (v) => setState(() => _speed = v)),
      _slider('Glow', _glow, 0, 20, (v) => setState(() => _glow = v)),
      _slider(
        'Frame width',
        _frameWidth,
        140,
        360,
        (v) => setState(() => _frameWidth = v),
      ),
      _slider(
        'Frame height',
        _frameHeight,
        120,
        360,
        (v) => setState(() => _frameHeight = v),
      ),
      _slider(
        'Border width',
        _borderWidth,
        0,
        10,
        (v) => setState(() => _borderWidth = v),
      ),
      _slider(
        'Dim opacity',
        _opacity,
        0,
        1,
        (v) => setState(() => _opacity = v),
      ),
      const SizedBox(height: 4),
      const Text('Accent colour'),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        children: <Widget>[
          for (final (label, color) in _accents)
            Tooltip(
              message: label,
              child: InkWell(
                onTap: () => setState(() => _accent = color),
                customBorder: const CircleBorder(),
                child: Semantics(
                  button: true,
                  selected: _accent == color,
                  label: '$label accent',
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _accent == color ? Colors.white : Colors.white24,
                        width: _accent == color ? 3 : 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: <Widget>[
          FilterChip(
            label: const Text('Detection boxes'),
            selected: _detectionBoxes,
            onSelected: (v) => setState(() => _detectionBoxes = v),
          ),
          FilterChip(
            label: const Text('Focus reticle'),
            selected: _focusReticle,
            onSelected: (v) => setState(() => _focusReticle = v),
          ),
          FilterChip(
            label: const Text('Success burst'),
            selected: _successAnimation,
            onSelected: (v) => setState(() => _successAnimation = v),
          ),
          FilterChip(
            label: const Text('Bounce'),
            selected: _bounce,
            onSelected: (v) => setState(() => _bounce = v),
          ),
        ],
      ),
    ],
  );

  Widget _dropdown<T extends Enum>(
    String label,
    T value,
    List<T> values,
    ValueChanged<T> onChanged,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: <Widget>[
        SizedBox(width: 150, child: Text(label)),
        Expanded(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            dropdownColor: const Color(0xFF151515),
            style: const TextStyle(color: Colors.white),
            items: <DropdownMenuItem<T>>[
              for (final item in values)
                DropdownMenuItem<T>(value: item, child: Text(item.name)),
            ],
            onChanged: (next) {
              if (next != null) onChanged(next);
            },
          ),
        ),
      ],
    ),
  );

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) => Row(
    children: <Widget>[
      SizedBox(width: 150, child: Text(label)),
      Expanded(
        child: Slider(
          min: min,
          max: max,
          value: value.clamp(min, max),
          label: value.toStringAsFixed(1),
          activeColor: _accent,
          onChanged: onChanged,
        ),
      ),
      SizedBox(
        width: 40,
        child: Text(value.toStringAsFixed(1), textAlign: TextAlign.end),
      ),
    ],
  );

  @override
  void dispose() {
    unawaited(_results.cancel());
    unawaited(_controller.dispose());
    super.dispose();
  }
}

/// Scrollable, translucent container for the playground controls.
class _ControlPanel extends StatelessWidget {
  const _ControlPanel({required this.state, required this.child});

  final ScannerState state;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.black.withValues(alpha: 0.82),
    borderRadius: BorderRadius.circular(20),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 340),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white, fontSize: 13),
        child: IconTheme(
          data: const IconThemeData(color: Colors.white),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Scanner state: ${state.name}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const Divider(color: Colors.white24, height: 18),
                child,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
