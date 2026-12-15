import 'dart:async';

import 'package:mobileapp_scanner/mobileapp_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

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
  defaultScanner,
  minimal,
  qr,
  barcode,
  delivery,
  pos,
  customOverlay,
  customClipPath,
  headless,
  gallery,
  continuous,
  themePlayground,
}

extension on DemoKind {
  String get title => switch (this) {
    DemoKind.defaultScanner => 'Default scanner',
    DemoKind.minimal => 'Minimal scanner',
    DemoKind.qr => 'QR code scanner',
    DemoKind.barcode => 'Barcode scanner',
    DemoKind.delivery => 'Delivery tracking',
    DemoKind.pos => 'POS product scanner',
    DemoKind.customOverlay => 'Custom overlay',
    DemoKind.customClipPath => 'Custom ClipPath',
    DemoKind.headless => 'Headless integration',
    DemoKind.gallery => 'Scan from gallery',
    DemoKind.continuous => 'Continuous scanner',
    DemoKind.themePlayground => 'Theme playground',
  };

  String get description => switch (this) {
    DemoKind.defaultScanner => 'Ready-to-use full-screen integration.',
    DemoKind.minimal => 'Camera preview with package UI hidden.',
    DemoKind.qr => 'Detects QR codes only.',
    DemoKind.barcode => 'Detects common retail barcode formats.',
    DemoKind.delivery => 'Shows async result validation and app callbacks.',
    DemoKind.pos => 'Product lookup style result presentation.',
    DemoKind.customOverlay => 'Custom painter overlay and laser animation.',
    DemoKind.customClipPath => 'A custom ClipPath cutout around the preview.',
    DemoKind.headless => 'Builds the entire layout around the engine preview.',
    DemoKind.gallery => 'Injects an image picker from the host app.',
    DemoKind.continuous => 'Keeps scanning while filtering repeat values.',
    DemoKind.themePlayground => 'Change overlay styling while the camera runs.',
  };
}

