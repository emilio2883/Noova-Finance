# Feature Specification: Activación biométrica (conveniencia sobre PIN)

**Feature Branch**: `012-biometric-activation` (Backlog C — UX de seguridad)

**Created**: 2026-12-05

**Status**: Draft (diseño consolidado T1 — sin código)

**Input**: La app ya declara `local_auth ^2.3.0` en `pubspec.yaml` y `LockScreen` ya tiene el *hook* inyectable `authenticateBiometric` (ADR‑009) más el flag `AppSettings.biometricEnabled`. Pero ese flag **siempre es `false`** y **no existe UI de activación**: no hay flujo real de biometría. El usuario no puede activar/desactivar biometría ni usarla para desbloquear.

## Alcance

Este cambio habilita **ACTIVAR/DESACTIVAR la biometría** desde Ajustes y **usar `local_auth` real** para desbloquear en `LockScreen`, con **fallback seguro a PIN**. La **biometría NO reemplaza el PIN**: el PIN sigue siendo la **credencial** de la app; la biometría es **solo conveniencia** (un atajo de desbloqueo sobre un PIN ya configurado). Se **mantienen** sin cambios los invariantes de seguridad de B/spec 011: `FLAG_SECURE` global y el **lockout persistente** del PIN.

Fuera del alcance de v1 (documentado en §Out of Scope): *enrollment* propio de huellas/rostros por parte de la app, backup/portabilidad de material biométrico, y cifrado en reposo de Isar (spec aparte).

Términos operativos:

- **Biometría**: autenticación por huella/rostro gestionada por el **SO** (Android `BiometricPrompt` vía `local_auth`). La app **no** almacena ni transporta plantillas biométricas.
- **Soporte**: el dispositivo tiene hardware biométrico y el SO puede comprobarlo (`canCheckBiometrics`).
- **Enrolamiento**: el usuario ya registró al menos una huella/rostro en los ajustes del sistema (`getAvailableBiometrics` no vacío).
- **`biometricEnabled`**: flag persistido en `AppSettings` (campo ya existente) que indica que el usuario activó la biometría como conveniencia.
- **Fallback a PIN**: ante cualquier fallo/cancelación/indisponibilidad de biometría, el desbloqueo vuelve al **PIN**; nunca se desbloquea por biometría fallida.
- **Lockout (PIN)**: bloqueo temporal persistente tras N fallos de PIN (spec 011). La biometría **no** lo salta ni lo reinicia.

## Relación con cambios previos

- **ADR‑009 / spec 009** (re‑bloqueo en resume): dejó la biometría como **punto de extensión inyectable** y explícitamente *fuera de alcance* la activación real (“cablear la activación es cambio aparte”). **Este cambio ejecuta esa activación.**
- **spec 011 / ADR‑011** (endurecer PIN/seguridad): estableció la **credencial PIN v2**, `FLAG_SECURE` global y el **lockout persistente**. Este cambio **reutiliza** todo eso sin alterarlo: el PIN sigue siendo la credencial y el lockout se respeta.
- **spec 005 / ADR‑005** (Ajustes agrupados): fija el patrón de **6 grupos** de primer nivel y navegación *drill‑down* a ≤2 toques. El toggle biométrico **no** añade un 7.º grupo: vive **dentro** de *General → Seguridad*.
- **spec 010 / ADR‑010** (i18n fase b): toda cadena visible va al catálogo ARB es/en; sin *hardcode*.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Activar biometría con verificación real (Priority: P1)

Como usuario con PIN configurado, quiero activar el desbloqueo biométrico desde Ajustes, confirmando mi identidad con huella/rostro, para desbloquear la app luego con un solo gesto.

**Why this priority**: Es el objetivo central del cambio; sin UI de activación la biometría permanece inerte.

