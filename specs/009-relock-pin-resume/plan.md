# Plan técnico — Re-bloqueo de PIN al volver del segundo plano

**Feature**: `009-relock-pin-resume` (G3 — seguridad)
**Spec fuente**: `specs/009-relock-pin-resume/spec.md`
**ADR**: `specs/009-relock-pin-resume/adr/ADR-009-relock-pin-resume.md`
**Fecha**: 2026-12-04 · **Rama de trabajo**: `main` (no se crea branch en esta tarea; solo artefactos en `specs/009-…/`)
**Estado**: Draft de diseño (no implementado)

> Documento de **qué y cómo** construir. No contiene código de producción. La implementación se
> ejecuta en la tarea T2 (`t_2eec457b`, assignee `noova-ui`) siguiendo este plan y el ciclo TDD de
> la constitución (Art. III). **No** toca dinero (Art. V no aplica).

---

## 1. Objetivo

Con **PIN configurado**, al volver del segundo plano la app debe **volver a exigir el desbloqueo**
antes de mostrar contenido. El mecanismo **reutiliza** el `WidgetsBindingObserver` y el resolver
`resolveEntryDestination` del Cambio 2: basta con **re-armar `UnlockState.unlocked = false`** en la
transición `paused`→`resumed` (con grace period configurable, default 0), y el resolver —cuya
precedencia ya es `Onboarding > Bloqueo > …`— devuelve `lock`. Tras desbloquear se va a **Inicio**
(`LockGate.onUnlocked` ya hace `go('/dashboard')`). Sin PIN, el comportamiento del Cambio 2 queda
**intacto**. Precedencia clave: **SEGURIDAD > borrador** (con PIN, el borrador no se preserva
visible; el resume va a `/lock` y tras unlock a Inicio).

Alcance y out-of-scope se heredan literalmente de `spec.md`.

---

## 2. Hallazgos de inspección (estado actual del código)

`graphify` **no está disponible** en el entorno (`command -v graphify` → `NO_GRAPHIFY`; solo se
menciona en `AGENTS.md` como fuente de verdad deseada). El análisis de impacto se realizó por
**inspección directa** de `lib/` y `test/` (lectura de archivos y `ripgrep`). Hallazgos verificables:

