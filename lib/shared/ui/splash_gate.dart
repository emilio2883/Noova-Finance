import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_flags.dart';

/// Branded launch intro (spec 039): a "circular reveal" that uncovers the app
/// from the centre while the Nova mark fades out. Runs once on cold start and
/// disappears as soon as it finishes.
///
/// It is OFF by default and only enabled by `main()` (which sets
/// [AppFlags.showSplash]); widget tests build `NoovaApp` directly, so they get
/// the plain child with no animation and no pending ticker.
class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  static const Color _bg = Color(0xFF071C2C); // brand navy
  AnimationController? _c;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    if (!AppFlags.showSplash) _done = true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_done || _c != null || !AppFlags.showSplash) return;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _c =
        AnimationController(
            vsync: this,
            duration: Duration(milliseconds: reduceMotion ? 1 : 900),
          )
          ..addStatusListener((s) {
            if (s == AnimationStatus.completed && mounted) {
              setState(() => _done = true);
            }
          })
          ..forward();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    if (_done || _c == null) return child;

    final size = MediaQuery.sizeOf(context);
    final maxR =
        math.sqrt(math.pow(size.width / 2, 2) + math.pow(size.height / 2, 2)) *
        1.15; // slight overshoot so corners are fully uncovered

    return Stack(
      children: [
        child,
        Positioned.fill(
          child: AbsorbPointer(
            child: AnimatedBuilder(
              animation: _c!,
              builder: (context, _) {
                final t = Curves.easeInOutCubic.transform(_c!.value);
                final r = t * maxR;
                final logoOpacity = (1 - t * 1.4).clamp(0.0, 1.0);
                return Stack(
                  children: [
                    // Navy layer clipped to "everything except a growing
                    // centred circle" — the hole reveals the app underneath.
                    ClipPath(
                      clipper: _RevealHoleClipper(radius: r),
                      child: Container(color: _bg),
                    ),
                    if (logoOpacity > 0)
                      Center(
                        child: Opacity(
                          opacity: logoOpacity,
                          child: Image.asset(
                            'assets/brand/noova_mark.png',
                            width: 96,
                            height: 96,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _RevealHoleClipper extends CustomClipper<Path> {
  final double radius;
  _RevealHoleClipper({required this.radius});

  @override
  Path getClip(Size size) {
    final center = size.center(Offset.zero);
    final path = Path()
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..fillType = PathFillType.evenOdd;
    return path;
  }

  @override
  bool shouldReclip(_RevealHoleClipper oldClipper) =>
      oldClipper.radius != radius;
}
