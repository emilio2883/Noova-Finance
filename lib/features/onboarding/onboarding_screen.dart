import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../core/utils/currency.dart';
import '../../core/utils/money_format.dart';

/// First-run guided onboarding (4 pages). Swipe or use the buttons to move
/// forward; swipe back to return. Animated progress dots, entrance fades and
/// immediate selection feedback (spec 041). A discreet "Saltar" is available.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _totalSteps = 4;
  final PageController _controller = PageController();
  int _index = 0;
  bool _wantsImport = false;
  String? _picked; // 'import' | 'manual' → immediate visual confirmation
  final TextEditingController _nameCtrl = TextEditingController();
  String? _avatarPath;
  int? _expandedFeature;
  String _currency = 'USD';

  @override
  void initState() {
    super.initState();
    _currency = _guessCurrency();
  }

  /// Best-effort default currency from the device country (LATAM), USD fallback.
  String _guessCurrency() {
    final code = WidgetsBinding.instance.platformDispatcher.locale.countryCode
        ?.toUpperCase();
    const map = {
      'PA': 'PAB',
      'MX': 'MXN',
      'CO': 'COP',
      'AR': 'ARS',
      'CL': 'CLP',
      'PE': 'PEN',
      'BR': 'BRL',
      'DO': 'DOP',
      'GT': 'GTQ',
      'CR': 'CRC',
      'PY': 'PYG',
      'UY': 'UYU',
      'BO': 'BOB',
      'HN': 'HNL',
      'NI': 'NIO',
    };
    return map[code] ?? 'USD';
  }

  @override
  void dispose() {
    _controller.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish({bool offerSample = true}) async {
    final english = Localizations.localeOf(context).languageCode == 'en';
    final repo = await ref.read(settingsRepoProvider.future);
    final settings = await repo.get();
    settings.onboardingDone = true;
    final v = _nameCtrl.text.trim();
    settings.userName = v.isEmpty ? null : v;
    settings.defaultCurrency = _currency;
    settings.avatarPath = (_avatarPath == null || _avatarPath!.isEmpty)
        ? null
        : _avatarPath;
    await repo.update(settings);
    AppFlags.onboardingDone = true;
    MoneyFormat.configure(currencyFor(_currency));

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
    if (mounted && offerSample && !_wantsImport) {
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

  void _skip() {
    HapticFeedback.selectionClick();
    _finish(offerSample: false);
  }

  void _go(int page) {
    _controller.animateToPage(
      page,
      duration: AppMotion.medium,
      curve: Curves.easeOutCubic,
    );
  }

  void _choose(bool import) {
    HapticFeedback.selectionClick();
    setState(() {
      _wantsImport = import;
      _picked = import ? 'import' : 'manual';
    });
    // Brief beat so the check/selection is perceived, then advance.
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted) _go(3);
    });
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
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: app.colors.hero,
      body: SafeArea(
        child: Stack(
          children: [
            PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _index = i),
              children: [
                _FadeSlideIn(
                  child: _page(
                    app,
                    leading: const NoovaLogoImage(height: 44),
                    icon: Icons.account_balance_wallet_outlined,
                    title: l10n.onboardWelcomeTitle,
                    body: l10n.onboardWelcomeBody,
                    action: FilledButton(
                      onPressed: () => _go(1),
                      child: Text(l10n.onboardStart),
                    ),
                  ),
                ),
                _FadeSlideIn(child: _featuresPage(app)),
                _FadeSlideIn(
                  child: _page(
                    app,
                    icon: Icons.rocket_launch_outlined,
                    title: l10n.onboardHowToStartTitle,
                    body: l10n.onboardHowToStartBody,
                    action: _choiceColumn(app),
                  ),
                ),
                _FadeSlideIn(child: _profilePage(app)),
              ],
            ),
            // Discreet skip (top-left) to enter the app fast.
            Positioned(
              top: 4,
              left: 8,
              child: TextButton(
                key: const ValueKey('onboardSkipTop'),
                style: TextButton.styleFrom(
                  foregroundColor: app.colors.onHero.withValues(alpha: 0.85),
                ),
                onPressed: _skip,
                child: Text(
                  _tr('Saltar', 'Skip'),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 8,
              child: _buildLocaleToggle(context, app),
            ),
            // Animated progress dots (overlay, so they animate across pages).
            Positioned(
              left: 0,
              right: 0,
              bottom: 8,
              child: Center(child: _dots(app)),
            ),
          ],
        ),
      ),
    );
  }

  EdgeInsets _pagePadding(AppTheme app) => EdgeInsets.fromLTRB(
    app.spacing.lg,
    app.spacing.lg,
    app.spacing.lg,
    app.spacing.lg + 28 + MediaQuery.viewInsetsOf(context).bottom,
  );

  Widget _page(
    AppTheme app, {
    required IconData icon,
    required String title,
    required String body,
    required Widget action,
    Widget? leading,
  }) {
    return SingleChildScrollView(
      padding: _pagePadding(app),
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
        ],
      ),
    );
  }

  Widget _choiceColumn(AppTheme app) {
    final l10n = AppLocalizations.of(context);
    final importSel = _picked == 'import';
    final manualSel = _picked == 'manual';
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const ValueKey('onboardChooseImport'),
            onPressed: () => _choose(true),
            icon: Icon(importSel ? Icons.check_circle : Icons.upload_file),
            label: Text(l10n.onboardImportExcel),
          ),
        ),
        SizedBox(height: app.spacing.sm),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const ValueKey('onboardChooseManual'),
            onPressed: () => _choose(false),
            icon: Icon(manualSel ? Icons.check_circle : Icons.edit_note),
            label: Text(l10n.onboardStartFromScratch),
            style: OutlinedButton.styleFrom(
              foregroundColor: manualSel ? app.colors.hero : app.colors.onHero,
              backgroundColor: manualSel ? app.colors.onHero : null,
              side: BorderSide(color: app.colors.onHero.withValues(alpha: 0.6)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _currencySelector(AppTheme app) {
    return InkWell(
      key: const ValueKey('onboardCurrency'),
      borderRadius: app.radii.brMd,
      onTap: () async {
        final picked = await showModalBottomSheet<String>(
          context: context,
          backgroundColor: app.colors.hero,
          builder: (ctx) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _tr('Elige tu moneda', 'Choose your currency'),
                    style: TextStyle(
                      color: app.colors.onHero,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                for (final m in kCurrencies)
                  ListTile(
                    title: Text(
                      '${m.code} · ${m.name}',
                      style: TextStyle(color: app.colors.onHero),
                    ),
                    subtitle: Text(
                      m.symbol,
                      style: TextStyle(
                        color: app.colors.onHero.withValues(alpha: 0.7),
                      ),
                    ),
                    trailing: m.code == _currency
                        ? Icon(Icons.check_circle, color: app.colors.onHero)
                        : null,
                    onTap: () => Navigator.pop(ctx, m.code),
                  ),
              ],
            ),
          ),
        );
        if (picked != null) setState(() => _currency = picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: app.colors.onHero.withValues(alpha: 0.08),
          borderRadius: app.radii.brMd,
        ),
        child: Row(
          children: [
            Icon(Icons.payments_outlined, color: app.colors.onHero, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _tr('Moneda', 'Currency'),
                style: TextStyle(color: app.colors.onHero),
              ),
            ),
            Text(
              _currency,
              style: TextStyle(
                color: app.colors.onHero,
                fontWeight: FontWeight.w700,
              ),
            ),
            Icon(Icons.unfold_more, color: app.colors.onHero, size: 18),
          ],
        ),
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
      padding: _pagePadding(app),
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
          _currencySelector(app),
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
              HapticFeedback.selectionClick();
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
        ],
      ),
    );
  }

  String _tr(String es, String en) =>
      Localizations.localeOf(context).languageCode == 'en' ? en : es;

  /// Feature highlights — 6 key benefits as interactive (tap-to-expand) cards.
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
        Icons.account_balance_outlined,
        _tr('Préstamos', 'Loans'),
        _tr(
          'Deudas, amortización y estrategias.',
          'Debts, amortization, and strategies.',
        ),
      ),
      (
        Icons.trending_up,
        _tr('Inversiones', 'Investments'),
        _tr(
          'Portafolio, fondos y patrimonio neto.',
          'Portfolio, funds, and net worth.',
        ),
      ),
      (
        Icons.mic_none,
        _tr('Registro por voz', 'Voice entry'),
        _tr('Dicta tus movimientos, 100% local.', 'Dictate moves, 100% local.'),
      ),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        app.spacing.lg,
        app.spacing.lg,
        app.spacing.lg,
        app.spacing.lg + 28,
      ),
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
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: features.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final f = features[i];
                final open = _expandedFeature == i;
                return InkWell(
                  borderRadius: app.radii.brMd,
                  onTap: () =>
                      setState(() => _expandedFeature = open ? null : i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: app.colors.onHero.withValues(
                        alpha: open ? 0.14 : 0.08,
                      ),
                      borderRadius: app.radii.brMd,
                      border: Border.all(
                        color: app.colors.onHero.withValues(
                          alpha: open ? 0.30 : 0.12,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(f.$1, color: app.colors.onHero, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                f.$2,
                                style: TextStyle(
                                  color: app.colors.onHero,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 200),
                                alignment: Alignment.topLeft,
                                child: Text(
                                  f.$3,
                                  maxLines: open ? null : 1,
                                  overflow: open
                                      ? TextOverflow.visible
                                      : TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: app.colors.onHero.withValues(
                                      alpha: 0.8,
                                    ),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: app.spacing.sm),
          FilledButton(
            key: const ValueKey('onboardFeaturesContinue'),
            onPressed: () => _go(2),
            child: Text(l10n.onboardContinue),
          ),
        ],
      ),
    );
  }

  Widget _dots(AppTheme app) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < _totalSteps; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: i == _index ? 20 : 8,
          decoration: BoxDecoration(
            color: i == _index
                ? app.colors.onHero
                : app.colors.onHero.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
    ],
  );
}

/// Fade + subtle slide-in when a page first appears (spec 041).
class _FadeSlideIn extends StatefulWidget {
  final Widget child;
  const _FadeSlideIn({required this.child});

  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  )..forward();
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _a,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(_a),
        child: widget.child,
      ),
    );
  }
}
