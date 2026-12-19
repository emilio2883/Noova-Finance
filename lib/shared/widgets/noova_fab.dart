import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/i18n_lite.dart';
import '../../data/providers.dart';
import 'noova_logo.dart';

/// Draggable Noova logo button shown over the page.
/// - Single tap: opens the action (e.g. quick-add).
/// - Long press then drag: move it anywhere on screen (position persisted).
///
/// It renders through the root Overlay so it floats above content and the
/// bottom navigation. Place it in a Scaffold.floatingActionButton slot; the
/// widget itself renders a zero-size box and manages the overlay entry.
class NoovaFab extends ConsumerStatefulWidget {
  final VoidCallback onTap;

  /// When false the floating button is hidden entirely. Use it on read-only
  /// screens (e.g. charts) where a quick-add button would only cover content.
  final bool visible;

  const NoovaFab({super.key, required this.onTap, this.visible = true});

  @override
  ConsumerState<NoovaFab> createState() => _NoovaFabState();
}

class _NoovaFabState extends ConsumerState<NoovaFab> {
  static const double _size = 58;
  OverlayEntry? _entry;
  ModalRoute<dynamic>? _route;
  Offset _frac = const Offset(0.85, 0.78);
  Offset? _pos;
  Offset _startPos = Offset.zero;
  bool _dragging = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      _route?.secondaryAnimation?.removeListener(_onRouteAnimation);
      _route = route;
      _route?.secondaryAnimation?.addListener(_onRouteAnimation);
    }
  }

  void _onRouteAnimation() {
    _entry?.markNeedsBuild();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadFrac();
      if (!mounted) return;
      _entry = OverlayEntry(builder: _buildOverlay);
      Overlay.of(context, rootOverlay: true).insert(_entry!);
    });
  }

  @override
  void didUpdateWidget(NoovaFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) {
      _entry?.markNeedsBuild();
    }
  }

  Future<void> _loadFrac() async {
    final repo = await ref.read(settingsRepoProvider.future);
    final s = await repo.get();
    if (mounted) {
      setState(() => _frac = Offset(s.fabFracX, s.fabFracY));
    }
  }

  Future<void> _persist() async {
    final repo = await ref.read(settingsRepoProvider.future);
    final s = await repo.get();
    s.fabFracX = _frac.dx;
    s.fabFracY = _frac.dy;
    await repo.update(s);
  }

  @override
  void dispose() {
    _route?.secondaryAnimation?.removeListener(_onRouteAnimation);
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  Widget _buildOverlay(BuildContext context) {
    // A modal bottom sheet keeps the dashboard route behind it. Hide the
    // floating FAB while that route is not current so it cannot cover forms.
    if (!widget.visible) {
      return const SizedBox.shrink();
    }
    if (_route != null && !_route!.isCurrent) {
      return const SizedBox.shrink();
    }
    final mq = MediaQuery.of(context).size;
    final maxX = (mq.width - _size).clamp(0.0, double.infinity);
    final maxY = (mq.height - _size).clamp(0.0, double.infinity);
    final base = _pos ?? Offset(_frac.dx * maxX, _frac.dy * maxY);
    final left = base.dx.clamp(0.0, maxX);
    final top = base.dy.clamp(0.0, maxY);
    return Stack(
      children: [
        Positioned(
          left: left,
          top: top,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onLongPressStart: (_) {
              _dragging = true;
              _startPos = Offset(left, top);
              _entry?.markNeedsBuild();
            },
            onLongPressMoveUpdate: (d) {
              if (!_dragging) return;
              _pos = Offset(
                (_startPos.dx + d.offsetFromOrigin.dx).clamp(0.0, maxX),
                (_startPos.dy + d.offsetFromOrigin.dy).clamp(0.0, maxY),
              );
              _entry?.markNeedsBuild();
            },
            onLongPressEnd: (_) async {
              _dragging = false;
              if (_pos != null && maxX > 0 && maxY > 0) {
                _frac = Offset(_pos!.dx / maxX, _pos!.dy / maxY);
                _pos = null;
                await _persist();
              }
              _entry?.markNeedsBuild();
            },
            child: Semantics(
              button: true,
              label: tr(context, 'Agregar movimiento', 'Add transaction'),
              excludeSemantics: true,
              child: Material(
                elevation: 6,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                color: Colors.transparent,
                child: const SizedBox(
                  width: _size,
                  height: _size,
                  child: NoovaMarkImage(size: _size),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
