import 'package:material_ui/material_ui.dart';

/// Seed colour shared by the example app and the scanner demos.
const Color exampleSeed = Color(0xFF00BFA5);

/// Builds the example app theme for [brightness].
ThemeData buildExampleTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: exampleSeed,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  );
}
