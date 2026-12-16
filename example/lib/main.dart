import 'dart:async';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

void main() => runApp(const FlexibleScannerExampleApp());

class FlexibleScannerExampleApp extends StatelessWidget {
  const FlexibleScannerExampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Flexible Scanner examples',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      useMaterial3: true,
    ),
    home: const ExampleMenuPage(),
  );
}

enum DemoKind {
  defaultScanner('Default scanner', 'Ready-to-use full-screen integration.'),
  minimal('Minimal scanner', 'Camera preview with package UI hidden.'),
  qr('QR code scanner', 'Detects QR codes only.'),
  barcode('Barcode scanner', 'Detects common retail barcode formats.'),
  delivery(
    'Delivery tracking',
    'Shows async result validation and app callbacks.',
  ),
  pos('POS product scanner', 'Product lookup style result presentation.'),
  customOverlay(
    'Custom overlay',
    'Custom painter overlay and laser animation.',
  ),
  customClipPath(
    'Custom ClipPath',
    'A custom ClipPath cutout around the preview.',
  ),
  headless(
    'Headless integration',
    'Builds the entire layout around the engine preview.',
  ),
  gallery('Scan from gallery', 'Injects an image picker from the host app.'),
  continuous(
    'Continuous scanner',
    'Keeps scanning while filtering repeat values.',
  ),
  themePlayground(
    'Theme playground',
    'Change overlay styling while the camera runs.',
  );

  const DemoKind(this.title, this.description);
  final String title;
  final String description;
}

class ExampleMenuPage extends StatelessWidget {
  const ExampleMenuPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flexible Scanner')),
    body: ListView(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Text(
            'Choose an integration example. Camera access is requested when a scanner starts.',
          ),
        ),
        for (final demo in DemoKind.values)
          ListTile(
            leading: const Icon(Icons.qr_code_scanner),
            title: Text(demo.title),
            subtitle: Text(demo.description),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => ScannerDemoPage(kind: demo),
              ),
            ),
          ),
      ],
    ),
  );
}

class ScannerDemoPage extends StatefulWidget {
  const ScannerDemoPage({required this.kind, super.key});

  final DemoKind kind;

  @override
  State<ScannerDemoPage> createState() => _ScannerDemoPageState();
}

class _ScannerDemoPageState extends State<ScannerDemoPage> {
  static const _retailFormats = [
    ScannerBarcodeFormat.code128,
    ScannerBarcodeFormat.ean13,
    ScannerBarcodeFormat.ean8,
    ScannerBarcodeFormat.upcA,
    ScannerBarcodeFormat.upcE,
  ];

  late final ScannerConfig _config = _makeConfig(widget.kind);
  late final FlexibleScannerController _controller = FlexibleScannerController(
    config: _config,
  );
  late final StreamSubscription<ScannerResult> _results;
  double _opacity = 0.62;
  double _borderWidth = 3;
  double _frameWidth = 280;
  Color _frameColor = Colors.white;
  ScannerOverlayShape _shape = ScannerOverlayShape.roundedRectangle;
  bool _animationEnabled = false;
  bool _buttonsVisible = true;
  String _instruction = 'Align a code within the frame';

