import 'package:flutter/material.dart';

/// Lightweight pulsing placeholder used while a screen loads.
/// Matches the app's card/hero radii so the transition to real content is calm.
class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final BorderRadius? radius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  late final Animation<double> _opacity =
      Tween<double>(begin: 0.35, end: 0.75).animate(
    CurvedAnimation(parent: _c, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: widget.radius ?? BorderRadius.circular(14),
        ),
      ),
    );
  }
}

/// Skeleton that approximates the dashboard layout (hero + stacked cards).
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: const [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SkeletonBox(height: 132, radius: BorderRadius.all(Radius.circular(20))),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SkeletonBox(height: 84),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SkeletonBox(height: 72),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              Expanded(child: SkeletonBox(height: 64)),
              SizedBox(width: 12),
              Expanded(child: SkeletonBox(height: 64)),
            ],
          ),
        ),
      ],
    );
  }
}
