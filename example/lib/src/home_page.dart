import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'demo_page.dart';
import 'glass_gallery_page.dart';
import 'playground_page.dart';

/// Lists every demo and hosts the light/dark theme switch.
class HomePage extends StatelessWidget {
  const HomePage({
    required this.demos,
    required this.themeMode,
    required this.onThemeModeChanged,
    super.key,
  });

  final List<ScannerDemo> demos;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  bool get _isDark => themeMode == ThemeMode.dark;

  void _open(BuildContext context, ScannerDemo demo) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => switch (demo) {
          ScannerDemo.playground => const PlaygroundPage(),
          ScannerDemo.glassGallery => const GlassGalleryPage(),
          _ => DemoPage(demo: demo),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated scanner'),
        actions: <Widget>[
          IconButton(
            tooltip: _isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: () =>
                onThemeModeChanged(_isDark ? ThemeMode.light : ThemeMode.dark),
            icon: Icon(_isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Text(
              'Each entry runs the package with a different motion setup. '
              'Camera access is requested when a scanner starts.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final ScannerDemo demo in demos)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: Icon(demo.icon),
              ),
              title: Text(demo.title),
              subtitle: Text(demo.description),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(context, demo),
            ),
        ],
      ),
    );
  }
}
