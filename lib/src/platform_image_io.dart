import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Resolves a picker path to a file image on platforms with a filesystem.
ImageProvider imageFromPath(String path) => FileImage(File(path));
