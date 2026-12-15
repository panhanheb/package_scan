# Example application

From the repository root run:

```shell
cd example
flutter pub get
flutter run
```

The example menu contains:

1. **Default scanner** — full-screen scanner with standard controls.
2. **Minimal scanner** — camera-only view with package overlay and controls hidden.
3. **QR code scanner** — filters to QR codes.
4. **Barcode scanner** — selects common retail barcode formats.
5. **Delivery tracking** — validates results asynchronously before treating them as valid.
6. **POS product scanner** — shows a result bottom sheet and retail formats.
7. **Custom overlay** — circular painter overlay with a laser animation.
8. **Custom ClipPath** — replaces the overlay with a cutout clipper.
9. **Headless integration** — builds the camera, frame, and instruction UI using the engine directly.
10. **Scan from gallery** — injects `image_picker`; the control appears only where image analysis is supported.
11. **Continuous scanner** — continues after results and suppresses repeated codes for a configured window.
12. **Theme playground** — changes overlay opacity, shape, size, border, colors, animation, controls, and instruction text while active.

Delivery and POS examples are integration patterns only. They do not call a delivery API, product database, or payment service.