| # | Archivo | Hallazgo relevante (verificado) |
|---|---------|----------------------------------|
| 1 | `lib/core/router.dart:31-36` | `UnlockState` (singleton): `bool pinRequired=false`, `bool unlocked=false`. `unlocked` arranca `false` en cada proceso. |
| 2 | `lib/core/router.dart:42-58` | `redirect` síncrono: `if (loc=='/lock') return null;` → `if (pinRequired && !unlocked) return '/lock';` … **Recargar `unlocked=false` basta para que la guarda redirija a `/lock`.** No requiere cambios. |
| 3 | `lib/core/router.dart:156-191` | `LockGate` → `LockScreen`; `onUnlocked` ejecuta `UnlockState.instance.unlocked = true; context.go('/dashboard')` (`:183-186`). **Tras unlock ya va a Inicio.** No requiere cambios. |
| 4 | `lib/core/app_lifecycle.dart:11-22` | `resolveEntryDestination(...)` puro. Precedencia: `!onboardingDone`→onboarding; `lockRequired && !unlocked`→**lock**; `isResume && activeDraftCount>0`→preserve; si no→dashboard. **La regla SEGURIDAD > borrador ya está codificada por el orden** (lock se evalúa antes que preserve). |
| 5 | `lib/core/app_lifecycle.dart:42-63` | `onAppLifecycleChanged(...)` coordinador: resuelve y aplica `go(target)` sólo si difiere de la ruta actual (idempotente, D6). |
| 6 | `lib/app.dart:27-54` | `_NoovaAppState with WidgetsBindingObserver` **ya existe**. `didChangeAppLifecycleState` **hoy ignora todo salvo `resumed`** (`:45 if (state != resumed) return;`) y delega en `onAppLifecycleChanged` con `pinRequired`/`unlocked` actuales. **Aquí se añade el re-armado y el manejo de `paused`.** |
| 7 | `lib/app.dart:29` | `final _router = buildRouter();` — instancia **estable** (creada una vez). El observer debe seguir usándola. |
| 8 | `lib/main.dart:37` | `UnlockState.instance.pinRequired = settings.pinHash?.isNotEmpty ?? false;`. `unlocked` no se toca aquí ⇒ **cold start con PIN cae en `/lock`** por la guarda. No cambia. |
| 9 | `lib/features/transaction/quick_add_modal.dart:42-100` | **Segundo** `WidgetsBindingObserver`. En `resumed` (`:89`): si `_hasDraftData` → return (preserva borrador); si está vacío → `maybePop()` post-frame. **Interacción a cuidar** con el observer raíz (ver D8). |
| 10 | `lib/features/auth/lock_screen.dart:11-19` | `LockScreen({pinHash, onUnlocked})`: **solo PIN con keypad**; 3 strikes → cooldown 30 s. **No existe** desbloqueo biométrico implementado. |
| 11 | `pubspec.yaml:38` | `local_auth: ^2.3.0` **declarada** (e `flutter_secure_storage ^9.2.2` en `:39`), pero **no se usa en `lib/`** (0 imports de `local_auth`). |
| 12 | `lib/data/models/app_settings.dart:13` / `:72` | Campo `bool biometricEnabled = false`. **Siempre `false`**: `pin_setup.dart:38` y `settings_data_screen.dart:190` fuerzan `false`; **no hay toggle** que lo active. Ruta biométrica **inerte hoy**. |
| 13 | `lib/features/settings/widgets/pin_setup.dart:88,54` | `settings.pinHash = pin;` y comparación `first != settings.pinHash` → el PIN se guarda en **claro** (a pesar del nombre `pinHash`). **Riesgo residual** (ADR-009 §Threat model). |
| 14 | `test/app_lifecycle_test.dart:176-192` | Ya existe test `paused→resumed aterriza en Inicio` — pero con `pinRequired=false`. **Confirma que añadir `paused` handling no rompe** y sirve de base para el caso con PIN. |
| 15 | `test/features/auth/lock_screen_test.dart` | Cubre PIN correcto/incorrecto y `LockGate` unlock→`/dashboard`. Base para tests biométricos con flag. |
| 16 | `lib/main.dart` / `app.dart` | No hay `restorationScopeId` (heredado del análisis del Cambio 2). No aplica. |

### 2.1 Consecuencia de impacto (resumen)

- **Cambio de bajo radio.** Se toca `lib/app.dart` (manejar `paused` + re-armar), `lib/core/app_lifecycle.dart`
  (función pura `shouldRelockOnResume` + constante de grace) y, opcional/dormido, `lib/features/auth/lock_screen.dart`
  (biometría inyectable).
- **`router.dart` NO cambia**: la guarda (`pinRequired && !unlocked`→`/lock`) y `LockGate.onUnlocked`→`/dashboard`
  ya producen exactamente el destino buscado una vez re-armado `unlocked=false`.
- **Sin cambios de modelo de datos** ni de dinero (Art. V no aplica). Sin migraciones.
- La precedencia **SEGURIDAD > borrador ya emerge del orden del resolver**; no se codifica lógica nueva de precedencia.

---

## 3. Enfoque técnico (decisiones de diseño)

### D1 — Disparo: `paused`→`resumed`, ignorar `inactive` (y `detached`)
Se amplica el observer raíz (`app.dart`) para **registrar** el paso a segundo plano y evaluar en `resumed`:
- Al recibir `AppLifecycleState.paused` (o `hidden` como equivalente de plataforma): guardar
  `_backgroundedAt = DateTime.now()` **si `pinRequired`** (no-op si no hay PIN → coste cero).
- Al recibir `resumed`: si `_backgroundedAt != null`, calcular `duration = now - _backgroundedAt`,
  evaluar `shouldRelockOnResume(...)` (D2), re-armar si procede, y luego delegar en
  `onAppLifecycleChanged(...)`. Resetear `_backgroundedAt = null`.
- `inactive`: **se ignora** (no se marca background). Evita re-bloquear por diálogos del sistema,
  centro de notificaciones, selector de apps, permisos o llamadas superpuestas.
- `detached`: ignorar.

> `hidden` se trata como señal de background en plataformas que lo emiten antes de `paused` (Android
> moderno: `inactive`→`hidden`→`paused`). Marcar en `hidden` es equivalente e idempotente; el umbral
> de grace se mide desde la primera marca.

