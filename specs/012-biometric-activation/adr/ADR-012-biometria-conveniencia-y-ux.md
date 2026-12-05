# ADR-012 — Biometría como conveniencia sobre PIN, activación verificada y desbloqueo por gesto explícito con lockout prioritario

- **Estado**: Aceptado
- **Fecha**: 2026-12-05
- **Feature**: `012-biometric-activation` (Backlog C — UX de seguridad)
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas (tests/lint/CI) y verificación en dispositivo
- **Relacionados**: `specs/012-biometric-activation/spec.md`, `specs/012-biometric-activation/plan.md`, `specs/009-relock-pin-resume/adr/ADR-009-relock-pin-resume.md`, `specs/011-pin-security-harden/adr/ADR-011-endurecer-pin-y-screenshots.md`, `specs/005-ajustes-agrupados/adr/ADR-005-navegacion-ajustes.md`, `specs/010-i18n-fase-b/adr/ADR-010-formato-por-locale-y-frontera-i18n.md`, Constitución (`Art. I, II, III, IV, VI`)

---

## 1. Contexto

Noova Finance declara `local_auth ^2.3.0` en `pubspec.yaml` desde hace tiempo, pero la biometría **nunca
se cableó de verdad**:

- `AppSettings.biometricEnabled` existe (Isar + backup) pero **siempre es `false`**: no hay UI que lo active.
- `LockScreen` tiene el *hook* inyectable `authenticateBiometric` y un botón biométrico condicionado a
  `biometricEnabled` (introducidos en ADR‑009), pero como el flag nunca se pone a `true`, el botón **nunca
  aparece** en producción.
- **Hallazgo crítico de plataforma**: `MainActivity` extiende `FlutterActivity`. `local_auth` en Android
  necesita un `FragmentActivity` (`FlutterFragmentActivity`); con `FlutterActivity` el *prompt* lanza
  `no_fragment_activity`. Además faltan el permiso `USE_BIOMETRIC` y hay que asegurar `minSdk ≥ 23`.
  Es decir: aun cableando la UI, la biometría **fallaría en runtime** sin el arreglo nativo.

ADR‑009 dejó esto explícitamente como “punto de extensión inyectable… cablear la activación es cambio
aparte”. **Este ADR define ese cambio** y fija las decisiones de producto/seguridad que no deben quedar
implícitas: qué **significa** la biometría en esta app, **dónde** se activa, **cómo** se desbloquea y
**cómo** convive con el lockout de spec 011.

### Las decisiones que hay que cerrar

1. ¿La biometría es un **factor** de autenticación o una **conveniencia**?
2. ¿Dónde vive el **toggle** de activación sin romper el patrón de Ajustes (ADR‑005: 6 grupos, ≤2 toques)?
3. ¿Desbloqueo por **botón explícito** o **auto‑prompt** al montar el lock?
4. ¿Cómo interactúa con el **lockout persistente** del PIN (spec 011)? ¿La biometría lo salta?
5. ¿Persistencia: campo nuevo o reutilizar `biometricEnabled`?

---

## 2. Decisión

**La biometría es una conveniencia de desbloqueo sobre un PIN ya configurado; se activa desde Ajustes con
verificación real; se usa con un gesto explícito en el lock con fallback a PIN; y nunca salta el lockout.**

Concretamente:

1. **Biometría = conveniencia, PIN = credencial.** `local_auth` no puede ser un factor autónomo: la app no
   gestiona el enrolamiento (lo hace el SO), no ata criptográficamente la biometría a los datos y cualquiera
   que conozca el bloqueo del dispositivo puede añadir su huella. Por tanto, la biometría **solo** se ofrece
   cuando ya existe una **credencial PIN** (`pinHash` no vacío); sin PIN, el control está **deshabilitado**
   (“Configura un PIN primero”) y `LockGate` ni siquiera bloquea. El desbloqueo biométrico usa **el mismo**
   `onUnlocked` que el PIN (no hay un segundo camino ni segundo factor).
2. **Toggle en `Ajustes → General → Seguridad`.** Se coloca dentro de la sección “Seguridad” ya existente,
   junto al ítem de PIN. **No** se añade un 7.º grupo al hub (ADR‑005): se respeta el patrón *drill‑down* a
   **≤2 toques** (Ajustes → General → toggle).