**Independent Test**: En un dispositivo con hardware y enrolamiento, ir a *Ajustes → General → Seguridad*, activar “Desbloquear con biometría”: se muestra el *prompt* biométrico del SO; al autenticar con éxito el interruptor queda **ON** y `AppSettings.biometricEnabled == true`. Reabrir la app y volver a Ajustes: el interruptor sigue **ON** (persistencia).

**Acceptance Scenarios**:

1. **Given** PIN configurado y dispositivo con biometría enrolada, **When** el usuario activa el toggle y **autentica con éxito**, **Then** `biometricEnabled` se persiste como `true` y el toggle queda ON.
2. **Given** el mismo escenario, **When** el *prompt* biométrico se **cancela** o **falla**, **Then** `biometricEnabled` **no** se persiste (sigue `false`), el toggle permanece OFF y se informa al usuario; **no** se cuenta como fallo de PIN.
3. **Given** `biometricEnabled == true`, **When** el usuario **desactiva** el toggle, **Then** se persiste `false` de inmediato y la app deja de ofrecer biometría en el lock.
4. **Given** `biometricEnabled == true`, **When** se reinicia la app, **Then** el valor persiste (`true`).

---

### User Story 2 - Dispositivo sin soporte o sin enrolamiento (Priority: P1)

Como usuario en un dispositivo sin lector biométrico o sin huellas/rostro registrados, quiero que la opción aparezca **oculta o deshabilitada con una explicación**, para no quedar con una opción que no funciona.

**Why this priority**: Evita frustración y estados imposibles (activar algo que no puede operar); es requisito explícito de aceptación.

**Independent Test**: En un emulador sin huella enrolada, *Ajustes → General → Seguridad*: la opción de biometría aparece **deshabilitada** con un texto explicativo (“Tu dispositivo no tiene biometría disponible…”) o **no aparece**; tocarla **no** lanza el *prompt* ni persiste nada.

**Acceptance Scenarios**:

1. **Given** un dispositivo **sin hardware** biométrico (`canCheckBiometrics == false` y `getAvailableBiometrics` vacío), **When** el usuario abre *General → Seguridad*, **Then** la opción aparece **deshabilitada/oculta** con explicación y **no** es activable.
2. **Given** hardware presente pero **sin enrolamiento** (`getAvailableBiometrics` vacío con `canCheckBiometrics == true`), **When** el usuario intenta activar, **Then** **no** se activa y se muestra explicación (“registra una huella/rostro en los ajustes del sistema”).
3. **Given** un dispositivo sin soporte, **When** se pulsa el toggle, **Then** la app **no** crashea ni muestra errores técnicos.

---

### User Story 3 - Desbloquear con biometría y fallback a PIN (Priority: P1)

Como usuario con biometría activada, quiero desbloquearme con huella/rostro al abrir la app, y que si la biometría falla o no está disponible se me permita introducir el PIN sin quedarme atrapado.

**Why this priority**: Es la experiencia principal del cambio; el fallback es un requisito de seguridad/usabilidad ineludible (nunca dejar al usuario afuera).

**Independent Test**: Con `biometricEnabled == true`, en `/lock` aparece una acción “Desbloquear con biometría”; al pulsarla y autenticar con éxito se entra a Inicio; si se cancela/falla, se permanece en `/lock` y el teclado PIN sigue operativo.

**Acceptance Scenarios**:

1. **Given** `biometricEnabled == true`, **When** el usuario pulsa el botón biométrico y el SO autentica con éxito, **Then** la app desbloquea (mismo camino que el PIN → Inicio) y `UnlockState.unlocked == true`.
2. **Given** `biometricEnabled == true`, **When** la biometría **falla/cancela**, **Then** permanece en `/lock`, **no** se desbloquea, **no** se cuenta como fallo de PIN, y el PIN sigue disponible.
3. **Given** `biometricEnabled == false`, **When** se muestra `/lock`, **Then** **no** se ofrece biometría; solo PIN.
4. **Given** biometría activada pero **no disponible** en el arranque (p. ej. el usuario borró sus huellas), **When** abre la app, **Then** la autenticación biométrica **falla cerrada** y el usuario desbloquea con **PIN**.

