import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_flags.dart';
import 'core/app_lifecycle.dart';
import 'core/app_locale.dart';
import 'core/locale_provider.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'core/theme_provider.dart';
import 'features/transaction/providers/draft_provider.dart';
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
    if (state != AppLifecycleState.resumed) return;
    onAppLifecycleChanged(
      router: _router,
      isResume: true,
      onboardingDone: AppFlags.onboardingDone,
      lockRequired: UnlockState.instance.pinRequired,
      unlocked: UnlockState.instance.unlocked,
      activeDraftCount: ref.read(activeDraftCountProvider),
    );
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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
    );
  }
}
