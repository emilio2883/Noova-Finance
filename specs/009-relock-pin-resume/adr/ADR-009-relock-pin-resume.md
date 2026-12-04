# ADR-009 — Re-bloqueo de PIN al volver del segundo plano: disparo `paused`→`resumed` con grace 0 y precedencia SEGURIDAD > borrador

- **Estado**: Aceptado
- **Fecha**: 2026-12-04
- **Feature**: `009-relock-pin-resume` (G3 — seguridad)
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas (tests/lint/CI)
- **Refina**: ADR-004 §D9 (dejó el re-bloqueo **fuera de alcance** como deuda de seguridad)
- **Supersede (comportamiento)**: el edge case de `specs/004-.../spec.md` "Resume con borrador abierto y bloqueo activo" (antes: tras desbloquear → **borrador intacto**). Ahora: tras desbloquear → **Inicio**; el borrador no se preserva visible.
- **Relacionados**: `specs/009-relock-pin-resume/spec.md`, `specs/009-relock-pin-resume/plan.md`, `specs/004-cambio2-arranque-inicio/{spec.md,plan.md,adr/ADR-004-arranque-resume.md}`, Constitución (`Art. I`, `II`, `III`, `IV`, `VI`)

---

## 1. Contexto

La app Noova Finance permite protegerse con **PIN** (y opcionalmente biometría). Hoy el PIN se pide
**solo en cold start**: `UnlockState.unlocked` arranca `false` y, al desbloquear, pasa a `true`
**durante toda la vida del proceso**. El observer de ciclo de vida introducido por el Cambio 2
(`lib/app.dart`) sólo reacciona a `resumed` para **reubicar** la navegación a Inicio, pero **no
re-arma el bloqueo**. Consecuencia: si el usuario deja la app en segundo plano estando desbloqueado y
otra persona retoma el dispositivo, **ve el contenido sin PIN**.

El Cambio 2 (ADR-004 §D9 y `specs/004-.../plan.md` §9, pregunta abierta 1) reconoció explícitamente
esta deuda y la dejó fuera de alcance: *"Si el negocio requiere re-bloqueo en cada resume, es un
cambio de seguridad separado."* **Este ADR ejecuta ese cambio separado.**

Hallazgos de inspección relevantes (ver `plan.md` §2):

- `lib/core/router.dart:42-58`: la guarda `redirect` ya envía a `/lock` cuando `pinRequired && !unlocked`.
  **Re-armar `unlocked=false` es suficiente** para que la guarda y el resolver hagan el resto.
- `lib/core/router.dart:183-186`: `LockGate.onUnlocked` ya hace `context.go('/dashboard')` ⇒ **tras
  desbloquear se va a Inicio** sin cambios.
- `lib/core/app_lifecycle.dart:11-22`: `resolveEntryDestination` ya evalúa **bloqueo antes que
  borrador** ⇒ la precedencia SEGURIDAD > borrador **emerge del orden**, sin lógica nueva.
- `lib/app.dart:45`: el observer hoy sólo actúa en `resumed`; ignora `paused`/`inactive`.
- No hay implementación biométrica (`lock_screen.dart` sólo PIN); `biometricEnabled` siempre `false`.

### El conflicto de precedencia a resolver

El Cambio 2 definió una **excepción de borrador**: en resume, un borrador *dirty* se preserva. Su
edge case contemplaba PIN + borrador: *"primero se exige el desbloqueo; tras desbloquear se regresa
al borrador intacto."* Eso implicaría **mantener vivo y restaurar un borrador de finanzas tras el
desbloqueo**, lo cual entra en tensión con el objetivo de seguridad de este cambio y añade superficie
(restaurar estado de UI tras autenticar). La decisión de este ADR resuelve el conflicto de forma
explícita a favor de la seguridad.

## 2. Decisión

**Con PIN configurado, al volver del segundo plano la app re-exige el desbloqueo; si no hay PIN, el
comportamiento del Cambio 2 se mantiene. La precedencia es SEGURIDAD > borrador.**

Concretamente:

1. **Disparo = `paused`→`resumed`.** Se marca el paso a segundo plano al recibir `paused` (o `hidden`
   como equivalente de plataforma) y se evalúa el re-bloqueo al recibir `resumed`. **`inactive` se
   ignora** (diálogos del sistema, centro de notificaciones, selector de apps, permisos, llamadas
   superpuestas) para no bloquear por transiciones transitorias. `detached` se ignora.
2. **Grace period = 0 s por defecto (re-bloqueo inmediato).** Constante única
   `kRelockGracePeriod = Duration.zero` (configurable sin tocar lógica). Default 0 por primacía de
   seguridad; ampliar el grace abre una ventana explotable y es una decisión explícita de producto.
3. **Mecanismo = re-armar `UnlockState.unlocked = false`** cuando `pinRequired && wentToBackground &&
   duration >= grace`, y **reutilizar** `resolveEntryDestination` (destino `lock` por
   `lockRequired && !unlocked`) y el coordinador `onAppLifecycleChanged`. **No se crea un resolver
   nuevo.**
