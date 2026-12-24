import 'dart:async';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp_scanner/mobileapp_scanner.dart';

import 'catalog.dart';

/// Every Liquid Glass component, over a backdrop worth blurring, with live
/// controls for the values a consumer would configure.
class GlassGalleryPage extends StatefulWidget {
  const GlassGalleryPage({super.key});

  @override
  State<GlassGalleryPage> createState() => _GlassGalleryPageState();
}

class _GlassGalleryPageState extends State<GlassGalleryPage> {
  double _blur = 18;
  double _opacity = 0.18;
  double _radius = 24;
  bool _light = false;
  bool _loading = false;
  ImageProvider? _picked;
  String? _pickedTag;

  GlassTheme get _theme => GlassTheme(
    blur: _blur,
    opacity: _opacity,
    borderRadius: _radius,
    brightness: _light ? GlassBrightness.light : GlassBrightness.dark,
  );

  Future<void> _pick() async {
    setState(() => _loading = true);
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (file == null || !mounted) return;
      setState(() {
        _picked = scannerImageFromPath(file.path);
        _pickedTag = file.path;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openPreview() => GlassImagePreview.show(
    context,
    image: _picked,
    theme: _theme,
    title: 'Picked image',
    heroTag: _pickedTag,
    actions: <Widget>[
      GlassIconButton(
        icon: Icons.refresh,
        theme: _theme,
        tooltip: 'Pick another',
        onPressed: () {
          Navigator.of(context).pop();
          unawaited(_pick());
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: AppBar(
      title: const Text('Glass components'),
      backgroundColor: Colors.transparent,
      foregroundColor: _light ? Colors.black87 : Colors.white,
    ),
    body: Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const _Backdrop(),
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 72, 16, 32),
            children: <Widget>[
              _section('Container', _containerDemo()),
              _section('Buttons', _buttonDemo()),
              _section('Toolbar', _toolbarDemo()),
              _section('Loading', _loadingDemo()),
              _section('Image preview', _imageDemo()),
              _section('Customize', _controls()),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _section(String title, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w600,
              color: (_light ? Colors.black : Colors.white).withValues(
                alpha: 0.6,
              ),
            ),
          ),
        ),
        child,
      ],
    ),
  );

  Widget _containerDemo() => GlassContainer(
    theme: _theme,
    padding: const EdgeInsets.all(18),
    child: Text(
      'GlassContainer blurs whatever sits behind it, tints the result, and '
      'traces a gradient hairline around the edge.',
      style: TextStyle(color: _theme.resolve(context).foreground, height: 1.4),
    ),
  );

  Widget _buttonDemo() => Wrap(
    spacing: 12,
    runSpacing: 12,
    children: <Widget>[
      GlassButton(
        label: 'Primary',
        icon: Icons.qr_code_scanner,
        theme: _theme,
        onPressed: () {},
      ),
      const GlassButton(label: 'Disabled'),
      GlassIconButton(
        icon: Icons.flashlight_on,
        theme: _theme,
        tooltip: 'Torch',
        onPressed: () {},
      ),
      GlassIconButton(
        icon: Icons.cameraswitch,
        theme: _theme,
        tooltip: 'Switch camera',
        onPressed: () {},
      ),
    ],
  );

  Widget _toolbarDemo() => GlassToolbar(
    theme: _theme,
    children: <Widget>[
      for (final IconData icon in <IconData>[
        Icons.flashlight_on,
        Icons.cameraswitch,
        Icons.photo_library,
        Icons.keyboard,
      ])
        GlassIconButton(
          icon: icon,
          // Nested glass skips the blur: one backdrop pass per bar is enough.
          theme: _theme.copyWith(blur: 0, elevation: 0, opacity: _opacity / 2),
          onPressed: () {},
        ),
    ],
  );

  Widget _loadingDemo() => Align(
    alignment: Alignment.centerLeft,
    child: GlassLoadingIndicator(theme: _theme, label: 'Starting camera…'),
  );

  Widget _imageDemo() => GlassContainer(
    theme: _theme,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 170,
          child: GestureDetector(
            onTap: _picked == null ? null : _openPreview,
            child: AnimatedImageSwitcher(
              image: _picked,
              heroTag: _pickedTag,
              emptyBuilder: (context) => Center(
                child: Text(
                  'No image picked yet',
                  style: TextStyle(
                    color: _theme
                        .resolve(context)
                        .foreground
                        .withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: GlassButton(
                label: _loading ? 'Opening…' : 'Pick image',
                icon: Icons.photo_library,
                theme: _theme,
                onPressed: _loading ? null : _pick,
              ),
            ),
            const SizedBox(width: 10),
            GlassIconButton(
              icon: Icons.fullscreen,
              theme: _theme,
              tooltip: 'Open fullscreen preview',
              onPressed: _picked == null ? null : _openPreview,
            ),
          ],
        ),
      ],
    ),
  );

  Widget _controls() => GlassContainer(
    theme: _theme,
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
    child: Column(
      children: <Widget>[
        _slider('Blur', _blur, 0, 40, (v) => setState(() => _blur = v)),
        _slider('Opacity', _opacity, 0, 0.8, (v) {
          setState(() => _opacity = v);
        }),
        _slider('Radius', _radius, 0, 40, (v) => setState(() => _radius = v)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: _light,
          onChanged: (value) => setState(() => _light = value),
          title: Text(
            'Light glass',
            style: TextStyle(color: _theme.resolve(context).foreground),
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
  ) {
    final Color foreground = _theme.resolve(context).foreground;
    return Row(
      children: <Widget>[
        SizedBox(
          width: 64,
          child: Text(label, style: TextStyle(color: foreground)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            activeColor: exampleAccent,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            value.toStringAsFixed(max <= 1 ? 2 : 0),
            textAlign: TextAlign.right,
            style: TextStyle(color: foreground.withValues(alpha: 0.7)),
          ),
        ),
      ],
    );
  }
}

/// Something worth blurring, so the glass has content to refract.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFF123B38),
          Color(0xFF1B2A4A),
          Color(0xFF3B1B3A),
        ],
      ),
    ),
    child: CustomPaint(painter: _BlobPainter(), child: SizedBox.expand()),
  );
}

/// Soft colour blobs that make the blur visible.
class _BlobPainter extends CustomPainter {
  const _BlobPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const List<(Offset, double, Color)> blobs = <(Offset, double, Color)>[
      (Offset(0.18, 0.16), 0.38, Color(0x6600BFA5)),
      (Offset(0.86, 0.34), 0.30, Color(0x5569F0AE)),
      (Offset(0.40, 0.78), 0.42, Color(0x557C4DFF)),
    ];
    for (final (Offset at, double radius, Color color) in blobs) {
      canvas.drawCircle(
        Offset(at.dx * size.width, at.dy * size.height),
        radius * size.shortestSide,
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70),
      );
    }
  }

  @override
  bool shouldRepaint(_BlobPainter oldDelegate) => false;
}
