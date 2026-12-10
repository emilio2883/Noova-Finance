import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import 'capture_providers.dart';
import '../../core/utils/i18n_lite.dart';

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
          Text(tr(context, 'Captura automática de pagos con Google Wallet', 'Automatic payment capture with Google Wallet'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
            tr(
              context,
              'Noova usa el permiso de “Acceso a notificaciones” con un único fin: '
              'leer las notificaciones de Google Wallet cuando haces una compra y '
              'registrarla como gasto pendiente de aprobación.',
              'Noova uses the "Notification access" permission for a single '
              'purpose: to read Google Wallet notifications when you make a '
              'purchase and record it as a pending expense for approval.'),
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
            label: Text(tr(context, 'Abrir ajustes de notificaciones', 'Open notification settings')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('disclosureInbox'),
            onPressed: () => context.push('/capture/inbox'),
            child: Text(tr(context, 'Ir a la bandeja de capturas', 'Go to the capture inbox')),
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
