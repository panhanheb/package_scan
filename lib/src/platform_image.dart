import 'package:material_ui/material_ui.dart';

import 'platform_image_io.dart'
    if (dart.library.js_interop) 'platform_image_web.dart'
    as impl;

/// Builds an [ImageProvider] for a path produced by [ScannerConfig.imagePicker].
///
/// Picks the filesystem implementation on mobile and desktop, and the object
/// URL implementation on the web, so the package stays free of a direct
/// `dart:io` import.
ImageProvider scannerImageFromPath(String path) => impl.imageFromPath(path);
