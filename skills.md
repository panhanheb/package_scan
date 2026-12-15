# Build Flexible Scanner — Flutter Package

## Role

Act as a senior Flutter package developer, mobile software architect, UI/UX engineer, and open-source maintainer.

Build a production-ready, reusable Flutter package named `flexible_scanner` for scanning QR codes and barcodes with completely customizable UI and scanner behavior.

## 1. Project objective

Create a scanner package that allows developers to customize, replace, extend, or disable every UI component without modifying the package source code.

The package must support three integration levels:

- Ready-to-use scanner screen.
- Customizable scanner widget.
- Headless scanner engine for completely custom UI.

The package must be independent of any specific application, business logic, API, environment configuration, or state-management framework.

## 2. Development workflow

Before implementation:

1. Read AGENTS.md and existing repository instructions.
2. Inspect the repository structure and dependencies.
3. Check Flutter and Dart SDK compatibility.
4. Review the scanner engine's supported APIs.
5. Prepare requirements and architecture.
6. Identify technical limitations and platform differences.
7. Present the implementation plan before proceeding to major development phases.

Do not invent unsupported scanner engine features.

## 3. Core scanner features

Implement:

- QR code scanning.
- Barcode scanning.
- Multiple barcode formats.
- Single scan mode.
- Continuous scan mode.
- Multiple barcode detection.
- Duplicate result prevention.
- Configurable detection timeout.
- Configurable scan cooldown.
- Camera switching.
- Flashlight control.
- Camera zoom where supported.
- Scan from gallery image.
- Manual code entry.
- Pause and resume scanning.
- Camera permission handling.
- Application lifecycle handling.
- Configurable sound and vibration feedback.
- Scan result validation.
- Error handling.
- Scan result stream.
- Configurable scan region where supported.

Use `mobile_scanner` as the initial scanning engine, but isolate it behind an abstraction so another engine can be integrated in the future.

## 4. Complete UI customization

Every visible UI element must be configurable or replaceable.

### Scanner layout

Support:

- Full-screen scanner.
- Embedded scanner widget.
- Dialog scanner.
- Bottom-sheet scanner.
- Custom scanner layout.
- Portrait and landscape layouts.
- Responsive dimensions.
- SafeArea configuration.

### Scanner overlay

Support:

- Square scan area.
- Rectangular scan area.
- Circular visual overlay.
- Rounded rectangle.
- Custom Path.
- Custom ClipPath.
- CustomPainter overlay.
- Custom scan width and height.
- Custom alignment and positioning.
- Custom border color.
- Custom border width.
- Custom corner radius.
- Custom corner length.
- Custom background color.
- Custom overlay opacity.
- Full border or corner-only border.
- Ability to disable the default overlay.

Distinguish visual overlay shapes from the actual detection region supported by the scanning engine.

### Scanner animations

Support:

- Vertical laser animation.
- Horizontal laser animation.
- Pulse animation.
- Border animation.
- Success animation.
- Error animation.
- Custom animation builder.
- Configurable duration, curve, color, thickness, and direction.
- Ability to disable all animations.
- Respect reduced-motion accessibility settings.

### App bar

Allow developers to customize or replace:

- Title.
- Leading widget.
- Back button.
- Close button.
- Background color.
- Text style.
- Actions.
- Entire app bar.

### Scanner controls

Provide optional default controls for:

- Flashlight.
- Camera switching.
- Gallery.
- Zoom.
- Manual input.
- Close scanner.

Every control must support custom icons, labels, colors, sizes, padding, position, visibility, and custom widget builders.

### Scanner messages

Allow customization of:

- Scanner instructions.
- Loading message.
- Permission message.
- Error message.
- Invalid code message.
- Success message.
- Empty result message.

Do not hardcode user-facing text. Support localization and custom strings.

### Result UI

Support:

- Result callback without UI.
- Custom result widget.
- Result bottom sheet.
- Result dialog.
- Result overlay.
- Automatic closing after successful scan.
- Continue scanning after result.
- Custom asynchronous validation.

Do not require consumers to use the default result screen.

## 5. Public package API

Design and implement:

- FlexibleScanner
- FlexibleScannerView
- FlexibleScannerController
- ScannerConfig
- ScannerThemeData
- ScannerResult
- ScannerState
- ScannerError
- ScannerEngine
- ScannerOverlay
- ScannerOverlayPainter
- ScannerBuilders
- ScannerLocalization
- ScannerAnimationConfig
- ScannerPermissionHandler
- ScannerFeedbackConfig

Use immutable configuration classes with const constructors and copyWith methods where appropriate.

Expose only stable public APIs through the main package export.

## 6. Custom widget builders

Provide optional builders for:

- appBarBuilder
- overlayBuilder
- cameraBuilder
- controlsBuilder
- flashlightBuilder
- cameraSwitchBuilder
- galleryBuilder
- zoomBuilder
- loadingBuilder
- permissionBuilder
- errorBuilder
- resultBuilder
- instructionBuilder
- animationBuilder

Builders should receive appropriate context, controller, state, or result objects.

Consumers must be able to replace the entire default scanner UI.

## 7. Scanner controller

Provide controller methods for:

- initialize()
- start()
- stop()
- pause()
- resume()
- toggleTorch()
- switchCamera()
- setZoom()
- resetZoom()
- scanImage()
- reset()
- dispose()

Expose observable scanner state, torch state, camera state, permission state, and scan results.

Document controller ownership and prevent double disposal.

Handle asynchronous race conditions and camera lifecycle safely.

## 8. Architecture

Separate:

- Public API.
- Scanner engine.
- Controllers.
- Models.
- Configuration.
- Theme.
- UI components.
- Overlay rendering.
- Animation.
- Permissions.
- Feedback.
- Localization.

Do not require BLoC, Riverpod, GetX, or Provider.

Allow consumers to integrate with their preferred state-management solution.

## 9. Quality and security

- Follow Effective Dart.
- Use sound null safety.
- Avoid unnecessary dependencies.
- Prevent camera resource leaks.
- Handle application background and foreground transitions.
- Avoid duplicate scan callbacks.
- Avoid logging sensitive scanned values.
- Do not upload scanned data.
- Do not automatically open scanned URLs.
- Do not store scan history unless explicitly enabled.
- Handle unsupported platform capabilities gracefully.
- Support accessible controls and semantic labels.

## 10. Example application

Create a complete Flutter example application containing:

- Default scanner.
- Minimal scanner.
- QR code scanner.
- Barcode scanner.
- Delivery tracking scanner.
- POS product scanner.
- Custom overlay scanner.
- Custom ClipPath scanner.
- Headless scanner.
- Gallery scanner.
- Continuous scanner.
- Scanner theme playground.

The theme playground must allow developers to change scanner colors, sizes, borders, shapes, animations, buttons, messages, and overlay opacity at runtime.

## 11. Testing

Implement:

- Unit tests.
- Widget tests.
- Controller tests.
- Configuration tests.
- Duplicate detection tests.
- Error handling tests.
- Custom builder tests.
- Lifecycle tests.
- Mock scanner engine.

Run Flutter analyze, Flutter test, Dart formatting, and package publishing dry-run checks.

Document physical-device tests that cannot be verified through automated tests.

## 12. Documentation

Generate:

- README.md
- CHANGELOG.md
- LICENSE
- AGENTS.md
- docs/ARCHITECTURE.md
- docs/INSTALLATION.md
- docs/GETTING_STARTED.md
- docs/CUSTOMIZATION.md
- docs/API_REFERENCE.md
- docs/PLATFORM_SETUP.md
- docs/EXAMPLES.md
- docs/TESTING.md
- docs/CONTRIBUTING.md

Include installation instructions, complete examples, Android and iOS configuration, customization properties, controller usage, migration guidance, and troubleshooting.

## 13. GitHub and CI/CD

Configure GitHub Actions for:

- Formatting checks.
- Static analysis.
- Unit and widget tests.
- Example application validation.
- Package publishing dry run.

Use semantic versioning.

Do not publish to pub.dev or create a production release without approval.

## 14. Acceptance criteria

The package is complete when:

- Developers can scan QR codes and barcodes.
- Developers can customize every package-owned UI component.
- Developers can replace the entire scanner UI.
- The scanner engine is independent of the default UI.
- Camera resources are managed safely.
- Default and headless integrations are documented.
- The example application demonstrates all supported customization features.
- Automated tests and static analysis pass.
- Platform limitations are clearly documented.

Deliver complete working source code, not pseudocode or incomplete placeholders.