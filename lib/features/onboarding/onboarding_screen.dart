import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../shared/widgets/noova_logo.dart';
import '../../theme/app_motion.dart';
import '../../core/app_flags.dart';
import '../../core/services/notification_service.dart';
import '../../data/providers.dart';

/// First-run guided onboarding (4 steps). Sets AppSettings.onboardingDone=true.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _totalSteps = 4;
  int _step = 0;
  bool _wantsImport = false;
  String _currency = 'USD';
  bool _notif = false;

  Future<void> _finish() async {
    final repo = await ref.read(settingsRepoProvider.future);
    final settings = await repo.get();
    settings.onboardingDone = true;
    settings.defaultCurrency = _currency;
    if (_notif) {
      final granted = await NotificationService.requestPermission();
      if (granted) {
        settings.reminderEnabled = true;
        try {
          await NotificationService.scheduleDailyReminder(
              hour: settings.reminderHour, minute: settings.reminderMinute);
        } catch (_) {}
      }
    }
    await repo.update(settings);
    AppFlags.onboardingDone = true;
    if (!mounted) return;
    context.go(_wantsImport ? '/import' : '/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Scaffold(
      backgroundColor: app.colors.hero,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(app.spacing.lg),
          child: AnimatedSwitcher(
            duration: AppMotion.medium,
            child: _buildStep(app),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(AppTheme app) {
    switch (_step) {
      case 0:
        return _stepColumn(
          key: 's0',
          app: app,
          leading: const NoovaLogoImage(height: 44),
          icon: Icons.account_balance_wallet_outlined,
          title: 'Bienvenido a Noova Finance',
          body: 'Controla tus finanzas personales, 100% offline. '
              'Registra gastos en segundos y entiende tu dinero por quincena, mes y año.',
          action: FilledButton(
            onPressed: () => setState(() => _step = 1),
            child: const Text('Comenzar'),
          ),
        );
      case 1:
        return _stepColumn(
          key: 's1',
          app: app,
          icon: Icons.rocket_launch_outlined,
          title: '¿Cómo quieres empezar?',
          body: 'Puedes importar tu Excel de finanzas o comenzar desde cero y crear tus categorías.',
          action: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => setState(() {
                    _wantsImport = true;
                    _step = 2;
                  }),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Importar mi Excel'),
                ),
              ),
              SizedBox(height: app.spacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _wantsImport = false;
                    _step = 2;
                  }),
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Empezar de cero'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: app.colors.onHero,
                    side: BorderSide(color: app.colors.onHero.withValues(alpha: 0.6)),
                  ),
                ),
              ),
            ],
          ),
        );
      case 2:
        return _stepColumn(
          key: 's2',
          app: app,
          icon: Icons.tune,
          title: 'Personaliza',
          body: 'Elige tu moneda y activa un recordatorio diario para registrar tus movimientos.',
          action: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Moneda',
                  style: TextStyle(fontSize: 12, color: app.colors.onHero.withValues(alpha: 0.8))),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'USD', label: Text('USD (\$)')),
                  ButtonSegment(value: 'PAB', label: Text('PAB (B/.)')),
                ],
                selected: {_currency},
                onSelectionChanged: (s) => setState(() => _currency = s.first),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Recordatorio diario',
                    style: TextStyle(color: app.colors.onHero)),
                value: _notif,
                onChanged: (v) => setState(() => _notif = v),
              ),
              SizedBox(height: app.spacing.sm),
              FilledButton(
                onPressed: () => setState(() => _step = 3),
                child: const Text('Continuar'),
              ),
            ],
          ),
        );
      default:
        return _stepColumn(
          key: 's3',
          app: app,
          icon: Icons.lock_outline,
          title: 'Protege tu app (opcional)',
          body: 'Puedes activar un PIN o biometría más tarde en Ajustes → Seguridad. '
              'Tus datos se guardan solo en tu dispositivo.',
          action: FilledButton(
            onPressed: _finish,
            child: const Text('Listo'),
          ),
        );
    }
  }

  Widget _stepColumn({
    required String key,
    required AppTheme app,
    required IconData icon,
    required String title,
    required String body,
    required Widget action,
    Widget? leading,
  }) {
    return Column(
      key: ValueKey(key),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: app.radii.brXs,
          child: LinearProgressIndicator(
            value: (_step + 1) / _totalSteps,
            minHeight: 6,
            backgroundColor: app.colors.onHero.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation(app.colors.onHero),
          ),
        ),
        const Spacer(),
        Center(child: leading ?? Icon(icon, size: 72, color: app.colors.onHero)),
        SizedBox(height: app.spacing.lg),
        Text(title,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: app.colors.onHero)),
        SizedBox(height: app.spacing.md),
        Text(body,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 14,
                color: app.colors.onHero.withValues(alpha: 0.85))),
        const Spacer(),
        action,
        SizedBox(height: app.spacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _totalSteps; i++)
              Container(
                width: 8,
                height: 8,
                margin: EdgeInsets.symmetric(horizontal: app.spacing.xs),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _step
                      ? app.colors.onHero
                      : app.colors.onHero.withValues(alpha: 0.3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