class ExampleMenuPage extends StatelessWidget {
  const ExampleMenuPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flexible Scanner')),
    body: ListView(
      children: <Widget>[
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
  final ImagePicker _imagePicker = ImagePicker();
  late final ScannerConfig _config;
  late final FlexibleScannerController _controller;
  StreamSubscription<ScannerResult>? _results;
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
    _config = _makeConfig(widget.kind);
    _controller = FlexibleScannerController(config: _config);
    _results = _controller.results.listen((result) {
      if (!mounted) return;
      if (result.isValid) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scanned ${result.format.name} code')),
        );
      }
    });
  }

  ScannerConfig _makeConfig(DemoKind kind) => ScannerConfig(
    mode: kind == DemoKind.continuous
        ? ScannerMode.continuous
        : ScannerMode.single,
    formats: switch (kind) {
      DemoKind.qr => const <ScannerBarcodeFormat>[ScannerBarcodeFormat.qrCode],
      DemoKind.barcode || DemoKind.pos => const <ScannerBarcodeFormat>[
        ScannerBarcodeFormat.code128,
        ScannerBarcodeFormat.ean13,
        ScannerBarcodeFormat.ean8,
        ScannerBarcodeFormat.upcA,
        ScannerBarcodeFormat.upcE,
      ],
      DemoKind.delivery => const <ScannerBarcodeFormat>[
        ScannerBarcodeFormat.qrCode,
        ScannerBarcodeFormat.code128,
      ],
      _ => const <ScannerBarcodeFormat>[],
    },
    duplicateWindow: const Duration(seconds: 3),
    preventDuplicates: true,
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
        ? (result) async => result.value.trim().length >= 4
        : null,
    imagePicker: kind == DemoKind.gallery ? _pickGalleryImage : null,
    resultPresentation: kind == DemoKind.pos
        ? ScannerResultPresentation.bottomSheet
        : ScannerResultPresentation.overlay,
  );

  Future<String?> _pickGalleryImage() async {
    final image = await _imagePicker.pickImage(source: ImageSource.gallery);
    return image?.path;
  }

  ScannerBuilders _builders() {
    if (widget.kind == DemoKind.minimal) {
      return ScannerBuilders(
        instructionBuilder: (context, controller, state) =>
            const SizedBox.shrink(),
      );
    }
    if (widget.kind == DemoKind.customClipPath) {
      return ScannerBuilders(
        overlayBuilder: (context, constraints, state) => ClipPath(
          clipper: const _ScannerWindowClipper(),
          child: ColoredBox(color: Colors.black.withValues(alpha: 0.62)),
        ),
      );
    }
    if (widget.kind == DemoKind.headless) {
      return ScannerBuilders(
        layoutBuilder: (context, controller, state) => LayoutBuilder(
          builder: (context, constraints) => Stack(
            fit: StackFit.expand,
            children: <Widget>[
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
          ),
        ),
      );
    }
    if (widget.kind == DemoKind.themePlayground) {
      return ScannerBuilders(
        layoutBuilder: (context, controller, state) => LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final width = _frameWidth.clamp(0.0, size.width);
            var height = _config.overlay.height.clamp(0.0, size.height);
            if (_shape == ScannerOverlayShape.square ||
                _shape == ScannerOverlayShape.circle) {
              height = width;
            }
            final scanWindow = Rect.fromCenter(
              center: size.center(Offset.zero),
              width: width,
              height: height,
            );
            final overlay = _config.overlay.copyWith(
              width: _frameWidth,
              height:
                  _shape == ScannerOverlayShape.square ||
                      _shape == ScannerOverlayShape.circle
                  ? _frameWidth
                  : _config.overlay.height,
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
              children: <Widget>[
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
        ),
      );
    }
    return const ScannerBuilders();
  }

  Widget _playgroundControls() => Material(
    color: Colors.black.withValues(alpha: 0.78),
    borderRadius: BorderRadius.circular(18),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Text('Opacity', style: TextStyle(color: Colors.white)),
              Expanded(
                child: Slider(
                  value: _opacity,
                  onChanged: (value) => setState(() => _opacity = value),
                ),
              ),
              const Text('Border', style: TextStyle(color: Colors.white)),
              Expanded(
                child: Slider(
                  min: 1,
                  max: 8,
                  value: _borderWidth,
                  onChanged: (value) => setState(() => _borderWidth = value),
                ),
              ),
            ],
          ),
          Row(
            children: <Widget>[
              const Text('Frame width', style: TextStyle(color: Colors.white)),
              Expanded(
                child: Slider(
                  min: 160,
                  max: 340,
                  value: _frameWidth,
                  onChanged: (value) => setState(() => _frameWidth = value),
                ),
              ),
              IconButton(
                tooltip: 'Toggle laser animation',
                onPressed: () =>
                    setState(() => _animationEnabled = !_animationEnabled),
                icon: Icon(_animationEnabled ? Icons.pause : Icons.play_arrow),
                color: Colors.white,
              ),
              IconButton(
                tooltip: 'Toggle control buttons',
                onPressed: () =>
                    setState(() => _buttonsVisible = !_buttonsVisible),
                icon: const Icon(Icons.tune),
                color: Colors.white,
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            children:
                <Color>[Colors.white, Colors.cyanAccent, Colors.orangeAccent]
                    .map(
                      (color) => IconButton(
                        tooltip: 'Change frame color',
                        onPressed: () => setState(() => _frameColor = color),
                        icon: const Icon(Icons.circle),
                        color: color,
                      ),
                    )
                    .toList(),
          ),
          DropdownButton<ScannerOverlayShape>(
            value: _shape,
            dropdownColor: Colors.black87,
            style: const TextStyle(color: Colors.white),
            items: ScannerOverlayShape.values
                .where((shape) => shape != ScannerOverlayShape.custom)
                .map(
                  (shape) => DropdownMenuItem<ScannerOverlayShape>(
                    value: shape,
                    child: Text(shape.name),
                  ),
                )
                .toList(),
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
  );

  Widget _playgroundCameraControls(FlexibleScannerController controller) =>
      Material(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(28),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            IconButton(
              tooltip: 'Toggle flashlight',
              onPressed: () => _runCameraAction(controller.toggleTorch),
              icon: const Icon(Icons.flashlight_on),
              color: _frameColor,
            ),
            IconButton(
              tooltip: 'Switch camera',
              onPressed: () => _runCameraAction(controller.switchCamera),
              icon: const Icon(Icons.cameraswitch),
              color: _frameColor,
            ),
            if (controller.snapshot.value.supportsZoom)
              SizedBox(
                width: 150,
                child: Slider(
                  value: controller.snapshot.value.zoom.clamp(0.0, 1.0),
                  onChanged: (value) =>
                      _runCameraAction(() => controller.setZoom(value)),
                ),
              ),
          ],
        ),
      );

  void _runCameraAction(Future<void> Function() action) {
    unawaited(action().catchError((Object _) {}));
  }

  @override
  Widget build(BuildContext context) {
    final minimal = widget.kind == DemoKind.minimal;
    final theme = ScannerThemeData(
      primaryColor: _frameColor,
      accentColor: _frameColor,
      overlayColor: Colors.black.withValues(alpha: _opacity),
      controlBackgroundColor: Colors.black.withValues(alpha: 0.66),
    );
    return FlexibleScanner(
      controller: _controller,
      builders: _builders(),
      theme: theme,
      title: widget.kind.title,
      showAppBar: !minimal,
      showControls: !minimal,
      safeArea: !minimal,
      onClose: () => Navigator.maybePop(context),
    );
  }

  @override
  void dispose() {
    unawaited(_results?.cancel());
    unawaited(_controller.dispose());
    super.dispose();
  }
}

class _ScannerWindowClipper extends CustomClipper<Path> {
  const _ScannerWindowClipper();

  @override
  Path getClip(Size size) {
    final window = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * 0.78,
      height: size.height * 0.30,
    );
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(RRect.fromRectAndRadius(window, const Radius.circular(28)));
  }

  @override
  bool shouldReclip(covariant _ScannerWindowClipper oldClipper) => false;
}