4. **Tras desbloquear → Inicio (`/dashboard`).** Se reutiliza `LockGate.onUnlocked` existente.
5. **Precedencia SEGURIDAD > borrador.** Con PIN, el resume va a `/lock` **aunque haya borrador
   *dirty*** (el resolver evalúa `lock` antes que `preserve`). El borrador **no se preserva ni se
   restaura**: al navegar a `/lock` se desmonta y descarta; tras desbloquear se va a Inicio, **no** al
   borrador. La excepción de borrador del Cambio 2 **solo aplica cuando no hay re-bloqueo** (sin PIN).
6. **Cold start intacto.** `_backgroundedAt` nulo al arrancar ⇒ `wentToBackground=false` ⇒ **no** se
   re-arma antes del primer unlock; el arranque con PIN sigue cayendo en `/lock` por la guarda existente.
7. **Biometría = punto de extensión inyectable.** Si `biometricEnabled`, `/lock` ofrece desbloqueo
   biométrico (`local_auth`) con el mismo `onUnlocked`. Hoy la ruta es inerte (`biometricEnabled`
   siempre `false`, sin UI de activación); cablear la activación es cambio aparte.

La decisión vive en una **función pura** (`shouldRelockOnResume`) en `lib/core/app_lifecycle.dart`,
consumida por el observer raíz (`lib/app.dart`). El `redirect`, `resolveEntryDestination` y
`onUnlocked` **no cambian de lógica**.

## 3. Alternativas consideradas

| # | Alternativa | Descripción | Por qué se descarta |
|---|-------------|-------------|---------------------|
| A | **Status quo (no re-bloquear)** | Mantener `unlocked=true` en toda la sesión | Es el **defecto de seguridad** que motiva el ADR; el contenido queda expuesto tras un hand-off del dispositivo. Inaceptable. |
| B | **Re-bloquear en `inactive` también** | Re-armar en cualquier pérdida de foco | **Falsos positivos**: pediría PIN por abrir el centro de notificaciones, un permiso o el selector de apps. Mala UX y fricción constante. Descartada. |
| C | **Grace period largo (p. ej. 30–60 s)** | Permitir retornos rápidos sin re-autenticar | **Ventana explotable**: un tercero puede retomar el dispositivo dentro del umbral y ver el contenido. Contradice SEGURIDAD > todo. Se ofrece como ajuste opcional, no como default. |
| D | **Preservar/restaurar el borrador tras el unlock** (edge case spec 004) | Tras autenticar, volver al formulario a medio llenar | **Complejidad y superficie**: exige restaurar estado de UI tras autenticar y mantiene contenido sensible vivo; choca con "tras unlock → Inicio". Descartada por simplicidad (Art. IV) y seguridad. |
| ✅ | **`paused`→`resumed`, grace 0, re-armar + reutilizar resolver; SEGURIDAD > borrador** | Re-bloqueo inmediato al volver del background; sin PIN nada cambia | Mínimo, reutiliza el observer/resolver existentes; cierra la fuga sin fricción por transitorios; determinista y testeable. |

## 4. Consecuencias

### Positivas
- **Cierra la fuga de seguridad** del hand-off: al volver del segundo plano, el contenido queda
  oculto tras `/lock` antes de cualquier frame con datos (excepto con grace>0, que aquí es 0).
- **Cambio mínimo y de bajo radio**: una función pura + un campo + una constante; se **reutilizan**
  observer y resolver del Cambio 2. `router.dart` (guarda y `onUnlocked`) no cambia.
- **Sin regresión sin PIN**: el comportamiento `resume → Inicio` / excepción de borrador se conserva.
- **Sin fricción por transitorios**: `inactive` no bloquea.
- **Sin dependencia de red**; offline-first intacto.

### Negativas / costos asumidos
- **Cambio perceptible**: con PIN, volver de segundo plano (aunque sea un instante, en default 0 s)
  exige re-teclear PIN. Es el objetivo, pero debe comunicarse en changelog.
- **El borrador se descarta con PIN**: un formulario de captura a medio llenar se pierde si el
  usuario sale y vuelve con PIN configurado. Aceptado explícitamente bajo SEGURIDAD > borrador; es un
  cambio de comportamiento respecto al edge case de spec 004.
- **Nueva superficie de test**: ciclo de vida con/sin PIN, grace, idempotencia e interacción con el
  observer de `QuickAddModal` (multi-observer).

### Neutras
- El contenido/diseño de Inicio y de `/lock` no cambian.
- La navegación normal entre pantallas no cambia (el `redirect` sigue siendo guarda).
- La biometría no cambia en producción (ruta inerte hasta que exista activación).

## 5. Threat model ligero (STRIDE)

