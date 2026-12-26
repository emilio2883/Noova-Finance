import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import 'app_flags.dart';
import '../data/services/pin_hasher.dart';
import '../data/services/pin_lockout.dart';
import '../features/auth/lock_screen.dart';
import '../features/budgets/budgets_screen.dart';
import '../features/budgets/budget_strategy_screen.dart';
import '../features/capture/capture_inbox_screen.dart';
import '../features/capture/merchant_rules_screen.dart';
import '../features/capture/capture_disclosure_screen.dart';
import '../features/capture/capture_sources_screen.dart';
import '../features/settings/screens/settings_currency_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/goals/goals_screen.dart';
import '../features/charts/charts_screen.dart';
import '../features/import/import_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/search/search_screen.dart';
import '../features/recurring/recurring_screen.dart';
import '../features/subscriptions/subscriptions_screen.dart';
import '../features/quincenal/quincenal_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/screens/settings_general_screen.dart';
import '../features/settings/screens/settings_appearance_screen.dart';
import '../features/settings/screens/settings_investments_screen.dart';
import '../features/settings/screens/settings_data_screen.dart';
import '../features/settings/screens/settings_advanced_screen.dart';
import '../features/settings/screens/settings_basic_screen.dart';
import '../features/settings/screens/settings_loans_screen.dart';
import '../features/settings/screens/settings_security_screen.dart';
import '../features/settings/screens/settings_language_screen.dart';
import '../features/settings/screens/settings_about_screen.dart';
import '../features/settings/screens/settings_privacy_screen.dart';
import '../features/investments/investments_screen.dart';
import '../features/loans/loans_screen.dart';
import '../features/loans/loan_edit_screen.dart';
import '../features/loans/loan_wizard_screen.dart';
import '../features/loans/loan_detail_screen.dart';
import '../features/retirement/retirement_screen.dart';
import '../features/retirement/products_screen.dart';
import '../features/retirement/education_screen.dart';
import '../features/settings/screens/settings_retirement_screen.dart';

/// Session-level auth state. [pinRequired] is cached once at startup
/// (main.dart reads settings after opening the DB); [unlocked] resets
/// on every app restart.
class UnlockState {
  UnlockState._();
  static final UnlockState instance = UnlockState._();
  bool pinRequired = false;
  bool unlocked = false;
}

/// App navigation with PIN lock redirect (US8).
GoRouter buildRouter() {
  return GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (loc == '/lock') return null;
      if (UnlockState.instance.pinRequired && !UnlockState.instance.unlocked) {
        return '/lock';
      }
      if (!AppFlags.onboardingDone && loc != '/onboarding') {
        return '/onboarding';
      }
      if (AppFlags.onboardingDone && loc == '/onboarding') {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/lock', builder: (context, state) => const LockGate()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: DashboardScreen()),
      ),
      GoRoute(
        path: '/quincenal',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: QuincenalScreen()),
      ),
      GoRoute(
        path: '/charts',
        builder: (context, state) => const ChartsScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/recurring',
        builder: (context, state) => const RecurringScreen(),
      ),
      GoRoute(
        path: '/subscriptions',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SubscriptionsScreen()),
      ),
      GoRoute(
        path: '/budgets',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: BudgetsScreen()),
      ),
      GoRoute(
        path: '/budget-strategy',
        builder: (context, state) => const BudgetStrategyScreen(),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/import',
        builder: (context, state) => const ImportScreen(),
      ),
      GoRoute(
        path: '/goals',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: GoalsScreen()),
      ),
      GoRoute(
        path: '/investments',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: InvestmentsScreen()),
      ),
      GoRoute(
        path: '/retirement',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: RetirementScreen()),
      ),
      GoRoute(
        path: '/retirement/products',
        builder: (context, state) => const ProductsScreen(),
      ),
      GoRoute(
        path: '/retirement/education',
        builder: (context, state) => const EducationScreen(),
      ),
      GoRoute(
        path: '/loans',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoansScreen()),
      ),
      GoRoute(
        path: '/loans/new',
        builder: (context, state) => const LoanWizardScreen(),
      ),
      GoRoute(
        path: '/loans/:id',
        builder: (context, state) => LoanDetailScreen(
          id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/loans/:id/edit',
        builder: (context, state) => LoanEditScreen(
          loanId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      // Ajustes agrupados (ADR-005): el hub `/settings` anida las seis
      // subpantallas de grupo como rutas hijas. `context.push` desde el hub
      // apila la hija sobre el índice (el back regresa al hub) y la pestaña
      // "Ajustes" sigue resaltada (startsWith('/settings')). Un solo nivel de
      // profundidad garantiza ≤2 toques (FR-003/FR-006).
      GoRoute(
        path: '/capture/inbox',
        builder: (context, state) => const CaptureInboxScreen(),
      ),
      GoRoute(
        path: '/capture/rules',
        builder: (context, state) => const MerchantRulesScreen(),
      ),
      GoRoute(
        path: '/capture/disclosure',
        builder: (context, state) => const CaptureDisclosureScreen(),
      ),
      GoRoute(
        path: '/capture/sources',
        builder: (context, state) => const CaptureSourcesScreen(),
      ),
      GoRoute(
        path: '/settings/moneda',
        builder: (context, state) => const SettingsCurrencyScreen(),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SettingsScreen()),
        routes: [
          GoRoute(
            path: 'general',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsGeneralScreen()),
          ),
          GoRoute(
            path: 'apariencia',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsAppearanceScreen()),
          ),
          GoRoute(
            path: 'inversiones',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsInvestmentsScreen()),
          ),
          GoRoute(
            path: 'datos',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsDataScreen()),
          ),
          GoRoute(
            path: 'avanzadas',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsAdvancedScreen()),
          ),
          GoRoute(
            path: 'basicas',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsBasicScreen()),
          ),
          GoRoute(
            path: 'retiro',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsRetirementScreen()),
          ),
          GoRoute(
            path: 'prestamos',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsLoansScreen()),
          ),
          GoRoute(
            path: 'seguridad',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsSecurityScreen()),
          ),
          GoRoute(
            path: 'idioma',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsLanguageScreen()),
          ),
          GoRoute(
            path: 'acerca',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsAboutScreen()),
          ),
          GoRoute(
            path: 'privacy',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsPrivacyScreen()),
          ),
        ],
      ),
    ],
  );
}

