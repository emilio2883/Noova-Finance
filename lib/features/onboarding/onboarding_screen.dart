import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../shared/widgets/noova_logo.dart';
import '../../theme/app_motion.dart';
import '../../core/app_flags.dart';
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
  final TextEditingController _nameCtrl = TextEditingController();
  String? _avatarPath;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final repo = await ref.read(settingsRepoProvider.future);
    final settings = await repo.get();
    settings.onboardingDone = true;
    final v = _nameCtrl.text.trim();
    settings.userName = v.isEmpty ? null : v;
    settings.avatarPath = (_avatarPath == null || _avatarPath!.isEmpty) ? null : _avatarPath;
    await repo.update(settings);
    AppFlags.onboardingDone = true;
    if (!mounted) return;
    context.go(_wantsImport ? '/import' : '/dashboard');
  }

  void _next() => setState(() => _step = (_step + 1).clamp(0, _totalSteps - 1));
  void _back() => setState(() => _step = (_step - 1).clamp(0, _totalSteps - 1));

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
            onPressed: _next,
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
        final hasPhoto = _avatarPath != null &&
            _avatarPath!.isNotEmpty &&
            File(_avatarPath!).existsSync();
        return _stepColumn(
          key: 's2',
          app: app,
          icon: Icons.person_outline,
          title: 'Tu perfil (opcional)',
          body: 'Agrega tu nombre y foto para personalizar el saludo en Inicio. '
              'Puedes cambiarlo luego tocando tu avatar.',
          action: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: GestureDetector(
                  onTap: () async {
                    final res = await FilePicker.platform.pickFiles(type: FileType.image);
                    final p = res?.files.single.path;
                    if (p != null) setState(() => _avatarPath = p);
                  },
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: app.colors.onHero.withValues(alpha: 0.15),
                    backgroundImage: hasPhoto ? FileImage(File(_avatarPath!)) : null,
                    child: hasPhoto
                        ? null
                        : Icon(Icons.add_a_photo, color: app.colors.onHero),
                  ),
                ),
              ),
              SizedBox(height: app.spacing.md),
              TextField(
                controller: _nameCtrl,
                style: TextStyle(color: app.colors.onHero),
                decoration: InputDecoration(
                  labelText: 'Tu nombre',
                  labelStyle: TextStyle(color: app.colors.onHero.withValues(alpha: 0.8)),
                  filled: true,
                  fillColor: app.colors.onHero.withValues(alpha: 0.08),
                  border: OutlineInputBorder(borderRadius: app.radii.brMd),
                ),
              ),
              SizedBox(height: app.spacing.sm),
              FilledButton(onPressed: _next, child: const Text('Continuar')),
              TextButton(
                onPressed: _next,
                child: Text('Omitir por ahora',
                    style: TextStyle(color: app.colors.onHero.withValues(alpha: 0.8))),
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
        Row(
          children: [
            if (_step > 0)
              IconButton(
                icon: Icon(Icons.arrow_back, color: app.colors.onHero),
                onPressed: _back,
              )
            else
              const SizedBox(width: 48),
            Expanded(
              child: ClipRRect(
                borderRadius: app.radii.brXs,
                child: LinearProgressIndicator(
                  value: (_step + 1) / _totalSteps,
                  minHeight: 6,
                  backgroundColor: app.colors.onHero.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(app.colors.onHero),
                ),
              ),
            ),
            const SizedBox(width: 48),
          ],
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
