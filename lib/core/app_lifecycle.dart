import 'package:go_router/go_router.dart';

/// Destination the app should enter on cold start or resume (spec 004).
enum EntryDestination { onboarding, lock, dashboard, preserve }

/// Pure resolver: single source of truth for the entry destination.
///
/// Precedence (spec.md): Onboarding > Bloqueo > destino (Inicio por defecto,
/// con la excepción de borrador SOLO en resume). A cold start ([isResume] =
/// false) nunca preserva un borrador, aunque el contador fuera > 0 (FR-013).
EntryDestination resolveEntryDestination({
  required bool isResume,
  required bool onboardingDone,
  required bool lockRequired,
  required bool unlocked,
  required int activeDraftCount,
}) {
  if (!onboardingDone) return EntryDestination.onboarding;
  if (lockRequired && !unlocked) return EntryDestination.lock;
  if (isResume && activeDraftCount > 0) return EntryDestination.preserve;
  return EntryDestination.dashboard;
}

/// The route to navigate to for [dest], or `null` when no navigation is needed
/// (preserve, or already at that location — idempotent no-op, D6/FR-014).
String? entryNavigationTarget(EntryDestination dest, String currentLocation) {
  switch (dest) {
    case EntryDestination.preserve:
      return null;
    case EntryDestination.onboarding:
      return currentLocation == '/onboarding' ? null : '/onboarding';
    case EntryDestination.lock:
      return currentLocation == '/lock' ? null : '/lock';
    case EntryDestination.dashboard:
      return currentLocation == '/dashboard' ? null : '/dashboard';
  }
}

/// Coordinator used by the root lifecycle observer. Resolves the entry
/// destination from the current app state and applies it to [router]
/// idempotently. Returns the resolved destination (handy for tests/logs).
EntryDestination onAppLifecycleChanged({
  required GoRouter router,
  required bool isResume,
  required bool onboardingDone,
  required bool lockRequired,
  required bool unlocked,
  required int activeDraftCount,
}) {
  final dest = resolveEntryDestination(
    isResume: isResume,
    onboardingDone: onboardingDone,
    lockRequired: lockRequired,
    unlocked: unlocked,
    activeDraftCount: activeDraftCount,
  );
  final current = router.routerDelegate.currentConfiguration.uri.path;
  final target = entryNavigationTarget(dest, current);
  if (target != null) {
    router.go(target);
  }
  return dest;
}