### D2 — Grace period: constante configurable, DEFAULT 0 s (re-bloqueo inmediato)
- Constante nombrada en `app_lifecycle.dart`: `const Duration kRelockGracePeriod = Duration.zero;`
  (única fuente de verdad; cambiar a `Duration(seconds: N)` no requiere tocar la lógica).
- Función **pura y testeable** (FR-012):
  ```dart
  bool shouldRelockOnResume({
    required bool pinRequired,
    required bool wentToBackground,     // se observó un paused/hidden previo
    required Duration backgroundDuration,
    Duration grace = Duration.zero,
  }) {
    if (!pinRequired) return false;       // sin PIN: no-op (comportamiento Cambio 2 intacto)
    if (!wentToBackground) return false;  // cold start / primer resume: NO re-armar (FR-007)
    return backgroundDuration >= grace;   // grace == 0 ⇒ siempre true al volver del background
  }
  ```
- **Decisión de grace:** default **0 s** por primacía de seguridad (spec: SEGURIDAD > todo). Un grace
  > 0 abre una ventana temporal explotable (STRIDE: elevación de privilegios / fuga de información
  por hand-off rápido). La fricción de re-teclear PIN tras cada cambio de app es el coste aceptado;
  si producto quiere suavizarla, se ajusta la constante (un único punto).

### D3 — Re-armado + reutilización del resolver (FR-010/FR-011)
En `resumed`, antes de delegar:
```dart
if (shouldRelockOnResume(...)) {
  UnlockState.instance.unlocked = false; // re-arma el bloqueo
}
onAppLifecycleChanged(
  router: _router, isResume: true,
  onboardingDone: AppFlags.onboardingDone,
  lockRequired: UnlockState.instance.pinRequired,
  unlocked: UnlockState.instance.unlocked,        // false ⇒ resolver = lock
  activeDraftCount: ref.read(activeDraftCountProvider),
);
```
Como `resolveEntryDestination` evalúa `lockRequired && !unlocked` **antes** que `preserve`, el
destino es `lock` **aunque haya borrador** — sin lógica extra. `router.go('/lock')` reemplaza la pila
(no `push`), de modo que no queda contenido debajo. **No se crea un segundo resolver.**

### D4 — Precedencia SEGURIDAD > borrador (FR-005/FR-014)
Se satisface **por construcción** (orden del resolver). Al resolver `lock`:
- `router.go('/lock')` navega fuera de la pantalla/ruta actual ⇒ el `QuickAddModal` se **desmonta**
  (`dispose` → decrementa el contador de borrador) y su contenido deja de renderizarse.
- **El borrador no se preserva ni se restaura** tras el unlock (el destino post-unlock es Inicio,
  no el borrador). Esto **supersede** el edge case de spec 004 ("tras desbloquear vuelve al borrador").
- Requisito de no-fuga (FR-014): el `go('/lock')` es atómico dentro del frame de `resumed`; no debe
  haber un frame intermedio con el borrador visible sobre `/dashboard` (ver test de regresión y D6).
- Sin PIN: `shouldRelockOnResume` → `false`, el resolver llega a la rama `preserve` y el borrador se
  conserva (comportamiento Cambio 2 intacto, FR-006).