---

### User Story 4 - La biometría no salta el lockout (Priority: P1)

Como responsable de seguridad, quiero que la biometría **no** pueda usarse para eludir el lockout persistente del PIN ni reiniciarlo, para que el rate‑limit siga protegiendo el desbloqueo.

**Why this priority**: Un atajo biométrico que ignore el lockout convertiría el rate‑limit de spec 011 en cosmético.

**Independent Test**: Provocar el lockout del PIN (N fallos). Con `biometricEnabled == true`, en `/lock` con lockout vigente la acción biométrica está **deshabilitada**; no se puede desbloquear por biometría hasta que expire el lockout; un intento biométrico fallido **no** altera `pinFailedAttempts` ni `pinLockoutUntil`.

**Acceptance Scenarios**:

1. **Given** un lockout de PIN vigente, **When** la pantalla `/lock` se muestra, **Then** la acción biométrica está **deshabilitada** (o ausente) y no desbloquea.
2. **Given** lockout vigente, **When** se intenta biometría, **Then** **no** se desbloquea y el conteo/backoff del lockout **permanece intacto**.
3. **Given** un desbloqueo por biometría exitoso **fuera** de lockout, **When** ocurre, **Then** es un desbloqueo normal (no altera por sí mismo el contador de fallos de PIN; el estado se trata como sesión desbloqueada).

---

### Edge Cases

