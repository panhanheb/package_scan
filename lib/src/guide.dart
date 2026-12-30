import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'animation.dart' show scannerReducedMotion;
import 'config.dart';
import 'overlay.dart';

/// One line of advice on a [ScannerGuidePage].
@immutable
class ScannerGuideTip {
  const ScannerGuideTip({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

/// A small label shown over the picture, such as a kind of code to scan.
@immutable
class ScannerGuideLabel {
  const ScannerGuideLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;
}

/// One step of a [ScannerGuideScreen].
@immutable
class ScannerGuidePage {
  const ScannerGuidePage({
    required this.title,
    required this.background,
    this.tips = const <ScannerGuideTip>[],
    this.labels = const <ScannerGuideLabel>[],
    this.showFrame = true,
  });

  final String title;

  /// Fills the top of the page, typically an [Image] with [BoxFit.cover].
  final Widget background;
  final List<ScannerGuideTip> tips;
  final List<ScannerGuideLabel> labels;

  /// Whether to draw the dotted scan frame over [background].
  final bool showFrame;
}

/// Swipeable onboarding that explains how to scan before the camera opens.
///
/// It never touches the camera. Show the scanner from [onDone], and remember
/// in the application whether the guide has been seen.
class ScannerGuideScreen extends StatefulWidget {
  const ScannerGuideScreen({
    required this.pages,
    required this.onDone,
    this.onSkip,
    this.localization = const ScannerLocalization(),
    this.sheetColor = const Color(0xFFF8F8F8),
    this.foregroundColor = const Color(0xFF231F20),
    this.secondaryColor = const Color(0xFF6B6B6B),
    this.reducedMotion,
    super.key,
  }) : assert(pages.length > 0, 'pages must not be empty');

  final List<ScannerGuidePage> pages;

  /// Called from the button on the last page.
  final VoidCallback onDone;

  /// Called when the guide is skipped. Falls back to [onDone].
  final VoidCallback? onSkip;
  final ScannerLocalization localization;

  /// Background of the sheet holding the title and tips.
  final Color sheetColor;

  /// Title and tip headings, and the fill of the button.
  final Color foregroundColor;

  /// Tip descriptions.
  final Color secondaryColor;

  /// Override the platform reduced-motion setting. Null respects MediaQuery.
  final bool? reducedMotion;

  @override
  State<ScannerGuideScreen> createState() => _ScannerGuideScreenState();
}

class _ScannerGuideScreenState extends State<ScannerGuideScreen> {
  static const double _sheetRadius = 24;

  /// Fill behind the controls drawn over the picture, dark enough for white
  /// text on any image.
  static const Color _pictureChrome = Color(0x99000000);

  final PageController _pages = PageController();
  int _index = 0;

  bool get _isLast => _index >= widget.pages.length - 1;

  void _next() {
    if (_isLast) {
      widget.onDone();
    } else if (scannerReducedMotion(context, override: widget.reducedMotion)) {
      _pages.jumpToPage(_index + 1);
    } else {
      unawaited(
        _pages.animateToPage(
          _index + 1,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Material(
      color: widget.sheetColor,
      child: Column(
        children: <Widget>[
          Expanded(
            child: Stack(
              children: <Widget>[
                PageView.builder(
                  controller: _pages,
                  itemCount: widget.pages.length,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) => _page(widget.pages[index]),
                ),
                _header(),
              ],
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: widget.foregroundColor,
                  foregroundColor: widget.sheetColor,
                  minimumSize: const Size.fromHeight(56),
                  shape: const StadiumBorder(),
                  textStyle: _text(16, FontWeight.w500),
                ),
                onPressed: _next,
                child: Text(
                  _isLast
                      ? widget.localization.guideDone
                      : widget.localization.guideNext,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// Text in the application's own font family.
  TextStyle _text(double size, FontWeight weight, [Color? color]) =>
      (Theme.of(context).textTheme.bodyMedium ?? const TextStyle()).copyWith(
        fontSize: size,
        fontWeight: weight,
        color: color,
      );

  Widget _header() => SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
      child: SizedBox(
        height: 48,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                label: '${_index + 1} / ${widget.pages.length}',
                child: Row(
                  children: <Widget>[
                    for (var i = 0; i < widget.pages.length; i++)
                      Flexible(
                        child: Container(
                          width: i == _index ? 26 : 16,
                          height: 5,
                          margin: const EdgeInsetsDirectional.only(end: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(
                              alpha: i == _index ? 1 : 0.4,
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!_isLast)
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: _pictureChrome,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  textStyle: _text(14, FontWeight.w500, Colors.white),
                ),
                onPressed: widget.onSkip ?? widget.onDone,
                child: Text(widget.localization.guideSkip),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _page(ScannerGuidePage page) => LayoutBuilder(
    builder: (context, constraints) {
      final pictureHeight = constraints.maxHeight * 0.58;
      return Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: pictureHeight,
            child: _picture(page),
          ),
          Positioned(
            top: pictureHeight - _sheetRadius,
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.sheetColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(_sheetRadius),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 8),
                child: _sheet(page),
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _picture(ScannerGuidePage page) => Stack(
    fit: StackFit.expand,
    children: <Widget>[
      page.background,
      Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top + 60,
          bottom: _sheetRadius + 12,
        ),
        child: Column(
          children: <Widget>[
            Expanded(
              child: page.showFrame
                  ? const _GuideFrame()
                  : const SizedBox.shrink(),
            ),
            if (page.labels.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  spacing: 6,
                  children: <Widget>[
                    for (final label in page.labels) _label(label),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _label(ScannerGuideLabel label) => Container(
    decoration: BoxDecoration(
      color: _pictureChrome,
      borderRadius: BorderRadius.circular(16),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(label.icon, size: 13, color: Colors.white),
        const SizedBox(width: 5),
        Text(label.text, style: _text(11, FontWeight.w500, Colors.white)),
      ],
    ),
  );

  Widget _sheet(ScannerGuidePage page) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Semantics(
        header: true,
        child: Text(
          page.title,
          style: _text(22, FontWeight.w600, widget.foregroundColor),
        ),
      ),
      const SizedBox(height: 18),
      for (final tip in page.tips)
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(tip.icon, size: 24, color: widget.foregroundColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      tip.title,
                      style: _text(15, FontWeight.w600, widget.foregroundColor),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tip.description,
                      style: _text(14, FontWeight.w400, widget.secondaryColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }
}

/// A square of dots inside curved corner marks, sized to the space it gets.
class _GuideFrame extends StatelessWidget {
  const _GuideFrame();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = math.min(constraints.biggest.shortestSide, 264.0);
      // Too small to read as a frame, as on a phone held sideways.
      if (side < 80) return const SizedBox.shrink();
      return Center(
        child: SizedBox.square(
          dimension: side,
          child: CustomPaint(
            painter: const _DotGridPainter(),
            child: ScannerOverlay(
              config: ScannerOverlayConfig(
                width: side,
                height: side,
                cornerRadius: 16,
                cornerLength: 20,
                roundedCorners: true,
                opacity: 0,
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 12.0;
    final count = ((size.width - inset * 2) / 13).round();
    final step = (size.width - inset * 2) / count;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.6);
    for (var row = 0; row <= count; row++) {
      for (var column = 0; column <= count; column++) {
        canvas.drawCircle(
          Offset(inset + column * step, inset + row * step),
          1,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter oldDelegate) => false;
}
