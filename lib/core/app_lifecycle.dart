import 'package:go_router/go_router.dart';

/// Destination the app should enter on cold start or resume (spec 004).
enum EntryDestination { onboarding, lock, dashboard, preserve }

/// Grace period antes de que un retorno del segundo plano vuelva a exigir el
/// desbloqueo. DEFAULT `Duration.zero` ⇒ re-bloqueo inmediato (ADR-009, por
/// primacía de seguridad). Es la única fuente de verdad: cambiarla a
/// `Duration(seconds: N)` no requiere tocar la lógica de [shouldRelockOnResume].
const Duration kRelockGracePeriod = Duration.zero;

/// Pure decision function: ¿debe re-bloquearse la app al volver del segundo
/// plano? (spec 009, FR-001..FR-003/FR-012/FR-013).
///
/// - Sin PIN ⇒ `false` (no-op; el comportamiento del Cambio 2 queda intacto).
/// - Sin paso por segundo plano (cold start / primer resume) ⇒ `false`
///   ([wentToBackground] es `false`), así el arranque no se adelanta (FR-007).
/// - Con PIN y background: re-bloquea si la duración en segundo plano alcanza
///   el [grace] configurado.
bool shouldRelockOnResume({
  required bool pinRequired,
  required bool wentToBackground,
  required Duration backgroundDuration,
  Duration grace = kRelockGracePeriod,
}) {
  if (!pinRequired) return false;
  if (!wentToBackground) return false;
  return backgroundDuration >= grace;
}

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