- **Flag activado y luego biometría eliminada del SO**: en el siguiente arranque la autenticación falla cerrada → PIN. El toggle de Ajustes debe reconciliarse y mostrarse deshabilitado con explicación.
- **Restaurar un backup** que trae `biometricEnabled == true` en un dispositivo sin enrolamiento: la biometría falla cerrada → se desbloquea con PIN; no es un vector (no se posee plantilla). Documentado.
- **Lockout del SO** (`LockedOut`/`PermanentlyLockedOut` del sistema por demasiados intentos biométricos): se trata como “biometría no disponible” → PIN; nunca se convierte en fallo de PIN.
- **Dispositivo con hardware pero sin contraseña de pantalla** (`PasscodeNotSet`): la biometría suele no estar disponible; se muestra explicación y se mantiene PIN.
- **Usuario sin PIN configurado**: la biometría no tiene sentido (no hay credencial que atajar); el toggle debe estar deshabilitado (“Configura un PIN primero”).
- **Deshabilitar el PIN**: debe forzar `biometricEnabled = false` y limpiar lockout (ya cubierto por `pin_setup`).
- **Cambio de idioma** (es/en): todo el texto del toggle y de la acción de desbloqueo debe localizarse; sin cadenas duras.
- **Doble pulsación / prompt concurrente**: pulsaciones repetidas del botón biométrico no deben encadenar múltiples *prompts*; se ignora mientras uno está en curso.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El control para activar/desactivar biometría MUST ubicarse en **Ajustes → General → sección “Seguridad”**, alcanzable en **≤2 toques** desde el hub de Ajustes, **sin** añadir un 7.º grupo de primer nivel (respeta ADR‑005).
- **FR-002**: El control MUST mostrarse **solo** cuando exista una **credencial PIN** (`pinHash` no vacío). Sin PIN, MUST estar **deshabilitado/oculto** con explicación (“Configura un PIN primero”).
- **FR-003**: Al **activar**, la app MUST verificar soporte con `canCheckBiometrics` y `getAvailableBiometrics`; si **no hay hardware o no hay enrolamiento**, MUST **no** activar y MUST mostrar una explicación clara.
- **FR-004**: Al **activar**, la app MUST ejecutar una **autenticación biométrica real** (`local_auth.authenticate`); **solo** con éxito MUST persistir `AppSettings.biometricEnabled = true`.
- **FR-005**: Si la autenticación de activación se **cancela, falla o el SO está bloqueado** por biometría, MUST **no** persistir (permanece `false`) y MUST informar al usuario; MUST **no** contar como fallo de PIN ni armar lockout.
- **FR-006**: Al **desactivar**, la app MUST persistir `biometricEnabled = false` de inmediato (sin requerir nueva autenticación, ya que el usuario está dentro de la app autenticado) y MUST retirar la biometría del lock.
- **FR-007**: El estado de activación MUST **persistir** entre reinicios (campo `AppSettings.biometricEnabled` en Isar; **sin** nuevo campo de esquema).
- **FR-008**: En un dispositivo sin soporte/enrolamiento, la opción MUST presentarse **oculta o deshabilitada con explicación**; la app MUST **no** crashear ni exponer errores técnicos.
- **FR-009**: Con `biometricEnabled == true` y biometría disponible, `LockScreen` MUST ofrecer una **acción explícita** de desbloqueo biométrico (botón “Desbloquear con biometría”). *(Decisión v1: gesto explícito; auto‑prompt al montar queda como mejora futura — ver ADR‑012.)*
- **FR-010**: Un desbloqueo biométrico exitoso MUST usar el **mismo camino** que el PIN (`onUnlocked` → `/dashboard`; `UnlockState.unlocked = true`); MUST **no** crear un camino de desbloqueo alterno.
- **FR-011**: Ante **fallo, cancelación o indisponibilidad** de la biometría en el lock, la app MUST hacer **fallback seguro a PIN**: MUST permanecer en `/lock`, MUST **no** desbloquear y MUST dejar el teclado PIN operativo.
- **FR-012**: La acción biométrica MUST estar **deshabilitada** mientras haya un **lockout de PIN vigente**; la biometría MUST **no** saltar, acortar ni reiniciar el lockout (no bypass).
- **FR-013**: Un fallo biométrico MUST **no** incrementar `pinFailedAttempts` ni fijar `pinLockoutUntil` (los fallos biométricos no son fallos de PIN).
- **FR-014**: El **PIN sigue siendo la credencial**. Deshabilitar el PIN MUST forzar `biometricEnabled = false` y limpiar contador/lockout (comportamiento existente en `pin_setup`).
- **FR-015**: `FLAG_SECURE` global y **lockout persistente** (spec 011) MUST permanecer activos; este cambio MUST **no** alterarlos ni relajarlos.
- **FR-016**: Todas las operaciones biométricas MUST ser **locales** (`local_auth`/SO), **offline**, sin telemetría ni red (Art. I/II).
- **FR-017**: Todas las cadenas nuevas MUST estar en el catálogo **ARB es/en** (sin *hardcode*), respetando `no_hardcoded_strings_test` y la paridad de claves es/en.
- **FR-018**: MUST **no** introducirse aritmética monetaria ni `double`/float (Art. V N/A) ni cambios de esquema destructivos; se **reutiliza** `AppSettings.biometricEnabled` (ya existe en Isar y en el backup).
- **FR-019**: El manejo de errores MUST mapear las `PlatformException` relevantes de `local_auth` (`NotAvailable`, `NotEnrolled`, `PasscodeNotSet`, `LockedOut`, `PermanentlyLockedOut`, `auth_in_progress`, `no_fragment_activity`) a mensajes de usuario, **sin** crashear y **sin** activar ante error.
- **FR-020**: Tras **restaurar un backup** con `biometricEnabled == true` en un dispositivo **sin** enrolamiento, la app MUST **fallar cerrada a PIN** (biometría no autentica) y el toggle MUST reconciliarse para reflejar la disponibilidad real.

### Key Entities