3. **Activación verificada y persistente.** Al activar: (a) se comprueba soporte (`canCheckBiometrics`) y
   enrolamiento (`getAvailableBiometrics`); (b) si hay soporte+enrolamiento se lanza `authenticate`
   (`biometricOnly: true`); (c) **solo** si autentica se persiste `biometricEnabled = true`. Cancelación,
   fallo o bloqueo biométrico del SO ⇒ **no** se persiste y se informa; **no** cuenta como fallo de PIN.
   Desactivar persiste `false` de inmediato (el usuario ya está autenticado dentro de la app).
   Dispositivo **sin hardware o sin enrolamiento** ⇒ opción **oculta/deshabilitada con explicación**.
4. **Desbloqueo por gesto explícito (botón), no auto‑prompt (v1).** En `/lock`, con `biometricEnabled`
   aparece el botón “Desbloquear con biometría”. No se lanza el *prompt* automáticamente al montar.
5. **El lockout manda.** Con un **lockout de PIN vigente**, la acción biométrica está **deshabilitada**; la
   biometría **no** salta, acorta ni reinicia el lockout. Los fallos biométricos **no** incrementan
   `pinFailedAttempts` ni fijan `pinLockoutUntil`.
6. **Reutilizar `biometricEnabled`.** No se crea campo ni migración; el esquema Isar y el backup ya lo
   soportan.
7. **Seam único `BiometricService` + provider.** El acceso a `local_auth` se encapsula en un servicio
   inyectable (overridable en tests) usado por el **toggle** y, vía `LockGate`, por el **lock**.
8. **Setup nativo Android obligatorio.** `MainActivity` pasa a `FlutterFragmentActivity` (conservando
   `FLAG_SECURE`), se añade `USE_BIOMETRIC` al manifest y se asegura `minSdk ≥ 23`.

La decisión se materializa en la UI de Ajustes (`settings_general_screen.dart`), el servicio
`BiometricService`, el cableado de `LockGate` y los ajustes nativos; **no** se toca el flujo de navegación
ni el re‑bloqueo de ADR‑009, ni `FLAG_SECURE`/lockout de spec 011.

---

## 3. Alternativas consideradas

| # | Alternativa | Descripción | Por qué se descarta |
|---|-------------|-------------|---------------------|
| A | **Biometría como factor autónomo** (desbloquear sin PIN configurado) | Permitir usar solo huella/rostro como credencial | **Inseguro y engañoso**: la app no posee el enrolamiento, no hay atado criptográfico y cualquiera con el bloqueo del teléfono añade su biometría. Además `LockGate` sin PIN no bloquea. Se mantiene **PIN = credencial**. |
| B | **Toggle en un nuevo grupo “Seguridad” en el hub** | 7.º grupo de primer nivel | **Rompe ADR‑005** (6 grupos, uniformidad *drill‑down*). Añadir un grupo por un solo ajuste aumenta profundidad y costo sin beneficio. Se ubica dentro de *General*. |
| C | **Auto‑prompt biométrico al montar `/lock`** | Lanzar el *prompt* del SO automáticamente | **Roza el lockout**: si hay lockout de PIN, un auto‑prompt sería incoherente (o saltaría el lockout o daría un *prompt* inútil en bucle). Además *prompts* sorpresa cuando el usuario quiere PIN, y más superficie de test. Se ofrece **botón explícito**; auto‑prompt queda como mejora opt‑in futura. |
| D | **Permitir biometría durante el lockout** (“es otro factor”) | Dejar el botón activo aunque el PIN esté en lockout | **Debilita el rate‑limit** de spec 011: sería un atajo para desbloquear mientras el PIN está bloqueado. Contradice “no saltar lockout”. Se **deshabilita** el botón con lockout vigente. |
| E | **Nuevo campo/flag en `AppSettings` + migración** | Persistir la activación en un campo nuevo | **Innecesario**: `biometricEnabled` ya existe en modelo, Isar y backup. Un campo nuevo implica migración y riesgo sin beneficio (Art. IV). |
| ✅ | **Conveniencia sobre PIN + toggle en General>Seguridad + activación verificada + botón explícito + lockout prioritario + `BiometricService`** | Lo de §2 | Mínimo, seguro, coherente con ADR‑005/009/011, reutiliza el campo y los hooks existentes, y es testeable con un único seam. |