### D5 — Biometría en `LockScreen` (FR-008) — punto de extensión inyectable
Hoy **no hay** implementación biométrica (hallazgo #10/#11/#12) y `biometricEnabled` siempre es
`false` (sin UI de activación). Este cambio **cablea** el punto de extensión para que, cuando exista
activación, funcione:
- Añadir parámetros **opcionales** a `LockScreen` (compatibles con los tests existentes):
  ```dart
  const LockScreen({
    required this.pinHash,
    required this.onUnlocked,
    this.biometricEnabled = false,
    this.authenticateBiometric, // Future<bool> Function()?  (inyectable en tests)
  });
  ```
- Si `biometricEnabled == true`: mostrar un botón "Desbloquear con biometría" y, opcionalmente,
  disparar el prompt al montar. Al pulsar: `final ok = await (authenticateBiometric ?? _defaultBiometric)();`
  Si `ok` → `widget.onUnlocked()` (mismo camino que el PIN ⇒ Inicio).
- Implementación por defecto con `local_auth` (`LocalAuthentication().authenticate(...)`), **sin**
  romper tests: los tests inyectan `authenticateBiometric: () async => true/false` y no tocan el
  platform channel.
- **Alcance:** cableado + tests con flag `true/false`. La **pantalla de activación** de biometría y
  el cómputo de `biometricEnabled` quedan **fuera de alcance** (spec §Out of scope); en producción la
  ruta es inerte hasta que exista dicho toggle.
- `LockGate` (`router.dart`) lee `AppSettings.biometricEnabled` y pasa el flag a `LockScreen`; si el
  flag es `false` (caso actual), comportamiento idéntico a hoy.

### D6 — Idempotencia y "sin parpadeo" (FR-009/FR-013)
`onAppLifecycleChanged` ya sólo navega si el destino difiere de la ruta actual (D6 del Cambio 2).
Reanudar estando en `/lock` → `entryNavigationTarget(lock, '/lock') == null` → **no-op**. Múltiples
`paused→resumed` producen el mismo destino.

### D7 — Cold start intacto (FR-007)
`unlocked` arranca `false` (`router.dart:35`) y `_backgroundedAt` es `null` al iniciar ⇒
`wentToBackground == false` ⇒ `shouldRelockOnResume == false`; el arranque con PIN sigue cayendo en
`/lock` por la guarda existente. El re-bloqueo **no** se dispara "antes del primer unlock".

### D8 — Interacción con el observer de `QuickAddModal` (multi-observer)
Hay **dos** `WidgetsBindingObserver` que reaccionan a `resumed`: el raíz (`app.dart`, registrado
primero en `initState` de la app) y el de `QuickAddModal`. Flutter invoca los observers en orden de
registro, así que el raíz navega a `/lock` **antes** de que corra el del modal. Consecuencias a
respetar en la implementación de T2:
- El handler del modal ya guarda `if (!mounted) return;` en el `postFrame` de `maybePop`
  (`quick_add_modal.dart:96`) → si el raíz ya navegó y desmontó el modal, el `maybePop` es no-op seguro.
- Con PIN + borrador *dirty*: el raíz navega a `/lock` (SEGURIDAD > borrador); el modal se desmonta y
  su `dispose` libera el contador. El `if (_hasDraftData) return;` del modal **no** estorba porque ya
  no está montado.
- Sin PIN: el raíz resuelve `preserve`/`dashboard`; el modal mantiene su comportamiento. Sin doble
  navegación (el raíz es idempotente y el modal, con `_hasDraftData`, retorna).

### D9 — Memoria y datos en reposo (riesgo residual, fuera de alcance)
El bloqueo es una **barrera de UI**, no cifrado: tras el unlock los datos viven en memoria/Isar. Un
atacante con acceso root al dispositivo o a la BD Isar puede leer datos y el PIN (guardado en claro,
hallazgo #13). Este cambio **cierra la fuga por hand-off casual del dispositivo** (el vector descrito),
no el acceso forense. Se documenta como riesgo residual en ADR-009; endurecer PIN/cifrado es cambio
aparte.

### D10 — i18n (Arb es/en)
Cualquier **cadena nueva** visible (p. ej. etiqueta del botón biométrico "Desbloquear con huella" y el
mensaje del prompt) MUST añadirse a `AppLocalizations` (ARB es/en) según el patrón del Cambio 4,
respetando `test/l10n/no_hardcoded_strings_test.dart`. Las cadenas ya existentes de `LockScreen`
("Ingresa tu PIN", "Espera …") se mantienen; si se tocan, migrarlas a l10n.

---

## 4. Diagrama de decisión

**A) Ciclo de vida en el observer raíz (nuevo flujo):**

```mermaid
flowchart TD
  E[Evento de ciclo de vida] --> S{state}
  S -- paused / hidden --> M{pinRequired?}
  M -- sí --> MK[_backgroundedAt = now] --> W
  M -- no --> W[no-op]
  S -- inactive --> IG[ignorar: no marcar background]
  S -- detached --> IG
  S -- resumed --> R{_backgroundedAt != null?}
  R -- no --> COLD[resolver con wentToBackground=false; cold start intacto]
  R -- sí --> G{shouldRelockOnResume pinRequired, duration>=grace}
  G -- sí --> REARM[unlocked = false] --> RES[onAppLifecycleChanged -> resolveEntryDestination]
  G -- no --> RES
  RES --> D{resolveEntryDestination}
  D -- pinRequired && !unlocked --> LCK[/lock]
  D -- sin PIN && draft>0 --> PRS[preserve]
  D -- sin PIN --> DSH[/dashboard]
  COLD --> D
```

**B) Tabla de destinos del resume:**