  @override
  void initState() {
    super.initState();
    _results = _controller.results.listen((result) {
      if (!mounted || !result.isValid) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scanned ${result.format.name} code')),
      );
    });
  }

  ScannerConfig _makeConfig(DemoKind kind) => ScannerConfig(
    mode: kind == DemoKind.continuous
        ? ScannerMode.continuous
        : ScannerMode.single,
    formats: switch (kind) {
      DemoKind.qr => const [ScannerBarcodeFormat.qrCode],
      DemoKind.barcode || DemoKind.pos => _retailFormats,
      DemoKind.delivery => const [
        ScannerBarcodeFormat.qrCode,
        ScannerBarcodeFormat.code128,
      ],
      _ => const [],
    },
    duplicateWindow: const Duration(seconds: 3),
    overlay: ScannerOverlayConfig(
      enabled: kind != DemoKind.minimal && kind != DemoKind.headless,
      shape: kind == DemoKind.customOverlay
          ? ScannerOverlayShape.circle
          : ScannerOverlayShape.roundedRectangle,
      width: 280,
      height: kind == DemoKind.customOverlay ? 280 : 220,
      borderStyle: ScannerOverlayBorderStyle.corners,
      animation: ScannerAnimationConfig(
        enabled: kind == DemoKind.customOverlay,
        style: ScannerAnimationStyle.verticalLaser,
        color: Colors.lightGreenAccent,
      ),
    ),
    validator: kind == DemoKind.delivery
        ? (r) async => r.value.trim().length >= 4
        : null,
    imagePicker: kind == DemoKind.gallery
        ? () async =>
              (await ImagePicker().pickImage(source: ImageSource.gallery))?.path
        : null,
    resultPresentation: kind == DemoKind.pos
        ? ScannerResultPresentation.bottomSheet
        : ScannerResultPresentation.overlay,
  );

  ScannerBuilders _builders() => switch (widget.kind) {
    DemoKind.minimal => ScannerBuilders(
      instructionBuilder: (_, _, _) => const SizedBox.shrink(),
    ),
    DemoKind.customClipPath => ScannerBuilders(
      overlayBuilder: (_, _, _) => ClipPath(
        clipper: const _ScannerWindowClipper(),
        child: ColoredBox(color: Colors.black.withValues(alpha: 0.62)),
      ),
    ),
    DemoKind.headless => ScannerBuilders(
      layoutBuilder: (_, controller, state) =>
          _headlessLayout(controller, state),
    ),
    DemoKind.themePlayground => ScannerBuilders(
      layoutBuilder: (_, controller, state) =>
          _playgroundLayout(controller, state),
    ),
    _ => const ScannerBuilders(),
  };

  Widget _headlessLayout(
    FlexibleScannerController controller,
    ScannerState state,
  ) => Stack(
    fit: StackFit.expand,
    children: [
      controller.engine.buildCameraView(),
      Center(
        child: Container(
          width: 260,
          height: 210,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.cyanAccent, width: 3),
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      Positioned(
        left: 20,
        right: 20,
        bottom: 30,
        child: Text(
          state == ScannerState.scanning
              ? 'Custom camera UI is active'
              : 'Preparing scanner…',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    ],
  );

  Widget _playgroundLayout(
    FlexibleScannerController controller,
    ScannerState state,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      final squareOrCircle =
          _shape == ScannerOverlayShape.square ||
          _shape == ScannerOverlayShape.circle;
      final rawHeight = squareOrCircle ? _frameWidth : _config.overlay.height;
      final scanWindow = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: _frameWidth.clamp(0.0, size.width),
        height: rawHeight.clamp(0.0, size.height),
      );
      final overlay = _config.overlay.copyWith(
        width: _frameWidth,
        height: rawHeight,
        borderWidth: _borderWidth,
        borderColor: _frameColor,
        opacity: _opacity,
        shape: _shape,
        animation: _config.overlay.animation.copyWith(
          enabled: _animationEnabled,
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          controller.engine.buildCameraView(
            scanWindow: controller.snapshot.value.supportsScanWindow
                ? scanWindow
                : null,
          ),
          ScannerOverlay(config: overlay),
          Positioned(
            left: 12,
            right: 12,
            top: 12,
            child: _playgroundControls(),
          ),
          if (_buttonsVisible)
            Positioned(
              left: 20,
              right: 20,
              bottom: 12,
              child: _playgroundCameraControls(controller),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: _buttonsVisible ? 84 : 16,
            child: Text(
              state == ScannerState.error ? 'Camera error' : _instruction,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    },
  );

  Widget _playgroundControls() => Material(
    color: Colors.black.withValues(alpha: 0.78),
    borderRadius: BorderRadius.circular(18),
    child: DefaultTextStyle(
      style: const TextStyle(color: Colors.white),
      child: IconTheme(
        data: const IconThemeData(color: Colors.white),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _slider(
                    'Opacity',
                    _opacity,
                    (v) => setState(() => _opacity = v),
                  ),
                  _slider(
                    'Border',
                    _borderWidth,
                    (v) => setState(() => _borderWidth = v),
                    min: 1,
                    max: 8,
                  ),
                ],
              ),
              Row(
                children: [
                  _slider(
                    'Frame width',
                    _frameWidth,
                    (v) => setState(() => _frameWidth = v),
                    min: 160,
                    max: 340,
                  ),
                  IconButton(
                    tooltip: 'Toggle laser animation',
                    onPressed: () =>
                        setState(() => _animationEnabled = !_animationEnabled),
                    icon: Icon(
                      _animationEnabled ? Icons.pause : Icons.play_arrow,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Toggle control buttons',
                    onPressed: () =>
                        setState(() => _buttonsVisible = !_buttonsVisible),
                    icon: const Icon(Icons.tune),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                children: [
                  for (final color in const [
                    Colors.white,
                    Colors.cyanAccent,
                    Colors.orangeAccent,
                  ])
                    IconButton(
                      tooltip: 'Change frame color',
                      onPressed: () => setState(() => _frameColor = color),
                      icon: const Icon(Icons.circle),
                      color: color,
                    ),
                ],
              ),
              DropdownButton<ScannerOverlayShape>(
                value: _shape,
                dropdownColor: Colors.black87,
                style: const TextStyle(color: Colors.white),
                items: [
                  for (final shape in ScannerOverlayShape.values)
                    if (shape != ScannerOverlayShape.custom)
                      DropdownMenuItem(value: shape, child: Text(shape.name)),
                ],
                onChanged: (shape) {
                  if (shape != null) setState(() => _shape = shape);
                },
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Instruction message',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.white),
                onChanged: (value) => setState(() => _instruction = value),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _slider(
    String label,
    double value,
    ValueChanged<double> onChanged, {
    double min = 0,
    double max = 1,
  }) => Expanded(
    child: Row(
      children: [
        Text(label),
        Expanded(
          child: Slider(min: min, max: max, value: value, onChanged: onChanged),
        ),
      ],
    ),
  );

  Widget _playgroundCameraControls(FlexibleScannerController controller) =>
      Material(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(28),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              tooltip: 'Toggle flashlight',
              onPressed: () => _run(controller.toggleTorch),
              icon: const Icon(Icons.flashlight_on),
              color: _frameColor,
            ),
            IconButton(
              tooltip: 'Switch camera',
              onPressed: () => _run(controller.switchCamera),
              icon: const Icon(Icons.cameraswitch),
              color: _frameColor,
            ),
            if (controller.snapshot.value.supportsZoom)
              SizedBox(
                width: 150,
                child: Slider(
                  value: controller.snapshot.value.zoom.clamp(0.0, 1.0),
                  onChanged: (v) => _run(() => controller.setZoom(v)),
                ),
              ),
          ],
        ),
      );

  void _run(Future<void> Function() action) =>
      unawaited(action().catchError((Object _) {}));

  @override
  Widget build(BuildContext context) {
    final minimal = widget.kind == DemoKind.minimal;
    return FlexibleScanner(
      controller: _controller,
      builders: _builders(),
      theme: ScannerThemeData(
        primaryColor: _frameColor,
        accentColor: _frameColor,
        overlayColor: Colors.black.withValues(alpha: _opacity),
        controlBackgroundColor: Colors.black.withValues(alpha: 0.66),
      ),
      title: widget.kind.title,
      showAppBar: !minimal,
      showControls: !minimal,
      safeArea: !minimal,
      onClose: () => Navigator.maybePop(context),
    );
  }

  @override
  void dispose() {
    unawaited(_results.cancel());
    unawaited(_controller.dispose());
    super.dispose();
  }
}

class _ScannerWindowClipper extends CustomClipper<Path> {
  const _ScannerWindowClipper();

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: size.center(Offset.zero),
          width: size.width * 0.78,
          height: size.height * 0.30,
        ),
        const Radius.circular(28),
      ),
    );

  @override
  bool shouldReclip(covariant _ScannerWindowClipper oldClipper) => false;
}