---

## 4. Consecuencias

### Positivas
- **Activa una capacidad ya declarada pero inerte** sin rediseñar el lock: usa el botón y los hooks de ADR‑009.
- **Seguridad coherente**: el PIN sigue siendo la credencial; el lockout no se puede eludir por biometría;
  `FLAG_SECURE` intacto.
- **Cambio pequeño y aditivo**: un servicio + UI de toggle + cableado + 3 ajustes nativos; **sin migración**.
- **Testeable**: `BiometricService` y el toggle son *mockeables*; el lock ya acepta `authenticateBiometric`.
- **Offline‑first**: `local_auth` opera contra el SO; sin red ni telemetría.

### Negativas / costos asumidos
- **Cambio nativo P1**: `MainActivity` pasa a `FlutterFragmentActivity`. Es de bajo riesgo (no toca firma/CI)
  pero **requiere verificación en dispositivo**; sin él la biometría no funciona.
- **UX sin auto‑prompt**: el usuario debe pulsar el botón biométrico; algunos esperarán *prompt* automático.
  Se documenta como mejora futura.
- **Nueva superficie de test** (servicio + toggle + lock con lockout) y **cadenas i18n** nuevas.
- **`biometricEnabled` puede viajar en el backup**: en un dispositivo ajeno sin enrolamiento el flag queda
  `true` pero la autenticación falla cerrada → PIN; el toggle se muestra deshabilitado (reconciliación por UI).

### Neutras
- El diseño del lock (teclado, puntos, cuenta atrás) y el re‑bloqueo en resume no cambian.
- El contenido de Ajustes cambia mínimamente (una fila más en *General → Seguridad*).

---

## 5. Threat model ligero (STRIDE, foco biometría)

| Amenaza (STRIDE) | Vector | Tratamiento | Estado |
|------------------|--------|-------------|--------|
| **Spoofing** | Suplantar al usuario con una huella/rostro ajeno | Biometría del SO (hardware) + PIN como credencial de respaldo; la biometría no es factor autónomo | Cubierto (delegado al SO). |
| **Tampering** | Activar biometría sin verificación real | Activación exige `authenticate` exitoso; persistir solo si `true` (FR‑004/005) | Cubierto. |
| **Information disclosure** | Plantillas biométricas exfiltradas | La app **no** maneja plantillas; usa el almacén del SO; no viajan en backup | Cubierto por diseño. |
| **Elevation of privilege** | Saltar el lockout de PIN usando biometría | Botón biométrico **deshabilitado** con lockout vigente; fallo biométrico no toca el contador (FR‑012/013) | **Cubierto** (objetivo del ADR). |
| **Denial of service** | Bloqueo biométrico del SO (`LockedOut`) deja al usuario sin acceso | Fallback a **PIN**; la biometría es conveniencia, no único camino | Mitigado. |
| **Repudiation** | Negar haber activado la biometría | N/A en esta capa; el flag persistido refleja la acción del usuario | — |
| **Spoofing residual** | Device passcode abre el SO; añadir huella | `biometricOnly: true` (no usa credencial del dispositivo como atajo) + PIN propio | Mitigado por opción. |

Residual aceptado: la biometría es tan fuerte como el sensor y el bloqueo del dispositivo del SO; la app no
puede superar eso (fuera de alcance: atestación de hardware, anti‑tamper).

---

## 6. Implicaciones de implementación (resumen; detalle en `plan.md`)

- **Nuevo** `lib/data/services/biometric_service.dart`: `status()` (supported/unsupported/notEnrolled/unknown)
  y `authenticate(reason)` con `biometricOnly: true`, `stickyAuth: true`, falla cerrada.
- **Nuevo** `biometricServiceProvider` en `lib/data/providers.dart` (overridable en tests).
- **Modificar** `settings_general_screen.dart`: `SwitchListTile` biométrico en sección “Seguridad”, *gating*
  (PIN + soporte) y flujo activar/desactivar (persistencia en `AppSettings`).