| Condición (resume) | Re-armar | Destino | Acción |
|---|---|---|---|
| `pinRequired && wentToBackground && duration >= grace` | sí | `lock` | `go('/lock')` si no estamos ya ahí |
| `pinRequired && !wentToBackground` (cold start) | no | `lock` (por guarda existente) | cubierto por `main.dart` |
| `pinRequired && duration < grace` (grace>0) | no | `dashboard`/`preserve` | normal |
| `!pinRequired && draft>0` | no | `preserve` | no navegar |
| `!pinRequired && draft==0` | no | `dashboard` | `go('/dashboard')` |

---

## 5. Archivos a crear / modificar

> **Esta tarea (G3-T1) NO toca código.** Tabla para la tarea de implementación T2 (`t_2eec457b`).

| Tipo | Ruta | Cambio |
|------|------|--------|
| **Modificar** | `lib/core/app_lifecycle.dart` | Añadir `const Duration kRelockGracePeriod = Duration.zero;` y la función pura `shouldRelockOnResume({pinRequired, wentToBackground, backgroundDuration, grace})`. Sin tocar `resolveEntryDestination`/`onAppLifecycleChanged`. |
| **Modificar** | `lib/app.dart` | En `_NoovaAppState`: campo `DateTime? _backgroundedAt`; manejar `paused`/`hidden` (marcar) e `inactive`/`detached` (ignorar); en `resumed` evaluar `shouldRelockOnResume`, re-armar `UnlockState.instance.unlocked=false` si aplica y **luego** delegar en `onAppLifecycleChanged` (reutiliza `_router` estable + `ref.read(activeDraftCountProvider)`). |
| **Modificar** | `lib/features/auth/lock_screen.dart` | Parámetros opcionales `biometricEnabled` + `authenticateBiometric` (DI); botón/prompt biométrico condicionado; `onSuccess → onUnlocked`. Sin romper la firma existente. Default con `local_auth`. |
| **Modificar** | `lib/core/router.dart` (`LockGate`) | Leer `AppSettings.biometricEnabled` y pasarlo a `LockScreen`. **La guarda `redirect`, `resolveEntryDestination` y `onUnlocked`→`/dashboard` NO cambian.** |
| **Modificar** | `lib/l10n/*.arb` (+ generados) | Cadenas nuevas de biometría (es/en). |
| **Sin cambios** | `lib/core/router.dart` (`redirect`, `UnlockState`, rutas) | La guarda y el destino post-unlock ya son correctos. |
| **Sin cambios** | `lib/main.dart`, `lib/core/app_flags.dart`, `lib/data/models/app_settings.dart` | `pinRequired`/`unlocked`/`biometricEnabled` ya existen. |
| **Nuevo/Ampliar** | `test/core/app_lifecycle_test.dart` (o `test/app_lifecycle_test.dart`) | Unit tests de `shouldRelockOnResume` (matriz D2) + casos idempotencia. |
| **Ampliar** | `test/app_lifecycle_test.dart` | Widget: `paused→resumed` con PIN → `/lock`; unlock→`/dashboard`; sin PIN→`/dashboard`; borrador no visible con PIN. |
| **Ampliar** | `test/features/auth/lock_screen_test.dart` | Biometría: `biometricEnabled=true` + `authenticateBiometric:()=>true` → `onUnlocked`; `false`→no botón; fallo→permanece. |

---

## 6. Plan TDD / pruebas (orden Red → Green → Refactor)

La constitución exige test que falla primero (Art. III). Orden propuesto:

