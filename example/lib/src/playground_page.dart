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
    ('Mint', exampleAccent),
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
  ScannerResult? _success;

  /// Numeric knobs, keyed by label, so one slider builder covers them all.
  final Map<String, double> _values = <String, double>{
    'Speed (s)': 2,
    'Glow': 8,
    'Frame width': 280,
    'Frame height': 230,
    'Border width': 3,
    'Dim opacity': 0.62,
  };

  /// Inclusive range for each entry of [_values].
  static const Map<String, (double, double)> _ranges =
      <String, (double, double)>{
        'Speed (s)': (0.4, 5),
        'Glow': (0, 20),
        'Frame width': (140, 360),
        'Frame height': (120, 360),
        'Border width': (0, 10),
        'Dim opacity': (0, 1),
      };

  /// On/off knobs, keyed by label, rendered as a row of filter chips.
  final Map<String, bool> _flags = <String, bool>{
    'Detection boxes': true,
    'Focus reticle': true,
    'Success burst': true,
    'Bounce': false,
  };

  bool _motionEnabled = true;
  bool _controlsExpanded = true;

  double _v(String key) => _values[key]!;
  bool _f(String key) => _flags[key]!;

  @override
  void initState() {
    super.initState();
    _results = _controller.results.listen((result) {
      if (mounted && result.isValid) setState(() => _success = result);
    });
  }

  ScannerOverlayConfig get _overlay => ScannerOverlayConfig(
    width: _v('Frame width'),
    height: _v('Frame height'),
    shape: _shape,
    borderStyle: _borderStyle,
    borderColor: _accent,
    borderWidth: _v('Border width'),
    opacity: _v('Dim opacity'),
    cornerRadius: 20,
    cornerLength: 32,
    frameGlowColor: _accent,
    frameGlowRadius: _v('Glow'),
    animation: ScannerAnimationConfig(
      enabled: _style != ScannerAnimationStyle.none,
      style: _style,
      color: _accent,
      direction: _direction,
      bounce: _f('Bounce'),
      duration: Duration(milliseconds: (_v('Speed (s)') * 1000).round()),
      glowRadius: _v('Glow'),
      trailExtent: _style == ScannerAnimationStyle.verticalLaser ? 44 : 0,
      sweepExtent: 70,
    ),
  );

  ScannerMotionConfig get _motion => ScannerMotionConfig(
    enabled: _motionEnabled,
    detectionBox: ScannerDetectionBoxConfig(
      enabled: _f('Detection boxes'),
      style: _boxStyle,
      color: _accent,
      fillColor: _accent.withValues(alpha: 0.14),
      glowRadius: _v('Glow') / 2,
    ),
    success: ScannerSuccessAnimationConfig(
      enabled: _f('Success burst'),
      color: _accent,
    ),
    focus: ScannerFocusAnimationConfig(
      enabled: _f('Focus reticle'),
      color: _accent,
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
      builders: ScannerBuilders(layoutBuilder: _layout),
    ),
  );

  Widget _layout(
    BuildContext context,
    FlexibleScannerController controller,
    ScannerState state,
  ) {
    final ScannerMotionConfig motion = _motion;
    final bool active = motion.isActive(context);
    final bool? reduced = active ? null : true;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ScannerFocusReticle(
          config: motion.focus,
          reducedMotion: reduced,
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
          reducedMotion: reduced,
        ),
        ScannerSuccessAnimation(
          trigger: _success,
          config: motion.success,
          reducedMotion: reduced,
          onCompleted: () {
            if (mounted) setState(() => _success = null);
          },
        ),
        if (_controlsExpanded)
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: _ControlPanel(state: state, child: _controls()),
          ),
      ],
    );
  }

  Widget _controls() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      SwitchListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: const Text('Animations enabled'),
        subtitle: const Text('Mirrors the platform reduced-motion setting'),
        value: _motionEnabled,
        onChanged: (value) => setState(() => _motionEnabled = value),
      ),
      _dropdown(
        'Overlay animation',
        _style,
        ScannerAnimationStyle.values,
        (v) => setState(() => _style = v),
      ),
      _dropdown(
        'Direction',
        _direction,
        ScannerLaserDirection.values,
        (v) => setState(() => _direction = v),
      ),
      _dropdown(
        'Frame shape',
        _shape,
        ScannerOverlayShape.values
            .where((s) => s != ScannerOverlayShape.custom)
            .toList(),
        (v) => setState(() => _shape = v),
      ),
      _dropdown(
        'Border style',
        _borderStyle,
        ScannerOverlayBorderStyle.values,
        (v) => setState(() => _borderStyle = v),
      ),
      _dropdown(
        'Detection box style',
        _boxStyle,
        ScannerDetectionBoxStyle.values,
        (v) => setState(() => _boxStyle = v),
      ),
      for (final MapEntry<String, double> entry in _values.entries)
        _slider(entry.key, entry.value),
      const SizedBox(height: 4),
      const Text('Accent colour'),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        children: <Widget>[
          for (final (String label, Color color) in _accents)
            _AccentDot(
              label: label,
              color: color,
              selected: _accent == color,
              onTap: () => setState(() => _accent = color),
            ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: <Widget>[
          for (final MapEntry<String, bool> entry in _flags.entries)
            FilterChip(
              label: Text(entry.key),
              selected: entry.value,
              onSelected: (v) => setState(() => _flags[entry.key] = v),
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
  ) => _labelled(
    label,
    DropdownButton<T>(
      value: value,
      isExpanded: true,
      dropdownColor: const Color(0xFF151515),
      style: const TextStyle(color: Colors.white),
      items: <DropdownMenuItem<T>>[
        for (final T item in values)
          DropdownMenuItem<T>(value: item, child: Text(item.name)),
      ],
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
    ),
  );

  Widget _slider(String label, double value) {
    final (double min, double max) = _ranges[label]!;
    return _labelled(
      label,
      Slider(
        min: min,
        max: max,
        value: value.clamp(min, max),
        label: value.toStringAsFixed(1),
        activeColor: _accent,
        onChanged: (v) => setState(() => _values[label] = v),
      ),
      trailing: value.toStringAsFixed(1),
    );
  }

  /// One control row: a fixed-width label, the control, and optional readout.
  Widget _labelled(String label, Widget control, {String? trailing}) => Row(
    children: <Widget>[
      SizedBox(width: 150, child: Text(label)),
      Expanded(child: control),
      if (trailing != null)
        SizedBox(width: 40, child: Text(trailing, textAlign: TextAlign.end)),
    ],
  );

  @override
  void dispose() {
    unawaited(_results.cancel());
    unawaited(_controller.dispose());
    super.dispose();
  }
}

/// A tappable accent swatch.
class _AccentDot extends StatelessWidget {
  const _AccentDot({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label accent',
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? Colors.white : Colors.white24,
              width: selected ? 3 : 1,
            ),
          ),
        ),
      ),
    ),
  );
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