- **Modificar** `router.dart` (`LockGate`): pasar `authenticateBiometric` respaldado por el servicio
  (`biometricEnabled` ya se pasa).
- **Modificar** `MainActivity.kt`: `FlutterActivity` → `FlutterFragmentActivity` (conservando `FLAG_SECURE`).
- **Modificar** `AndroidManifest.xml`: `<uses-permission android:name="android.permission.USE_BIOMETRIC"/>`.
- **Modificar** `android/app/build.gradle`: asegurar `minSdk ≥ 23`.
- **Modificar** `lib/l10n/*.arb`: cadenas del toggle y errores (es/en).
- **No** cambiar: `pin_lockout.dart`, `pin_setup.dart` (más allá de lo existente), `backup_service.dart`,
  flujo de re‑bloqueo (ADR‑009), ni `FLAG_SECURE`.

---

## 7. Verificación (gates deterministas + dispositivo)

De `spec.md` §Success Criteria, verificado por:
- **Unit `BiometricService`**: `status` (unsupported/notEnrolled/enrolled/unknown) y `authenticate`
  (true/false/throwea ⇒ false) con `LocalAuthentication` mockeada.
- **Widget toggle**: requiere PIN; deshabilitado sin soporte/enrolamiento; activación OK persiste; auth falla
  no persiste; desactivación persiste `false`.
- **Widget lock**: biometría OK desbloquea; fallo ⇒ permanece en `/lock`; **lockout vigente ⇒ botón
  deshabilitado** (no bypass); fallo biométrico **no** toca `onFailure`/`onSuccess` de PIN.
- **Router**: `biometricEnabled=true` + auth OK ⇒ `/dashboard`.
- **i18n**: claves es/en presentes; `no_hardcoded_strings_test` verde.
- **Dispositivo (obligatorio, D6)**: activar/desactivar con *prompt* real; desbloquear con huella; huella no
  enrolada ⇒ opción deshabilitada; lockout ⇒ no bypass.
- **Sin regresión**: suite existente (≈415) verde; `flutter analyze` = 0; `dart format --set-exit-if-changed`
  sin diffs.

Una decisión se considera cumplida cuando **todos** los tests de la matriz FR→test del `plan.md` §6 pasan
(Art. III) y la verificación de dispositivo de D6 es satisfactoria.

---

## 8. Referencias

- `specs/012-biometric-activation/spec.md` — requisitos FR‑001…FR‑020, US1–US4, SC‑001…SC‑007.
- `specs/012-biometric-activation/plan.md` — enfoque técnico, hallazgos, TDD, riesgos, DoD.
- `specs/009-relock-pin-resume/adr/ADR-009-relock-pin-resume.md` — hook `authenticateBiometric` inyectable (extendido aquí).
- `specs/011-pin-security-harden/adr/ADR-011-endurecer-pin-y-screenshots.md` — credencial PIN v2, `FLAG_SECURE`, lockout (se reutilizan).
- `specs/005-ajustes-agrupados/adr/ADR-005-navegacion-ajustes.md` — 6 grupos, *drill‑down* ≤2 toques.
- `specs/010-i18n-fase-b/adr/ADR-010-formato-por-locale-y-frontera-i18n.md` — i18n ARB es/en.
- `.specify/memory/constitution.md` — Art. I (offline), II (privacidad), III (TDD), IV (simplicidad), VI (UX).
- Código inspeccionado: `lib/features/auth/lock_screen.dart`, `lib/core/router.dart`, `lib/data/models/app_settings.dart`,
  `lib/data/models/app_settings.g.dart`, `lib/data/services/pin_lockout.dart`, `lib/features/settings/screens/settings_general_screen.dart`,
  `lib/features/settings/widgets/pin_setup.dart`, `lib/data/services/backup_service.dart`, `lib/app.dart`,
  `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb`, `test/features/auth/lock_screen_test.dart`,
  `android/app/src/main/kotlin/com/noova/noova_finance/MainActivity.kt`, `android/app/src/main/AndroidManifest.xml`,
  `android/app/build.gradle`, `pubspec.yaml`.
