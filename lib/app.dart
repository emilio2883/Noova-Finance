import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_flags.dart';
import 'core/app_lifecycle.dart';
import 'core/app_locale.dart';
import 'core/locale_provider.dart';
import 'core/localizations/noova_localizations.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'core/theme_provider.dart';
import 'core/utils/currency.dart';
import 'core/utils/money_format.dart';
import 'shared/ui/splash_gate.dart';
import 'features/transaction/providers/draft_provider.dart';
import 'features/capture/capture_providers.dart';
import 'features/settings/settings_providers.dart';
import 'l10n/app_localizations.dart';

/// Root widget: reactive theme (light/dark) + a STABLE GoRouter instance
/// (built once) so switching the theme never resets navigation.
///
/// Also observes the app lifecycle: on resume it resets navigation to Inicio
/// (Dashboard) unless the user is mid-capture with a dirty draft, must unlock,
/// or must finish onboarding (spec 004).
class NoovaApp extends ConsumerStatefulWidget {
  const NoovaApp({super.key});

  @override
  ConsumerState<NoovaApp> createState() => _NoovaAppState();
}

class _NoovaAppState extends ConsumerState<NoovaApp>
    with WidgetsBindingObserver {
  final _router = buildRouter();

  /// Momento en que la app pasó a segundo plano (`paused`/`hidden`) con PIN
  /// configurado. `null` ⇒ no hay paso a background pendiente (cold start o ya
  /// consumido). Se usa para decidir el re-bloqueo al volver (spec 009, D1).
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Marcar el paso a segundo plano SOLO con PIN y solo en `paused`/`hidden`.
    // `inactive` y `detached` se ignoran para no re-bloquear por transitorios
    // (diálogos del sistema, centro de notificaciones, selector de apps…).
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (UnlockState.instance.pinRequired) {
        _backgroundedAt ??= DateTime.now();
      }
      return;
    }
    if (state != AppLifecycleState.resumed) return;

    // Re-bloqueo al volver del segundo plano (spec 009): si procede, re-armar
    // `unlocked=false`; el resolver existente (lock cuando lockRequired &&
    // !unlocked) devolverá `lock`. Sin PIN o sin background, no re-arma
    // (cold start intacto, FR-007).
    final wentToBackground = _backgroundedAt != null;
    final backgroundDuration = wentToBackground
        ? DateTime.now().difference(_backgroundedAt!)
        : Duration.zero;
    _backgroundedAt = null;
    if (shouldRelockOnResume(
      pinRequired: UnlockState.instance.pinRequired,
      wentToBackground: wentToBackground,
      backgroundDuration: backgroundDuration,
    )) {
      UnlockState.instance.unlocked = false;
    }

    onAppLifecycleChanged(
      router: _router,
      isResume: true,
      onboardingDone: AppFlags.onboardingDone,
      lockRequired: UnlockState.instance.pinRequired,
      unlocked: UnlockState.instance.unlocked,
      activeDraftCount: ref.read(activeDraftCountProvider),
    );
    _drainCaptures();
  }

  Future<void> _drainCaptures() async {
    try {
      final settings = await ref.read(appSettingsProvider.future);
      if (!settings.walletCaptureEnabled) return;
      final svc = await ref.read(notificationCaptureServiceProvider.future);
      final n = await svc.drain();
      if (n > 0) {
        ref.invalidate(pendingCapturesProvider);
        ref.invalidate(pendingCaptureCountProvider);
      }
    } catch (_) {}
  }

  /// Re-resolve the effective locale when the system locale changes while in
  /// Auto mode (spec US5 / FR-004). Cheap rebuild; the router stays stable.
  @override
  void didChangeLocales(List<Locale>? locales) {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    final localeMode = ref.watch(localeModeProvider);
    // Apply the user's display currency to the central money formatter.
    final appSettings = ref.watch(appSettingsProvider).valueOrNull;
    if (appSettings != null) {
      MoneyFormat.configure(currencyFor(appSettings.defaultCurrency));
    }
    final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final locale = resolveAppLocale(localeMode, systemLocale);
    return MaterialApp.router(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
      debugShowCheckedModeBanner: false,
      theme: NoovaTheme.lightTheme,
      darkTheme: NoovaTheme.darkTheme,
      themeMode: mode,
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: noovaLocalizationsDelegates,
      routerConfig: _router,
      builder: (context, child) =>
          SplashGate(child: child ?? const SizedBox.shrink()),
    );
  }
}