1. **Unit — `shouldRelockOnResume`** (`test/core/app_lifecycle_test.dart` o `test/app_lifecycle_test.dart`):
   - `pinRequired=false` + cualquier estado → `false` (sin regresión sin PIN).
   - `pinRequired=true, wentToBackground=false` → `false` (**cold start / primer resume no re-arma**, FR-007).
   - `pinRequired=true, wentToBackground=true, duration>=0, grace=0` → `true` (FR-001).
   - `pinRequired=true, wentToBackground=true, duration<grace, grace=2s` → `false` (FR-003).
   - `pinRequired=true, wentToBackground=true, duration>=grace, grace=2s` → `true` (FR-003).
   - Determinismo: misma entrada → misma salida (FR-013).
2. **Widget — con PIN: paused→resumed → `/lock`** (`test/app_lifecycle_test.dart`):
   - `pinRequired=true, unlocked=true`; `router.go('/goals')`; `observer.didChangeAppLifecycleState(paused)`; `…(resumed)` → `_path == '/lock'`; `LockScreen` visible; sin frame con contenido (FR-001/FR-002/SC-001).
3. **Widget — con PIN: unlock → Inicio** (amplía `lock_screen_test.dart` o reutiliza su patrón):
   - En `/lock`, introducir PIN correcto → `_path == '/dashboard'` (FR-004/SC-002).
4. **Widget — con PIN + borrador *dirty*: no visible, → `/lock`, tras unlock → Inicio** (FR-005/FR-014):
   - Incrementar `activeDraftCountProvider`, `paused→resumed` → `/lock`; verificar que no se renderiza el modal; unlock → `/dashboard`.
5. **Widget — sin PIN: resume → Inicio** (regresión, FR-006/SC-003):
   - `pinRequired=false`; desde `/goals`; `paused→resumed` → `/dashboard`.
6. **Widget — sin PIN + borrador: preserva** (regresión, FR-006):
   - `pinRequired=false`; draft>0; `resumed` → permanece en la pantalla, no navega.
7. **Widget — `inactive`→`resumed` NO re-bloquea** (FR-002/SC-004):
   - `pinRequired=true, unlocked=true`; `inactive` luego `resumed` (sin `paused`) → permanece desbloqueado (no `/lock`).
8. **Widget — idempotencia** (FR-009/FR-013):
   - Ya en `/lock`; `resumed` → sin navegación extra; múltiples resumes → mismo destino.
9. **Widget — cold start con PIN** (FR-007): `buildRouter()` con `pinRequired=true, unlocked=false` → `/lock` (base ya en `lock_screen_test.dart`).
10. **Widget — biometría** (FR-008): `LockScreen(biometricEnabled:true, authenticateBiometric:() async=>true)` → `onUnlocked` invocado; con `false` no hay botón; con `()=>false` permanece en `/lock`.

**Refactor:** extraer la lógica de disparo a `shouldRelockOnResume` (puro) para que los tests 2–8 no dependan de relojes reales (usar `wentToBackground`/`backgroundDuration` inyectables).

Verificación final (harness del repo): `dart format` **solo archivos tocados**; `flutter analyze` (0);
`flutter test` (verde, sin romper las 224 actuales); `dart run tool/check_raw_values.dart` (exit 0) si
no se añaden valores crudos.

Matriz de trazabilidad FR → prueba:

| FR | Prueba |
|----|--------|
| FR-001 | 2 (paused→resumed con PIN → /lock) |
| FR-002 | 7 (inactive no re-bloquea) |
| FR-003 | 1 (unit grace), 8 |
| FR-004 | 3 (unlock→Inicio) |
| FR-005 | 4 (borrador no visible con PIN) |
| FR-006 | 5, 6 (sin PIN regresión) |
| FR-007 | 9 (cold start) + unit 1 |
| FR-008 | 10 (biometría) |
| FR-009 | 8 (idempotencia) |
| FR-010 | 2/3 (reutiliza resolver; no nuevo resolver) |
| FR-011 | 1 + 9 |
| FR-012 | 1 (función pura) |
| FR-013 | 1, 8 |
| FR-014 | 4 |

---

## 7. Constitution Check

