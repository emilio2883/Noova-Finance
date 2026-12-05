import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import 'app_flags.dart';
import '../features/auth/lock_screen.dart';
import '../features/budgets/budgets_screen.dart';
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
import '../features/settings/screens/settings_language_screen.dart';
import '../features/settings/screens/settings_about_screen.dart';
import '../features/investments/investments_screen.dart';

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
      if (loc.startsWith('/investments') && !AppFlags.investmentsEnabled) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/lock',
        builder: (context, state) => const LockGate(),
      ),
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
        builder: (context, state) => const SubscriptionsScreen(),
      ),
      GoRoute(
        path: '/budgets',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: BudgetsScreen()),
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
        builder: (context, state) => const InvestmentsScreen(),
      ),
      // Ajustes agrupados (ADR-005): el hub `/settings` anida las seis
      // subpantallas de grupo como rutas hijas. `context.push` desde el hub
      // apila la hija sobre el índice (el back regresa al hub) y la pestaña
      // "Ajustes" sigue resaltada (startsWith('/settings')). Un solo nivel de
      // profundidad garantiza ≤2 toques (FR-003/FR-006).
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SettingsScreen()),
        routes: [
          GoRoute(
            path: 'general',
            builder: (context, state) => const SettingsGeneralScreen(),
          ),
          GoRoute(
            path: 'apariencia',
            builder: (context, state) => const SettingsAppearanceScreen(),
          ),
          GoRoute(
            path: 'inversiones',
            builder: (context, state) => const SettingsInvestmentsScreen(),
          ),
          GoRoute(
            path: 'datos',
            builder: (context, state) => const SettingsDataScreen(),
          ),
          GoRoute(
            path: 'idioma',
            builder: (context, state) => const SettingsLanguageScreen(),
          ),
          GoRoute(
            path: 'acerca',
            builder: (context, state) => const SettingsAboutScreen(),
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
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
          body: Center(
              child: Text(AppLocalizations.of(context).appErrorGeneric('$e')))),
      data: (repo) => FutureBuilder(
        future: repo.get(),
        builder: (context, snap) {
          final pin = snap.data?.pinHash;
          if (pin == null || pin.isEmpty) {
            // No PIN configured: go straight to dashboard
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) context.go('/dashboard');
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return LockScreen(
            pinHash: pin,
            biometricEnabled: snap.data?.biometricEnabled ?? false,
            onUnlocked: () {
              UnlockState.instance.unlocked = true;
              context.go('/dashboard');
            },
          );
        },
      ),
    );
  }
}