- **`AppSettings.biometricEnabled`** (bool, **campo existente**): flag de conveniencia. Ya presente en `app_settings.dart`, en el esquema Isar (`app_settings.g.dart`) y en el backup (`backup_service.dart`). **No** requiere migración.
- **Capacidad biométrica** (derivada, no persistida): `{supported, enrolled, types}` a partir de `LocalAuthentication.canCheckBiometrics` + `getAvailableBiometrics`.
- **Seam `BiometricService`** (nuevo, inyectable): encapsula disponibilidad y `authenticate`; permite *mock* en tests.
- **Parámetros de `LockScreen`** (existentes): `biometricEnabled` (bool) y `authenticateBiometric` (función inyectable). Se conservan; `LockGate` los cablea.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: **100%** de los casos de activación pasan: con soporte+enrolamiento+auth OK ⇒ persistido `true`; auth cancelada/fallida ⇒ permanece `false`; sin soporte/­enrolamiento ⇒ no se puede activar (suite automatizada).
- **SC-002**: **0** capacidad de saltar el lockout: con lockout vigente, la acción biométrica está deshabilitada/ausente y no desbloquea hasta expirar (test).
- **SC-003**: Matriz de desbloqueo verde: biometría OK ⇒ desbloquea; biometría falla/cancela ⇒ permanece en `/lock` y el PIN sigue funcionando (test).
- **SC-004**: **Persistencia**: tras activar y “reiniciar” (releer settings), `biometricEnabled == true`; tras desactivar, `false` (test).
- **SC-005**: **0** cadenas duras en la UI biométrica; **paridad es/en** de claves ARB (test `no_hardcoded_strings` + verificación de claves).
- **SC-006**: **0 regresiones**: la suite existente (≈415 tests) permanece verde; `flutter analyze` = 0; `dart format --set-exit-if-changed` sin diffs.
- **SC-007**: En dispositivo/emulador **sin hardware o sin enrolamiento**, la opción se muestra **deshabilitada/oculta con explicación** (widget test + verificación manual).

## Assumptions

- Objetivo primario **Android** (APK vía Obtainium); iOS es nota secundaria (Face ID requiere `NSFaceIDUsageDescription`, fuera del build objetivo).
- `local_auth ^2.3.0` ya está en `pubspec.yaml`; su uso en Android requiere la Activity como **`FlutterFragmentActivity`** (hoy es `FlutterActivity`), permiso **`USE_BIOMETRIC`** en el manifest y `minSdk ≥ 23` (verificar). Esto se detalla en `plan.md`.
- El PIN (4–6 dígitos, credential v2 de spec 011) sigue siendo la credencial; la biometría es conveniencia.
- El campo `biometricEnabled` y su serialización en el backup **ya existen**; no hay migración de esquema.
- La app es offline‑first; `local_auth` opera contra el sistema operativo, sin red.

## Out of Scope

- ***Enrollment* propio** de huellas/rostros por la app (la app no gestiona plantillas; usa el enrolamiento del SO).
- **Backup/portabilidad** de material biométrico (no se posee ni se transporta).
- **Cifrado en reposo** de Isar / atado criptográfico de la biometría a los datos (spec aparte).
- Biometría como **factor autónomo** (sin PIN); en v1 siempre es conveniencia sobre un PIN.
- **Auto‑prompt** biométrico al montar el lock (v1 = gesto explícito; evaluado como mejora futura opt‑in).
- Módulos biométricos **por pantalla** o política configurable de re‑prompt.
- Build/QA de **iOS Face ID** y cambios en **keystore de firma, CI, Obtainium o release**.

## Clarifications

Decisiones cerradas en esta spec y en ADR‑012: (a) **biometría = conveniencia, PIN = credencial** (nunca factor autónomo); (b) **toggle en *General → Seguridad*** (respeta los 6 grupos de ADR‑005); (c) **activación con verificación real** (soporte + `authenticate`) y persistencia; (d) **desbloqueo por botón explícito** con **fallback a PIN**; (e) **el lockout manda**: la biometría no lo salta ni lo reinicia; (f) se **reutiliza** `biometricEnabled` (sin migración). Sin `[NEEDS CLARIFICATION]`.