| Artículo | Principio | Cómo lo cumple este plan |
|----------|-----------|--------------------------|
| **I — Offline-First** | Todo funciona sin red | El re-bloqueo es 100% local (estado en memoria + `local_auth`); sin red. |
| **II — Privacy by Design** | Datos no salen del dispositivo | No hay red ni telemetría. Se **reduce** la exposición local (contenido oculto al retomar) y se documenta el riesgo residual del PIN en claro (art. II reforzado, no degradado). |
| **III — Test-First (NO NEGOCIABLE)** | Rojo→verde | §6 ordena: `shouldRelockOnResume` puro primero; luego widget por escenario. Nada de código sin test rojo. |
| **IV — Simplicity & YAGNI** | Mínimo viable | Se **reutiliza** el observer y el resolver existentes; sólo se añade una función pura + un campo + una constante. Biometría queda como punto de extensión inyectable (dormido), sin UI de activación (fuera de alcance). |
| **V — Data Integrity** | Decimal, nunca float | **No aplica**: no se toca dinero ni cálculos monetarios. Se deja constancia para el revisor. |
| **VI — UX Consistency** | Navegación consistente | Tras unlock siempre Inicio (coherente con Cambio 2); sin parpadeo (idempotencia); no se bloquea por transitorios (`inactive`). |

**Complexity Tracking:** sin violaciones. No se requieren excepciones justificadas.

---

## 8. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|--------|---------|-----------|
| Re-bloquear por `inactive` (fricción, falso positivo) | Mala UX | D1: sólo `paused`/`hidden` marcan background; `inactive` se ignora. Test 7. |
| Grace > 0 deja ventana explotable | Fuga en hand-off rápido | D2: default **0 s**; constante única; documentado en ADR-009. |
| Doble observer (raíz + `QuickAddModal`) navega dos veces | Navegación duplicada/parpadeo | D8: raíz primero e idempotente; `postFrame` del modal guarda `mounted`; sin PIN la rama `_hasDraftData` retorna. Tests 2,5,6. |
| Re-armar `unlocked=false` en cold start | Bloqueo prematuro / bucle | D7: `wentToBackground=false` en arranque ⇒ no re-arma; guarda existente maneja `/lock`. Test 9. |
| Borrador sigue visible un frame sobre Inicio | Fuga de contenido (FR-014) | D4: `go('/lock')` atómico en `resumed`; el modal se desmonta; test 4 verifica no render del borrador. |
| `LocalAuthentication` rompe tests por platform channel | Tests rojos | D5: DI `authenticateBiometric`; tests no tocan el channel; default solo en runtime real. |
| `biometricEnabled` siempre `false` ⇒ ruta muerta | Cobertura "de mentira" | Se prueba con flag `true` inyectado; se documenta que la activación es cambio aparte. |
| `pinRequired` cacheado no refleja cambio en caliente | Usuario que quita PIN sigue bloqueado hasta reiniciar | Aceptado (supuesto de spec); próximo cold start lo resuelve. |
| PIN en claro en Isar | Acceso forense | Riesgo residual documentado (ADR-009); endurecimiento es cambio separado. |

---

## 9. Preguntas abiertas / supuestos

1. **Grace period:** decidido **0 s** por defecto (seguridad). Si producto pide suavizar, cambiar
   `kRelockGracePeriod` (un solo punto). No bloquea.
2. **Biometría:** se implementa el punto de extensión (botón + DI), pero **no** la pantalla de
   activación; `biometricEnabled` sigue `false` en producción hasta un cambio de UX aparte.
3. **Borrador descartado con PIN:** aceptado bajo SEGURIDAD > borrador; no se restaura tras unlock.
4. **Plataforma:** móvil Android (paused). `hidden` tratado como equivalente.

---

## 10. Definition of Done (para T2)

- [ ] `shouldRelockOnResume` + `kRelockGracePeriod` en `app_lifecycle.dart` (puro/testable).
- [ ] `app.dart` maneja `paused`/`hidden` (marca) e `inactive` (ignora); re-arma y delega en `onAppLifecycleChanged` con `_router` estable.
- [ ] `LockScreen` acepta `biometricEnabled`/`authenticateBiometric` opcionales; `LockGate` pasa el flag.
- [ ] Tests §6 en verde; matriz FR→test completa; suite del Cambio 2 intacta (224+).
- [ ] `flutter analyze` 0, `flutter test` verde, `dart format` (solo archivos tocados) sin diffs.
- [ ] `redirect`, `resolveEntryDestination` y `onUnlocked`→`/dashboard` sin cambios de lógica.
- [ ] Sin tocar keystore/CI/Obtainium. Sin cambios de dinero/modelo.
