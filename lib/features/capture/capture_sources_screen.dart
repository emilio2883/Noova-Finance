import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noova_finance/data/services/capture_sources.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../core/utils/i18n_lite.dart';
import 'capture_providers.dart';

/// Manage capture sources: learn a bank/wallet not in the built-in catalog
/// (Fase 0b). "Aprender" opens a 60s native window during which notifications
/// from any app are captured into the inbox; the user then saves the detected
/// package as a source. Custom sources are persisted and included in the
/// listener watch-list. Everything stays on device.
class CaptureSourcesScreen extends ConsumerStatefulWidget {
  const CaptureSourcesScreen({super.key});

  @override
  ConsumerState<CaptureSourcesScreen> createState() =>
      _CaptureSourcesScreenState();
}

class _CaptureSourcesScreenState extends ConsumerState<CaptureSourcesScreen> {
  List<Map<String, String>> _custom = [];
  bool _loaded = false;
  bool _learning = false;
  int _secsLeft = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final svc = await ref.read(notificationCaptureServiceProvider.future);
    final c = await svc.getCustomSources();
    if (mounted) {
      setState(() {
        _custom = c;
        _loaded = true;
      });
    }
  }

  Future<void> _startLearn() async {
    final svc = await ref.read(notificationCaptureServiceProvider.future);
    await svc.startLearning(60);
    setState(() {
      _learning = true;
      _secsLeft = 60;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secsLeft--);
      if (_secsLeft <= 0) {
        t.cancel();
        setState(() => _learning = false);
      }
    });
  }

  Future<void> _saveSource(String pkg) async {
    final nameCtl = TextEditingController(text: pkg);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(context, 'Guardar fuente', 'Save source')),
        content: TextField(
          controller: nameCtl,
          autofocus: true,
          decoration: InputDecoration(labelText: tr(context, 'Nombre', 'Name')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr(context, 'Cancelar', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, nameCtl.text.trim()),
            child: Text(tr(context, 'Guardar', 'Save')),
          ),
        ],
      ),
    );
    if (name == null) return;
    final svc = await ref.read(notificationCaptureServiceProvider.future);
    await svc.addCustomSource(pkg, name);
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'Fuente guardada. Ya se captura de esa app.',
              'Source saved. Now capturing from that app.',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _remove(String pkg) async {
    final svc = await ref.read(notificationCaptureServiceProvider.future);
    await svc.removeCustomSource(pkg);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    final pend = ref
        .watch(pendingCapturesProvider)
        .maybeWhen(data: (v) => v, orElse: () => const []);
    final knownPkgs = kCaptureSources.map((e) => e.packageName).toSet();
    final detected = <String>{};
    for (final p in pend) {
      final pkg = p.packageName;
      if (pkg.isNotEmpty &&
          !knownPkgs.contains(pkg) &&
          !_custom.any((e) => e['package'] == pkg)) {
        detected.add(pkg);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Fuentes de captura', 'Capture sources')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            tr(
              context,
              'Aprende tu banco o billetera. Con el permiso de notificaciones '
                  'concedido, toca "Aprender", abre tu app y haz un pago de '
                  'prueba; luego guarda la fuente detectada.',
              'Teach your bank or wallet. With notification access granted, '
                  'tap Learn, open your app and make a test payment; then save '
                  'the detected source.',
            ),
            style: TextStyle(fontSize: 13, color: c.textSecondary),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const ValueKey('capture_sources_learn'),
            onPressed: _learning ? null : _startLearn,
            icon: const Icon(Icons.school_outlined),
            label: Text(
              _learning
                  ? tr(
                      context,
                      'Aprendiendo… $_secsLeft s',
                      'Learning… $_secsLeft s',
                    )
                  : tr(
                      context,
                      'Aprender fuente (60 s)',
                      'Learn source (60 s)',
                    ),
            ),
          ),
          const SizedBox(height: 16),
          if (detected.isNotEmpty) ...[
            Text(
              tr(context, 'Fuentes detectadas', 'Detected sources'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            for (final pkg in detected)
              Card(
                child: ListTile(
                  title: Text(pkg),
                  trailing: FilledButton(
                    onPressed: () => _saveSource(pkg),
                    child: Text(tr(context, 'Guardar', 'Save')),
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
          Text(
            tr(context, 'Mis fuentes', 'My sources'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          if (_loaded && _custom.isEmpty)
            Text(
              tr(
                context,
                'Aún no has agregado fuentes.',
                'No sources added yet.',
              ),
              style: TextStyle(color: c.textSecondary),
            ),
          for (final s in _custom)
            Card(
              child: ListTile(
                title: Text(s['label'] ?? s['package'] ?? ''),
                subtitle: Text(s['package'] ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _remove(s['package'] ?? ''),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            tr(context, 'Incluidas de fábrica', 'Built-in'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          for (final s in kCaptureSources)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '• ${s.label}  (${s.country})',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}
