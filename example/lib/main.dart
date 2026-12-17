import 'package:material_ui/material_ui.dart';

import 'src/catalog.dart';
import 'src/home_page.dart';
import 'src/theme.dart';

void main() => runApp(const ScannerExampleApp());

/// Entry point for the `mobileapp_scanner` example.
///
/// Every demo lives in `lib/src`. [ScannerExampleApp] only owns the theme mode,
/// which the home page toggles between light and dark.
class ScannerExampleApp extends StatefulWidget {
  const ScannerExampleApp({super.key});

  @override
  State<ScannerExampleApp> createState() => _ScannerExampleAppState();
}

class _ScannerExampleAppState extends State<ScannerExampleApp> {
  ThemeMode _mode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Animated scanner examples',
    debugShowCheckedModeBanner: false,
    theme: buildExampleTheme(Brightness.light),
    darkTheme: buildExampleTheme(Brightness.dark),
    themeMode: _mode,
    home: HomePage(
      demos: ScannerDemo.values,
      themeMode: _mode,
      onThemeModeChanged: (mode) => setState(() => _mode = mode),
    ),
  );
}