/// Wraps LockScreen with settings lookup.
class LockGate extends ConsumerWidget {
  const LockGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsRepoProvider);
    return settingsAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        body: Center(
          child: Text(AppLocalizations.of(context).appErrorGeneric('$e')),
        ),
      ),
      data: (repo) => FutureBuilder(
        future: repo.get(),
        builder: (context, snap) {
          final settings = snap.data;
          final stored = settings?.pinHash;
          if (stored == null || stored.isEmpty) {
            // No PIN configured: go straight to dashboard
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) context.go('/dashboard');
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final isLegacy = PinHasher.isLegacyPin(stored);
          final int pinLength;
          final Future<bool> Function(String) verifyPin;

          if (isLegacy) {
            // Compatibility route: verify against the legacy clear value in
            // constant time, then opportunistically migrate to v2 (fire-and-
            // forget) so a failed boot migration still hardens after login.
            pinLength = stored.length;
            verifyPin = (pin) async {
              final ok = PinHasher.constantTimeEquals(
                utf8.encode(pin),
                utf8.encode(stored),
              );
              if (ok) {
                unawaited(() async {
                  try {
                    final v2 = await PinHasher.hash(stored);
                    final s = await repo.get();
                    s.pinHash = v2;
                    await repo.update(s);
                  } catch (_) {
                    // Retried next login/startup; never blocks the unlock.
                  }
                }());
              }
              return ok;
            };
          } else {
            // v2 credential: length from the credential's `len` field.
            try {
              pinLength = PinHasher.parse(stored).length;
            } catch (_) {
              // Unknown/malformed format → fail closed below (verify returns
              // false); UI still renders 4 dots. Requires PIN re-setup.
              return _failClosed(context);
            }
            verifyPin = (pin) async {
              try {
                return await PinHasher.verify(pin, stored);
              } catch (_) {
                return false;
              }
            };
          }

          final lockout = const PinLockout().evaluate(
            settings!,
            DateTime.now(),
          );

          return LockScreen(
            verifyPin: verifyPin,
            pinLength: pinLength,
            initialLockout: lockout,
            onFailure: () async {
              final s = await repo.get();
              final next = await PinLockout(repo: repo)
                  .recordFailure(s, DateTime.now());
              return const PinLockout().evaluate(next, DateTime.now());
            },
            onSuccess: () async {
              final s = await repo.get();
              await PinLockout(repo: repo).recordSuccess(s);
            },
            biometricEnabled: settings.biometricEnabled,
            authenticateBiometric: () => ref
                .read(biometricServiceProvider)
                .authenticate(AppLocalizations.of(context).lockBiometricReason),
            onUnlocked: () {
              UnlockState.instance.unlocked = true;
              context.go('/dashboard');
            },
          );
        },
      ),
    );
  }

  /// Malformed credential: never unlock (fail closed). Renders a locked screen
  /// whose verifier always returns false; the user must reconfigure the PIN.
  Widget _failClosed(BuildContext context) {
    return LockScreen(
      verifyPin: (_) async => false,
      pinLength: 4,
      onUnlocked: () {},
    );
  }
}
