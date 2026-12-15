# Platform setup and limitations

The default engine is `mobile_scanner`. The mobile scanner package currently supports Android, iOS, macOS, and web; it does not support Linux or Windows camera scanning. Check the engine package release notes when upgrading because platform support and feature matrices can change.

## Android

The plugin includes the `android.permission.CAMERA` declaration in its Android library manifest. Confirm that it appears in the merged application manifest and test the runtime camera permission flow on a device. If your app has custom permission handling, inject a `ScannerPermissionHandler` and still allow the camera engine to start only after permission is granted.

The default Android build uses the bundled ML Kit barcode model. The `mobile_scanner` documentation describes an optional unbundled model that downloads through Google Play Services on first use; enable it with this line in `android/gradle.properties`:

```properties
dev.steenbakker.mobile_scanner.useUnbundled=true
```

The default bundle increases app size by several megabytes; the unbundled option has a smaller installed app but requires a network-backed first-use download. Choose based on the host app's install-size and offline requirements.

## iOS

Add a clear camera usage explanation to `ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Allow camera access to scan QR codes and barcodes.</string>
```

If the host app uses `image_picker` for gallery scans, add `NSPhotoLibraryUsageDescription` with a separate explanation. The picker package handles the platform selection UI, while `mobileapp_scanner` analyzes the selected path.

Test camera scanning on a physical iPhone or iPad. The scanner engine documents restrictions for image analysis and some features in the iOS simulator.

## macOS

Enable Camera under the macOS Runner target's **Signing & Capabilities** in Xcode. The app's sandbox and camera entitlement must permit camera access. Add photo-library permissions only if your host app provides gallery selection.

## Web

Serve over HTTPS or localhost so the browser can grant camera access. The browser may show its own permission prompt. Device availability depends on the browser and operating system.

The engine snapshot reports platform features. In the default web engine, gallery image analysis and flashlight/zoom controls are unavailable, and scan-window filtering is not supported. The overlay remains visual and does not limit web barcode detection to the opening.

## Feature matrix for the default adapter

| Capability | Android | iOS | macOS | Web |
|---|---:|---:|---:|---:|
| Camera QR/barcode scan | Yes | Yes | Yes | Yes |
| Torch | Device dependent | Device dependent | Device dependent | No |
| Zoom | Device dependent | Device dependent | Device dependent | No |
| Scan image path | Yes | Yes | Yes | No |
| Scan window | Yes | Yes | Yes | No |
| App lifecycle pause/resume | Yes | Yes | Yes | Yes |

Actual format and camera support depends on the OS, camera, browser, and scanner backend. `ScannerSnapshot.supportsZoom`, `supportsImageAnalysis`, and `supportsScanWindow` describe adapter-level support; device state still determines whether a specific torch or camera exists.

## Data handling

The package does not store scan history, send values over the network, or open scanned links. Treat decoded data as untrusted input and perform validation in the host application.
