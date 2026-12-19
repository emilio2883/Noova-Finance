import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/l10n/app_localizations.dart';
import 'package:noova_finance/theme/app_theme.dart';

import '../../shared/widgets/noova_logo.dart';
import '../../core/app_flags.dart';
import '../../core/app_locale.dart';
import '../../core/locale_provider.dart';
import '../../theme/app_motion.dart';
import '../../data/providers.dart';
import '../dashboard/providers/dashboard_provider.dart';
import '../loans/loans_providers.dart';
import '../../data/services/sample_data_service.dart';

/// First-run guided onboarding (5 pages). Swipe or use the buttons to move
/// forward; swipe back to return. No arrow or progress bar (cleaner look).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _totalSteps = 4;
  final PageController _controller = PageController();
  bool _wantsImport = false;
  final TextEditingController _nameCtrl = TextEditingController();
  String? _avatarPath;

  @override
  void dispose() {
    _controller.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final english = Localizations.localeOf(context).languageCode == 'en';
    final repo = await ref.read(settingsRepoProvider.future);
    final settings = await repo.get();
    settings.onboardingDone = true;
    final v = _nameCtrl.text.trim();
    settings.userName = v.isEmpty ? null : v;
    settings.avatarPath = (_avatarPath == null || _avatarPath!.isEmpty)
        ? null
        : _avatarPath;
    await repo.update(settings);
    AppFlags.onboardingDone = true;

    // Seed a starter tree so a brand-new account can record its first
    // movement immediately. Import users get the Y26 hierarchy (needed by the
    // Excel importer); "start from scratch" users get generic categories.
    final catRepo = await ref.read(categoryRepoProvider.future);
    if (_wantsImport) {
      await catRepo.seedDefaults();
    } else {
      await catRepo.seedGeneric(english: english);
    }

    // Offer sample data once, so a new user can explore the full value.
    if (mounted && !_wantsImport) {
      final l10n = AppLocalizations.of(context);
      final loadSample = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          title: Text(l10n.onboardReadyTitle),
          content: Text(l10n.onboardReadyBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.onboardManualStart),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.onboardLoadSample),
            ),
          ],
        ),
      );
      if (loadSample == true) {
        try {
          final isar = await ref.read(isarProvider.future);
          await SampleDataService(isar).seed();
          final s2 = await repo.get();
          s2.investmentsEnabled = true;
          s2.voiceEntryEnabled = true;
          s2.loansEnabled = true;
          s2.sampleDataLoaded = true;
          await repo.update(s2);
          AppFlags.investmentsEnabled = true;
          AppFlags.voiceEntryEnabled = true;
          AppFlags.loansEnabled = true;
          ref.read(investmentsEnabledProvider.notifier).state = true;
          ref.read(voiceEntryEnabledProvider.notifier).state = true;
          ref.read(loansEnabledProvider.notifier).state = true;
          ref.invalidate(settingsRepoProvider);
          ref.invalidate(categoryRepoProvider);
          ref.invalidate(transactionRepoProvider);
          ref.invalidate(budgetRepoProvider);
          ref.invalidate(recurringRepoProvider);
          ref.invalidate(savingsGoalRepoProvider);
          ref.invalidate(holdingRepoProvider);
          ref.invalidate(holdingsProvider);
          ref.invalidate(portfolioProvider);
          ref.invalidate(loanRepoProvider);
          ref.invalidate(loansListProvider);
          ref.invalidate(loansDebtProvider);
          ref.invalidate(dashboardProvider);
        } catch (_) {}
      }
    }
    if (!mounted) return;
    context.go(_wantsImport ? '/import' : '/dashboard');
  }

  void _go(int page) {
    _controller.animateToPage(
      page,
      duration: AppMotion.medium,
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildLocaleToggle(BuildContext context, AppTheme app) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return TextButton.icon(
      key: const ValueKey('onboardLanguage'),
      style: TextButton.styleFrom(foregroundColor: app.colors.onHero),
      onPressed: () => ref
          .read(localeModeProvider.notifier)
          .setMode(isEn ? AppLocaleMode.es : AppLocaleMode.en),
      icon: const Icon(Icons.language, size: 16),
      label: Text(isEn ? 'EN' : 'ES', style: const TextStyle(fontSize: 12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Scaffold(
      backgroundColor: app.colors.hero,
      body: SafeArea(
        child: Stack(
          children: [
            PageView(
              controller: _controller,
              children: [
                _page(
                  app,
                  0,
                  leading: const NoovaLogoImage(height: 44),
                  icon: Icons.account_balance_wallet_outlined,
                  title: AppLocalizations.of(context).onboardWelcomeTitle,
                  body: AppLocalizations.of(context).onboardWelcomeBody,
                  action: FilledButton(
                    onPressed: () => _go(1),
                    child: Text(AppLocalizations.of(context).onboardStart),
                  ),
                ),
                _featuresPage(app),
                _page(
                  app,
                  2,
                  icon: Icons.rocket_launch_outlined,
                  title: AppLocalizations.of(context).onboardHowToStartTitle,
                  body: AppLocalizations.of(context).onboardHowToStartBody,
                  action: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            setState(() => _wantsImport = true);
                            _go(3);
                          },
                          icon: const Icon(Icons.upload_file),
                          label: Text(
                            AppLocalizations.of(context).onboardImportExcel,
                          ),
                        ),
                      ),
                      SizedBox(height: app.spacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() => _wantsImport = false);
                            _go(3);
                          },
                          icon: const Icon(Icons.edit_note),
                          label: Text(
                            AppLocalizations.of(context)
                                .onboardStartFromScratch,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: app.colors.onHero,
                            side: BorderSide(
                              color: app.colors.onHero.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _profilePage(app),
              ],
            ),
            Positioned(
              top: 8,
              right: 12,
              child: _buildLocaleToggle(context, app),
            ),
          ],
        ),
      ),
    );
  }

  Widget _page(
    AppTheme app,
    int index, {
    required IconData icon,
    required String title,
    required String body,
    required Widget action,
    Widget? leading,
  }) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        app.spacing.lg,
        app.spacing.lg,
        app.spacing.lg,
        app.spacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: app.spacing.lg),
          Center(
            child: leading ?? Icon(icon, size: 72, color: app.colors.onHero),
          ),
          SizedBox(height: app.spacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: app.colors.onHero,
            ),
          ),
          SizedBox(height: app.spacing.md),
          Text(
            body,
            textAlign: TextAlign.center,
            softWrap: true,
            style: TextStyle(
              fontSize: 14,
              color: app.colors.onHero.withValues(alpha: 0.85),
            ),
          ),
          SizedBox(height: app.spacing.lg),
          action,
          SizedBox(height: app.spacing.md),
          _dots(app, index),
        ],
      ),
    );
  }

  Widget _profilePage(AppTheme app) {
    final l10n = AppLocalizations.of(context);
    final hasPhoto =
        _avatarPath != null &&
        _avatarPath!.isNotEmpty &&
        File(_avatarPath!).existsSync();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        app.spacing.lg,
        app.spacing.lg,
        app.spacing.lg,
        app.spacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Icon(
              Icons.person_outline,
              size: 72,
              color: app.colors.onHero,
            ),
          ),
          SizedBox(height: app.spacing.lg),
          Text(
            l10n.onboardProfileTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: app.colors.onHero,
            ),
          ),
          SizedBox(height: app.spacing.md),
          Text(
            l10n.onboardProfileBody,
            textAlign: TextAlign.center,
            softWrap: true,
            style: TextStyle(
              fontSize: 14,
              color: app.colors.onHero.withValues(alpha: 0.85),
            ),
          ),
          SizedBox(height: app.spacing.lg),
          Center(
            child: GestureDetector(
              onTap: () async {
                final res = await FilePicker.platform.pickFiles(
                  type: FileType.image,
                );
                final p = res?.files.single.path;
                if (p != null) setState(() => _avatarPath = p);
              },
              child: CircleAvatar(
                radius: 32,
                backgroundColor: app.colors.onHero.withValues(alpha: 0.15),
                backgroundImage: hasPhoto
                    ? FileImage(File(_avatarPath!))
                    : null,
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
              labelText: l10n.onboardNameLabel,
              labelStyle: TextStyle(
                color: app.colors.onHero.withValues(alpha: 0.8),
              ),
              filled: true,
              fillColor: app.colors.onHero.withValues(alpha: 0.08),
              border: OutlineInputBorder(borderRadius: app.radii.brMd),
            ),
          ),
          SizedBox(height: app.spacing.sm),
          FilledButton(
            onPressed: () {
              _finish();
            },
            child: Text(l10n.onboardContinue),
          ),
          TextButton(
            onPressed: () {
              _finish();
            },
            child: Text(
              l10n.onboardSkip,
              style: TextStyle(color: app.colors.onHero.withValues(alpha: 0.8)),
            ),
          ),
          SizedBox(height: app.spacing.md),
          _dots(app, 3),
        ],
      ),
    );
  }

  String _tr(String es, String en) =>
      Localizations.localeOf(context).languageCode == 'en' ? en : es;

  Widget _featuresPage(AppTheme app) {
    final l10n = AppLocalizations.of(context);
    final features = [
      (
        Icons.flash_on,
        _tr('Registro rápido', 'Quick entry'),
        _tr(
          'Anota gastos e ingresos en segundos.',
          'Log expenses and income in seconds.',
        ),
      ),
      (
        Icons.pie_chart_outline,
        _tr('Presupuestos', 'Budgets'),
        _tr(
          'Límites por categoría con alertas.',
          'Category limits with alerts.',
        ),
      ),
      (
        Icons.savings_outlined,
        _tr('Metas de ahorro', 'Savings goals'),
        _tr(
          'Aparta dinero y sigue tu progreso.',
          'Set money aside and track your progress.',
        ),
      ),
      (
        Icons.autorenew,
        _tr('Suscripciones', 'Subscriptions'),
        _tr(
          'Controla cobros recurrentes y su costo anual.',
          'Track recurring charges and their annual cost.',
        ),
      ),
      (
        Icons.trending_up,
        _tr('Inversiones', 'Investments'),
        _tr(
          'Portafolio, fondos (nav) y patrimonio neto.',
          'Portfolio, funds (NAV), and net worth.',
        ),
      ),
      (
        Icons.account_balance_outlined,
        _tr('Préstamos', 'Loans'),
        _tr(
          'Deudas, amortización y estrategias.',
          'Debts, amortization, and strategies.',
        ),
      ),
      (
        Icons.beach_access_outlined,
        _tr('Mi Retiro', 'My Retirement'),
        _tr(
          'Simula y compara productos privados de retiro.',
          'Simulate and compare private retirement products.',
        ),
      ),
      (
        Icons.bar_chart,
        _tr('Análisis', 'Analytics'),
        _tr(
          'Gráficas y comparativos por periodo.',
          'Charts and period comparisons.',
        ),
      ),
      (
        Icons.mic_none,
        _tr('Registro por voz', 'Voice entry'),
        _tr(
          'Dicta tus movimientos, 100% local.',
          'Dictate transactions, 100% local.',
        ),
      ),
      (
        Icons.backup_outlined,
        _tr('Respaldo', 'Backup'),
        _tr(
          'Exporta e importa todos tus datos.',
          'Export and import all your data.',
        ),
      ),
    ];
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final cols = scale > 1.5 ? 1 : (scale > 1.2 ? 2 : 3);
    final ratio = cols == 1 ? 3.2 : (cols == 2 ? 1.4 : 0.82);
    return Padding(
      padding: EdgeInsets.all(app.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: app.spacing.md),
          Text(
            l10n.onboardFeaturesTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: app.colors.onHero,
            ),
          ),
          SizedBox(height: app.spacing.sm),
          Text(
            l10n.onboardFeaturesSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: app.colors.onHero.withValues(alpha: 0.85),
            ),
          ),
          SizedBox(height: app.spacing.md),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.only(bottom: 16),
              crossAxisCount: cols,
              childAspectRatio: ratio,
              mainAxisSpacing: app.spacing.xs,
              crossAxisSpacing: app.spacing.xs,
              children: [
                for (final f in features)
                  Container(
                    padding: EdgeInsets.all(app.spacing.sm),
                    decoration: BoxDecoration(
                      color: app.colors.onHero.withValues(alpha: 0.08),
                      borderRadius: app.radii.brMd,
                      border: Border.all(
                        color: app.colors.onHero.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(f.$1, color: app.colors.onHero, size: 20),
                        const SizedBox(height: 4),
                        Text(
                          f.$2,
                          style: TextStyle(
                            color: app.colors.onHero,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Expanded(
                          child: Text(
                            f.$3,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: app.colors.onHero.withValues(alpha: 0.75),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: app.spacing.sm),
          FilledButton(
            onPressed: () => _go(2),
            child: Text(l10n.onboardContinue),
          ),
          SizedBox(height: app.spacing.md),
          _dots(app, 1),
        ],
      ),
    );
  }

  Widget _dots(AppTheme app, int index) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < _totalSteps; i++)
        Container(
          width: 8,
          height: 8,
          margin: EdgeInsets.symmetric(horizontal: app.spacing.xs),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == index
                ? app.colors.onHero
                : app.colors.onHero.withValues(alpha: 0.3),
          ),
        ),
    ],
  );
}
