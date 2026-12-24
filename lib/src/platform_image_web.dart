import 'package:material_ui/material_ui.dart';

/// Resolves a picker path on the web, where pickers hand back a blob or object
/// URL rather than a filesystem path.
ImageProvider imageFromPath(String path) => NetworkImage(path);
