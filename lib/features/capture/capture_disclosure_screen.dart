import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import 'capture_providers.dart';

/// Prominent disclosure required for Google Play (sensitive permission).
/// Reused both as a screen and (inline text) on first enable.
class CaptureDisclosureScreen extends ConsumerWidget {
  const CaptureDisclosureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Acceso a notificaciones')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(Icons.security_outlined, size: 48, color: c.primary),
          const SizedBox(height: 12),
          const Text('Captura automática de pagos con Google Wallet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
            'Noova usa el permiso de “Acceso a notificaciones” con un único fin: '
            'leer las notificaciones de Google Wallet cuando haces una compra y '
            'registrarla como gasto pendiente de aprobación.',
            style: TextStyle(fontSize: 14, color: c.textSecondary),
          ),
          const SizedBox(height: 12),
          _bullet(context, 'Solo se leen notificaciones de Google Wallet '
              '(com.google.android.apps.walletnfcrel).'),
          _bullet(context, 'Todo el procesamiento ocurre en tu dispositivo. '
              'No se envía nada a la nube.'),
          _bullet(context, 'Solo se guardan los últimos 4 dígitos de la tarjeta. '
              'Nunca el número completo.'),
          _bullet(context, 'Es opcional (opt-in) y puedes desactivarlo o revocar '
              'el permiso cuando quieras.'),
          _bullet(context, 'Nunca se solicitan SMS ni se leen otras apps.'),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const ValueKey('disclosureOpenSettings'),
            onPressed: () async {
              final svc =
                  await ref.read(notificationCaptureServiceProvider.future);
              await svc.openSettings();
            },
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Abrir ajustes de notificaciones'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('disclosureInbox'),
            onPressed: () => context.push('/capture/inbox'),
            child: const Text('Ir a la bandeja de capturas'),
          ),
        ],
      ),
    );
  }

  Widget _bullet(BuildContext context, String text) {
    final c = context.app.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, size: 16, color: c.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: TextStyle(fontSize: 13, color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
}