| Amenaza (STRIDE) | Vector | Tratamiento en este ADR | Estado |
|------------------|--------|-------------------------|--------|
| **Spoofing** | Suplantar identidad para entrar | PIN + (opcional) biometría en `/lock` | Cubierto (reutiliza auth existente). |
| **Tampering** | Alterar el estado de bloqueo en memoria | `UnlockState` es singleton de proceso; el re-armado se dispara en el observer raíz | Mitigado (no persistido, no manipulable desde UI). |
| **Repudiation** | Negar acciones | N/A en esta capa | — |
| **Information disclosure** | **Ver contenido sin PIN al retomar el dispositivo** (vector principal) | Re-bloqueo en `paused`→`resumed` antes de renderizar; `go('/lock')` reemplaza la pila | **Cubierto** (objetivo del ADR). |
| Information disclosure (residual) | Miniatura del app-switcher con último frame; datos/PIN en claro en Isar | `FLAG_SECURE`/snapshot y cifrado en reposo **fuera de alcance** | **Residual** (documentado; cambios separados). |
| **Denial of service** | Fuerza bruta de PIN | 3 intentos → cooldown 30 s (ya existente en `LockScreen`) + PIN local | Mitigado (existente). |
| **Elevation of privilege** | Saltar el bloqueo vía deep-link o back-stack | `go('/lock')` (no `push`) reemplaza la pila; `redirect` bloquea toda ruta salvo `/lock` mientras `!unlocked` | **Cubierto**. |
| **Timing** | Aprovechar un grace > 0 para retomar dentro de la ventana | Grace default **0 s**; si se configura, es decisión explícita | Mitigado por diseño (0 s). |
| **Memory retention** | Estado/datos vivos en memoria tras el unlock | El bloqueo es barrera de UI, no cifrado; el proceso conserva datos por diseño offline-first | **Residual** (aceptado; cifrado es cambio aparte). |

## 6. Implicaciones de implementación (resumen; detalle en `plan.md`)

- `lib/core/app_lifecycle.dart`: `const Duration kRelockGracePeriod = Duration.zero;` + función pura
  `shouldRelockOnResume({pinRequired, wentToBackground, backgroundDuration, grace})`.
- `lib/app.dart`: campo `DateTime? _backgroundedAt`; manejar `paused`/`hidden` (marcar),
  `inactive`/`detached` (ignorar); en `resumed` evaluar y **re-armar `UnlockState.unlocked=false`** si
  procede, y **luego** delegar en `onAppLifecycleChanged` (con `_router` estable y `activeDraftCount`).
- `lib/features/auth/lock_screen.dart`: parámetros opcionales `biometricEnabled` + `authenticateBiometric`
  (DI, default `local_auth`); botón biométrico condicionado; `onSuccess → onUnlocked`.
- `lib/core/router.dart` (`LockGate`): pasar `AppSettings.biometricEnabled` a `LockScreen`. **`redirect`,
  `resolveEntryDestination` y `onUnlocked`→`/dashboard` sin cambios.**
- `lib/l10n/*.arb`: cadenas nuevas de biometría (es/en).

## 7. Verificación (gates deterministas)

Criterios de aceptación medibles (de `spec.md`) verificados por:
- **Unit** del `shouldRelockOnResume` (matriz: sin PIN, cold start, grace 0, grace>0, determinismo).
- **Widget/lifecycle**: con PIN `paused→resumed` → `/lock`; unlock → `/dashboard`; sin PIN → `/dashboard`;
  borrador *dirty* con PIN no visible y tras unlock → Inicio; `inactive`→`resumed` no re-bloquea;
  idempotencia; cold start con PIN → `/lock`; biometría (flag true/false, éxito/fallo).
- **Sin regresión**: la suite del Cambio 2 (resume→Inicio, borrador→preserva, modal vacío→Inicio)
  permanece verde (base 224 tests).
- `flutter analyze` = 0, `flutter test` verde, `dart format --set-exit-if-changed` sin diffs.

Una decisión se considera cumplida cuando **todos** los tests de la matriz FR→test del `plan.md` §6
pasan (Art. III).

## 8. Referencias

- `specs/009-relock-pin-resume/spec.md` — requisitos FR-001…FR-014, US1–US5.
- `specs/009-relock-pin-resume/plan.md` — enfoque técnico, hallazgos, TDD, riesgos.
- `specs/004-cambio2-arranque-inicio/spec.md` — edge case de borrador+bloqueo (superseded).
- `specs/004-cambio2-arranque-inicio/adr/ADR-004-arranque-resume.md` §D9 — deuda de re-bloqueo (este ADR la ejecuta).
- `.specify/memory/constitution.md` — Art. I (offline), II (privacidad), III (TDD), IV (simplicidad), VI (UX).
- Código inspeccionado: `lib/core/router.dart`, `lib/core/app_lifecycle.dart`, `lib/app.dart`,
  `lib/main.dart`, `lib/features/auth/lock_screen.dart`, `lib/features/transaction/quick_add_modal.dart`,
  `lib/features/settings/widgets/pin_setup.dart`, `lib/data/models/app_settings.dart`.
