import 'package:material_ui/material_ui.dart';

import 'capture_scan_page.dart';
import 'card_scan_page.dart';
import 'catalog.dart';
import 'demo_page.dart';
import 'guide_page.dart';
import 'image_scan_page.dart';
import 'playground_page.dart';

/// Lists every demo and hosts the light/dark theme switch.
class HomePage extends StatelessWidget {
  const HomePage({
    required this.demos,
    required this.onThemeModeChanged,
    super.key,
  });

  final List<ScannerDemo> demos;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  void _open(BuildContext context, ScannerDemo demo) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => switch (demo) {
          ScannerDemo.playground => const PlaygroundPage(),
          ScannerDemo.guide => const GuidePage(),
          ScannerDemo.cardScreen => const CardScanPage(),
          ScannerDemo.captureScreen => const CaptureScanPage(),
          ScannerDemo.imageScan => const ImageScanPage(),
          _ => DemoPage(demo: demo),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated scanner'),
        actions: <Widget>[
          ThemeModeButton(onChanged: onThemeModeChanged),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Pick a demo to try it. '
                    'The camera is requested only when a scanner starts.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final group in DemoGroup.values)
                  _DemoSection(
                    title: group.title,
                    demos: <ScannerDemo>[
                      for (final demo in demos)
                        if (demo.group == group) demo,
                    ],
                    onOpen: (demo) => _open(context, demo),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A titled, rounded card holding one group of demos.
class _DemoSection extends StatelessWidget {
  const _DemoSection({
    required this.title,
    required this.demos,
    required this.onOpen,
  });

  final String title;
  final List<ScannerDemo> demos;
  final ValueChanged<ScannerDemo> onOpen;

  @override
  Widget build(BuildContext context) {
    if (demos.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 24, 8, 10),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.primary,
              ),
            ),
          ),
        ),
        Material(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              for (final (index, demo) in demos.indexed) ...<Widget>[
                if (index > 0)
                  Divider(
                    height: 1,
                    indent: 76,
                    endIndent: 16,
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                _DemoTile(demo: demo, onTap: () => onOpen(demo)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DemoTile extends StatelessWidget {
  const _DemoTile({required this.demo, required this.onTap});

  final ScannerDemo demo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      horizontalTitleGap: 16,
      titleAlignment: ListTileTitleAlignment.center,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(demo.icon, size: 24, color: scheme.onPrimaryContainer),
      ),
      title: Text(
        demo.title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          demo.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            letterSpacing: 0.1,
          ),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}

/// Switches between the light and dark theme.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({required this.onChanged, super.key});

  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
      onPressed: () => onChanged(isDark ? ThemeMode.light : ThemeMode.dark),
      icon: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey<bool>(isDark),
        ),
      ),
    );
  }
}
