# Plan técnico — Activación biométrica (conveniencia sobre PIN)

**Feature**: `012-biometric-activation` (Backlog C — UX de seguridad, P1)
**Spec fuente**: `specs/012-biometric-activation/spec.md`
**ADR**: `specs/012-biometric-activation/adr/ADR-012-biometria-conveniencia-y-ux.md`
**Fecha**: 2026-12-05 · **Rama de trabajo**: `main` (esta tarea **no** crea branch; solo artefactos en `specs/012-…/`)
**Estado**: Draft de diseño (no implementado)

> Documento de **qué y cómo** construir. **No** contiene código de producción ni toca `lib/`. La
> implementación se ejecuta en la tarea **T2** (siguiente del pipeline, noova-ui) siguiendo este plan y el
> ciclo **TDD** de la constitución (Art. III). **No** toca dinero (Art. V no aplica) ni keystore/CI/Obtainium.

---

## 1. Objetivo

Permitir **activar/desactivar** la biometría desde Ajustes (con verificación real de soporte y
autenticación), **persistir** `biometricEnabled` y **usar `local_auth` real** en `LockScreen` para
desbloquear, con **fallback seguro a PIN**. La biometría es **conveniencia**, no reemplaza el PIN;
`FLAG_SECURE` y el **lockout persistente** de B/spec 011 se mantienen y la biometría **no** los salta.

Alcance y out‑of‑scope se heredan literalmente de `spec.md`.

---

## 2. Hallazgos de inspección (estado actual del código)

`graphify` **no está disponible** en el entorno (`command -v graphify` → *not found*; se menciona en
`AGENTS.md` como fuente de verdad deseada, igual que quedó documentado en `specs/009/plan.md` y
`specs/011/plan.md`). El análisis de impacto se hizo por **inspección directa** de `lib/`, `test/`,
`android/`, `lib/l10n/` (lectura + búsqueda). Hallazgos verificables:

| # | Archivo | Hallazgo relevante (verificado) |
|---|---------|----------------------------------|
| 1 | `pubspec.yaml:38` | `local_auth: ^2.3.0` **ya declarado**. También `flutter_secure_storage` (spec 011). No hay más cambios de dependencias necesarios. |
| 2 | `lib/data/models/app_settings.dart:22,83` | `bool biometricEnabled;` existe, default `false`. **No** requiere migración ni `.g.dart` nuevo. |
| 3 | `lib/data/models/app_settings.g.dart:25,187,219` | El esquema Isar **ya** incluye `biometricEnabled` (lectura con `readBoolOrNull(...) ?? false`). |
| 4 | `lib/features/auth/lock_screen.dart:40-44,180-215,293-296` | `LockScreen` **ya** tiene `biometricEnabled` (default `false`) y `authenticateBiometric` inyectable. Con `biometricEnabled` muestra `OutlinedButton.icon(key: 'lock-biometric-button')`; `_defaultBiometric` construye `LocalAuthentication()` y llama `canCheckBiometrics` + `authenticate(localizedReason: …)`. Falla cerrada (`catch → false`). **El botón ya se deshabilita con `_locked || _verifying`**. |
| 5 | `lib/core/router.dart:163-263` (`LockGate`) | Ya pasa `biometricEnabled: settings.biometricEnabled` a `LockScreen` (`:254`). **No** pasa `authenticateBiometric` → usa el `_defaultBiometric`. `onUnlocked` hace `unlocked=true; go('/dashboard')`. La guarda `redirect` (`:48-64`) manda a `/lock` si `pinRequired && !unlocked`. |
| 6 | `lib/features/settings/screens/settings_general_screen.dart:67-77` | Existe sección **“Seguridad”** (`SettingsSectionLabel(l10n.settingsGeneralSecurity)`) con un `SettingsItemTile` de PIN. **Aquí** se añade el toggle biométrico (sin 7.º grupo). |
| 7 | `lib/features/settings/settings_screen.dart:24-68` | Hub con **exactamente 6 grupos** (ADR‑005). **No** se toca. |
| 8 | `lib/features/settings/widgets/settings_tiles.dart` | `SettingsSectionLabel` (rótulo no accionable) y `SettingsItemTile` (Card+ListTile con `enabled`). Para el toggle se usará un `SwitchListTile` (patrón ya usado por `_VoiceBlock` en `settings_general_screen.dart:102`). |
| 9 | `lib/features/settings/widgets/pin_setup.dart:37-46` | Al **deshabilitar** PIN ya hace `biometricEnabled = false; pinFailedAttempts = 0; pinLockoutUntil = null;`. **Se conserva** (FR‑014). |
| 10 | `lib/data/services/backup_service.dart:228,483` | El backup **serializa** `biometricEnabled` y lo **reimporta** (`?? false`). No es material sensible; se mantiene, pero se documenta el edge case de restaurar en dispositivo sin enrolamiento (FR‑020). |
| 11 | `lib/data/services/pin_lockout.dart` | Política N=5 + backoff escalado, `evaluate/recordFailure/recordSuccess`. **No** se toca; la biometría **no** lo invoca. |
| 12 | `android/app/src/main/kotlin/com/noova/noova_finance/MainActivity.kt:5-14` | **`class MainActivity: FlutterActivity()`** con `FLAG_SECURE` en `onCreate`. ⚠️ **`local_auth` en Android requiere `FlutterFragmentActivity`** (usa `BiometricPrompt` sobre un `FragmentActivity`); con `FlutterActivity` lanza `no_fragment_activity`. **T2 debe cambiar la superclase** a `FlutterFragmentActivity` (conservando `FLAG_SECURE`). |
| 13 | `android/app/src/main/AndroidManifest.xml` | **No** tiene `<uses-permission android:name="android.permission.USE_BIOMETRIC"/>`. **T2 debe añadirlo.** |
| 14 | `android/app/build.gradle:35` | `minSdk = flutter.minSdkVersion`. `local_auth_android` exige API ≥ 23; **verificar** que `flutter.minSdkVersion ≥ 23`; si no, fijar `minSdk = 23`. |
| 15 | `lib/l10n/app_es.arb:240-241` / `app_en.arb:100-101` | Ya existen `lockBiometricUnlock` y `lockBiometricReason` (texto del botón y del *prompt* del lock). **Faltan** las cadenas del **toggle** de Ajustes y mensajes de error/reconciliación. |
| 16 | `test/features/auth/lock_screen_test.dart:214-275` | Ya hay grupo **“LockScreen — biometría”**: botón con `biometricEnabled=true`, auth OK → `onUnlocked`; auth falla → permanece; `false` → sin botón. **T2 amplía** (lockout+biometría, disponibilidad). |
| 17 | `test/features/settings/settings_navigation_test.dart` | Existe test de navegación de Ajustes; **T2 añade** cobertura del toggle (soporte/no soporte, activación/desactivación, requiere PIN). |
| 18 | `lib/app.dart:48-87` | Lifecycle: re‑bloqueo en `paused→resumed` (spec 009). **No** se toca; el re‑bloqueo mantiene `biometricEnabled` del lock vigente. |

### 2.1 Consecuencia de impacto (resumen)

- **Radio pequeño y aditivo**: 1 servicio nuevo (`BiometricService`), 1 provider, UI de toggle en
  `settings_general_screen`, cableado opcional en `LockGate`, y **3 ajustes nativos Android**
  (`MainActivity`→`FlutterFragmentActivity`, permiso `USE_BIOMETRIC`, `minSdk≥23`) + cadenas ARB.
- **Sin cambios de esquema** (campo ya existe), **sin migración**, **sin tocar dinero** (Art. V N/A).
- **No** se toca navegación/re‑bloqueo (ADR‑009), ni `FLAG_SECURE`, ni lockout (spec 011) — se reutilizan.
- **Riesgo principal**: el setup nativo de `local_auth` (superclase de Activity + permiso). Es el punto
  que más fácilmente rompe el runtime; se valida en dispositivo.

---

## 3. Enfoque técnico (decisiones de diseño)

### D1 — Biometría = conveniencia, PIN = credencial
`biometricEnabled` es un **atajo** sobre un PIN ya configurado. Implicaciones:
- El toggle se **muestra/gestiona solo si hay PIN** (`pinHash` no vacío). Sin PIN, deshabilitado con
  explicación “Configura un PIN primero” (FR‑002). Sin PIN, `LockGate` ni siquiera muestra lock.
- Desbloquear por biometría usa el **mismo** `onUnlocked` que el PIN (FR‑010). No hay segundo factor ni
  segundo camino.
- Nunca se almacena material biométrico; **no** viaja en backup.

### D2 — Seam único `BiometricService` + provider (inyectable)
Nuevo `lib/data/services/biometric_service.dart`:
```dart
enum BiometricStatus { supportedEnrolled, supportedNotEnrolled, unsupported, unknown }

class BiometricService {
  final LocalAuthentication _auth;
  BiometricService([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  Future<BiometricStatus> status() async {
    try {
      final can = await _auth.canCheckBiometrics;
      final available = await _auth.getAvailableBiometrics();
      if (!can && available.isEmpty) return BiometricStatus.unsupported;
      if (available.isEmpty) return BiometricStatus.supportedNotEnrolled;
      return BiometricStatus.supportedEnrolled;
    } on PlatformException {
      return BiometricStatus.unknown;
    }
  }

  Future<bool> authenticate(String reason) async {
    try {
      if (!await _auth.canCheckBiometrics) return false;
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
    } on PlatformException {
      return false; // falla cerrada
    }
  }
}
```
Provider en `lib/data/providers.dart`: `final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());`
Overridable en tests (`biometricServiceProvider.overrideWithValue(_FakeBiometricService(...))`).
Ventaja: **un solo punto** de acceso al plugin, *mockeable*, y compartido por el **toggle** y el **lock**.

> Nota: `LockScreen._defaultBiometric` (existente) puede mantenerse como *fallback* si no se inyecta
> `authenticateBiometric`. Para unificar el mapeo de errores, `LockGate` **pasará** `authenticateBiometric`
> respaldado por el servicio (ver D5a). Los tests existentes que inyectan la función siguen funcionando.

### D3 — Ubicación y *gating* del toggle
En `settings_general_screen.dart`, dentro de la sección **“Seguridad”** (tras el ítem de PIN), un
`SwitchListTile(key: ValueKey('settings_item_biometric'))`:
- Requiere settings cargados (patrón `appSettingsProvider.when(...)` como `_VoiceBlock`).
- **Habilitado** solo si: (a) existe PIN (`pinHash` no vacío) **y** (b) `BiometricService.status()` es
  `supportedEnrolled`. En otro caso, `onChanged: null` y **subtitle** explicativo:
  - sin PIN → “Configura un PIN primero”;
  - `unsupported` → “Este dispositivo no admite biometría”;
  - `supportedNotEnrolled` → “Añade una huella o rostro en los ajustes del sistema”.
- El estado `status()` se resuelve una vez al construir (FutureBuilder/caché de pantalla) para no
  consultar el plugin en cada frame.

### D4 — Flujo de activación/desactivación
**Activar** (toggle OFF→ON):
1. Guardas: PIN presente + `status == supportedEnrolled` (si no, no-op con explicación).
2. `final ok = await service.authenticate(l10n.settingsBiometricActivateReason);`
3. Si `ok` → `settings.biometricEnabled = true; await repo.update(settings);` + invalidar
   `appSettingsProvider`/`settingsRepoProvider`. Si `!ok` → **no** persistir; `SwitchListTile` se
   reconstruye a OFF (estado proviene de settings, no de un local optimista) y SnackBar informativo.
**Desactivar** (ON→OFF): `settings.biometricEnabled = false; await repo.update(settings);` + invalidar
(no requiere `authenticate`; el usuario ya está autenticado dentro de la app — FR‑006).
**Errores**: cualquier excepción del servicio se trata como `ok=false` (falla cerrada); mensaje de
usuario; nunca persistir `true` sin `authenticate` exitoso (FR‑004/005/019).

### D5 — Integración en `LockScreen` / `LockGate`
**D5a — Cableado en `LockGate`** (`router.dart`):
- Mantener `biometricEnabled: settings.biometricEnabled`.
- Añadir `authenticateBiometric: () => ref.read(biometricServiceProvider).authenticate(AppLocalizations.of(context).lockBiometricReason)`.
  Así el *prompt* usa `biometricOnly: true` y el mapeo de errores del servicio. (Opcional pero unifica.)
**D5b — `LockScreen`** (comportamiento ya existente, se conserva y se prueba):
- Muestra el botón `lock-biometric-button` **solo** si `biometricEnabled` (FR‑009). El botón se
  **deshabilita** con `_locked || _verifying` (lockout/verificando) → **no salta lockout** (FR‑012).
- `_onBiometricTap`: `ok = await auth()`; si `ok && mounted` → `widget.onUnlocked()`. Si falla/cancela
  → permanece en `/lock` y el teclado PIN sigue operativo (FR‑011). **No** toca `onFailure`/`onSuccess`
  del PIN (no incrementa fallos — FR‑013).
- **Auto‑prompt al montar**: **NO** en v1 (ver ADR‑012 §Alternativas). El desbloqueo es por **gesto
  explícito**. Se documenta como mejora futura opt‑in.
**D5c — Fallback**: la ruta PIN (`verifyPin/pinLength`/lockout) no cambia; si la biometría no está
disponible o falla, el usuario simplemente usa el PIN. La app **nunca** queda sin salida (FR‑011).

### D6 — Plataforma Android (local_auth)
- **`MainActivity.kt`**: cambiar `extends FlutterActivity()` → `extends FlutterFragmentActivity()`
  (`import io.flutter.embedding.android.FlutterFragmentActivity`), **conservando** el `onCreate` con
  `FLAG_SECURE`. Sin esto, `local_auth` lanza `no_fragment_activity` en runtime.
- **`AndroidManifest.xml`**: añadir `<uses-permission android:name="android.permission.USE_BIOMETRIC"/>`.
- **`build.gradle`**: verificar `minSdk ≥ 23`; si `flutter.minSdkVersion < 23`, fijar `minSdk = 23`.
- **iOS (nota, fuera del build objetivo)**: añadir `NSFaceIDUsageDescription` al `Info.plist` cuando se
  aborde iOS.
- **Verificación de dispositivo obligatoria** (no testeable en `flutter_test`): con la build instalada,
  activar biometría → aparece *prompt* del SO; desbloquear con huella → entra a Inicio. Con huella no
  enrolada → opción deshabilitada.

### D7 — Persistencia (sin migración) y backup
- Se **reutiliza** `AppSettings.biometricEnabled` (Isar, ya existe). **Sin** nuevo campo, **sin**
  `build_runner`, **sin** migración.
- Backup: ya exporta/restaura el flag. **No** cambiarlo. Documentar FR‑020: restaurar en un dispositivo
  sin enrolamiento ⇒ `biometricEnabled=true` pero `authenticate` falla cerrada ⇒ PIN; el toggle de Ajustes
  se muestra deshabilitado con explicación (reconciliación por `status()`).

### D8 — i18n (ARB es/en)
Añadir claves (es/en), respetando `no_hardcoded_strings_test`:
- `settingsBiometricTitle` — “Desbloquear con biometría” / “Unlock with biometrics”
- `settingsBiometricSub` — “Huella o rostro para desbloquear” / “Fingerprint or face to unlock”
- `settingsBiometricNeedsPin` — “Configura un PIN primero” / “Set up a PIN first”
- `settingsBiometricUnsupported` — “Este dispositivo no admite biometría” / “This device doesn’t support biometrics”
- `settingsBiometricNotEnrolled` — “Añade una huella o rostro en los ajustes del sistema” / “Add a fingerprint or face in system settings”
- `settingsBiometricActivateReason` — “Confirma tu identidad para activar la biometría” / “Confirm your identity to enable biometrics”
- `settingsBiometricEnableFailed` — “No se pudo activar la biometría” / “Couldn’t enable biometrics”
- (`lockBiometricUnlock`, `lockBiometricReason` **ya existen**; se reutilizan en el lock.)

### D9 — Manejo de errores (matriz)
| `PlatformException.code` (local_auth) | Causa | Tratamiento UX | Persistir |
|---|---|---|---|
| `NotAvailable` / `no_biometrics_available` | Sin hardware | “No admite biometría” | no |
| `NotEnrolled` | Sin huella/rostro | “Añade huella/rostro” | no |
| `PasscodeNotSet` | Sin bloqueo de pantalla | Explicación; tratar como no disponible | no |
| `LockedOut` | Bloqueo **de biometría** del SO (temporal) | Explicación; fallback PIN | no |
| `PermanentlyLockedOut` | Bloqueo biométrico del SO (hasta desbloquear dispositivo) | Explicación; fallback PIN | no |
| `auth_in_progress` | Prompt ya activo | Ignorar la nueva pulsación | no |
| `no_fragment_activity` | Activity mal configurada | **Bug de build** (no debería ocurrir tras D6); falla cerrada | no |

Cualquier excepción no listada ⇒ falla cerrada (`false`), sin activar, sin crashear (FR‑019).

### D10 — Auto‑prompt vs botón (decisión v1)
**Botón explícito.** No auto‑prompt al montar. Razones: (a) evita *prompts* sorpresa/loops cuando el
usuario quiere PIN; (b) interacción limpia con el lockout (el botón se deshabilita con `_locked`, un
auto‑prompt con lockout sería incoherente); (c) menor complejidad y menor superficie de test; (d) encaja
con los tests existentes. Se documenta como mejora futura opt‑in en ADR‑012.

---

## 4. Flujos

**A) Activación (Ajustes → General → Seguridad):**
```mermaid
flowchart TD
  T[toggle ON] --> P{pinHash presente?}
  P -- no --> H[deshabilitado: Configura PIN]
  P -- sí --> S{status() == supportedEnrolled?}
  S -- no --> U[deshabilitado: explicación soporte/enrolamiento]
  S -- sí --> A[authenticate(biometricOnly)]
  A -- ok --> PERS[biometricEnabled=true + persistir + invalidar]
  A -- falla/cancela/error --> NO[no persistir; toggle OFF; SnackBar]
```

**B) Desbloqueo en `/lock` con fallback:**
```mermaid
flowchart TD
  M[Montar /lock] --> LOCK{lockout PIN vigente?}
  LOCK -- sí --> KD[botón biométrico DESHABILITADO; teclado OFF + cuenta atrás]
  LOCK -- no --> BI{biometricEnabled?}
  BI -- no --> PIN[teclado PIN]
  BI -- sí --> BTN[mostrar botón biometría + teclado PIN]
  BTN --> TAP[pulsar biometría]
  TAP --> AUTH{authenticate ok?}
  AUTH -- sí --> DASH[onUnlocked -> /dashboard]
  AUTH -- no/falla/cancela --> PIN2[permanece en /lock; usar PIN]
  PIN2 --> PINV[verifyPin -> fallback seguro]
```

---

## 5. Archivos a crear / modificar

> **Esta tarea (C‑T1) NO toca código.** Tabla para la implementación (T2).

| Tipo | Ruta | Cambio |
|------|------|--------|
| **Nuevo** | `lib/data/services/biometric_service.dart` | `BiometricService` (`status`, `authenticate`) sobre `local_auth`; falla cerrada; `biometricOnly: true`, `stickyAuth: true`. |
| **Modificar** | `lib/data/providers.dart` | `final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());` (overridable en tests). |
| **Modificar** | `lib/features/settings/screens/settings_general_screen.dart` | Añadir `SwitchListTile` biométrico en sección **Seguridad**, con *gating* (PIN + `status`) y flujo de activación (D3/D4). |
| **Modificar** | `lib/core/router.dart` (`LockGate`) | Pasar `authenticateBiometric` respaldado por el servicio (D5a); `biometricEnabled` ya se pasa. |
| **Modificar** | `lib/features/auth/lock_screen.dart` | (Mínimo) conservar DI; **no** auto‑prompt. Opcional: usar `AuthenticationOptions` coherentes si se centraliza en el servicio. Evitar regresión de tests existentes. |
| **Modificar** | `lib/l10n/app_es.arb` + `app_en.arb` (+ generados) | Cadenas del toggle/errores (D8). |
| **Modificar** | `android/app/src/main/kotlin/com/noova/noova_finance/MainActivity.kt` | `FlutterActivity` → `FlutterFragmentActivity` conservando `FLAG_SECURE`. |
| **Modificar** | `android/app/src/main/AndroidManifest.xml` | `<uses-permission android:name="android.permission.USE_BIOMETRIC"/>`. |
| **Modificar** | `android/app/build.gradle` | Verificar/fijar `minSdk ≥ 23`. |
| **Nuevo** | `test/data/services/biometric_service_test.dart` | `status` (unsupported/notEnrolled/enrolled/unknown) y `authenticate` (true/false/throwea) con `LocalAuthentication` mockeada. |
| **Ampliar** | `test/features/auth/lock_screen_test.dart` | Lockout vigente ⇒ botón biométrico deshabilitado (no bypass, FR‑012); fallo biométrico no altera estado de PIN (FR‑013). |
| **Nuevo/ampliar** | `test/features/settings/settings_biometric_test.dart` | Toggle: requiere PIN; soporte/­enrolamiento; activación OK persiste; auth falla no persiste; desactivación persiste false. |
| **Ampliar** | `test/features/settings/settings_navigation_test.dart` (si aplica) | El toggle vive en General → Seguridad (≤2 toques). |

---

## 6. Plan TDD / pruebas (Red → Green → Refactor)

Art. III exige test que falla primero. Orden:

1. **Unit `BiometricService`** (`biometric_service_test.dart`): inyectar un `LocalAuthentication` *fake*
   (o `MethodChannel` mock del plugin) y cubrir: `status()` → `unsupported` (canCheck=false y lista
   vacía), `supportedNotEnrolled` (canCheck=true, lista vacía), `supportedEnrolled` (lista no vacía),
   `unknown` (lanza `PlatformException`). `authenticate()` → `true`/`false`/lanza ⇒ `false`.
2. **Widget toggle de Ajustes** (`settings_biometric_test.dart`, con `ProviderScope` y
   `biometricServiceProvider`/`settingsRepoProvider` overrides):
   - Sin PIN ⇒ tile deshabilitado con “Configura un PIN primero”.
   - `unsupported` ⇒ deshabilitado con “No admite biometría”.
   - `supportedNotEnrolled` ⇒ deshabilitado con “Añade huella/rostro”.
   - `supportedEnrolled` + `authenticate=true` ⇒ tap ON persiste `biometricEnabled=true`.
   - `supportedEnrolled` + `authenticate=false` ⇒ permanece `false`, SnackBar; no persiste.
   - ON→OFF ⇒ persiste `false`.
3. **Widget lock biometría** (ampliar `lock_screen_test.dart`):
   - Ya cubiertos: `biometricEnabled=true`+ok → unlock; fallo → permanece; `false` → sin botón.
   - **Nuevo**: `initialLockout` vigente ⇒ botón biométrico **deshabilitado** (tap no desbloquea) → no
     bypass de lockout (FR‑012).
   - **Nuevo**: fallo biométrico **no** invoca `onFailure`/`onSuccess` de PIN (FR‑013) — pasar callbacks
     espía y verificar que no se llaman.
4. **LockGate (router real)**: con settings `biometricEnabled=true` e `authenticateBiometric` que
   devuelve `true`, el botón aparece y desbloquea → `/dashboard`.
5. **i18n**: añadir claves a ARB es/en; correr `no_hardcoded_strings_test` (nuevas cadenas presentes y sin
   hardcode) y verificación de **paridad** de claves es/en.
6. **Regresión**: suite existente (≈415) verde; en particular el grupo “LockScreen — biometría” y
   `settings_navigation_test`.
7. **Dispositivo (manual, obligatorio para D6)**: activar/desactivar biometría con *prompt* real;
   desbloquear con huella; huella no enrolada ⇒ opción deshabilitada; matar/abrir con lockout ⇒ no bypass.

**Refactor:** aislar el acceso a `LocalAuthentication` detrás de `BiometricService` para testear sin el
canal nativo; el toggle depende de settings+servicio (no de Isar directo); el lock depende de callbacks.

**Matriz de trazabilidad FR → prueba:**

| FR | Prueba |
|----|--------|
| FR-001 (ubicación ≤2 toques, sin 7.º grupo) | 2, 4 (+ revisión) |
| FR-002 (solo con PIN; sin PIN deshabilitado) | 2 |
| FR-003 (verifica soporte/enrolamiento al activar) | 1, 2 |
| FR-004 (authenticate al activar; persiste solo si ok) | 2 |
| FR-005 (cancel/fallo no persiste; no fallo de PIN) | 2 |
| FR-006 (desactivar persiste false sin auth) | 2 |
| FR-007 (persistencia entre reinicios) | 2 (releer settings) |
| FR-008 (device sin soporte: oculto/deshabilitado) | 2 + 7 |
| FR-009 (lock ofrece acción biométrica con flag) | 3, 4 |
| FR-010 (mismo camino de unlock) | 3, 4 |
| FR-011 (fallback a PIN ante fallo/cancel) | 3 |
| FR-012 (no saltar lockout: botón deshabilitado) | 3 |
| FR-013 (fallo biométrico no cuenta como fallo PIN) | 3 |
| FR-014 (PIN es credencial; deshabilitar PIN resetea) | revisión `pin_setup` |
| FR-015 (FLAG_SECURE/lockout intactos) | regresión + revisión |
| FR-016 (offline, sin red) | revisión (sin imports de red) |
| FR-017 (i18n es/en, sin hardcode) | 5 |
| FR-018 (sin float/aritmética; sin migración) | revisión |
| FR-019 (mapeo de PlatformExceptions) | 1 |
| FR-020 (backup + device sin enrolamiento ⇒ falla cerrada) | 1, 3 + revisión backup |

Verificación final (harness del repo): `dart format` **solo archivos tocados**; `flutter analyze` (0);
`flutter test` (verde, sin romper ≈415); `flutter pub get` si cambian deps (no debería).

---

## 7. Constitution Check

| Artículo | Principio | Cómo lo cumple este plan |
|----------|-----------|--------------------------|
| **I — Offline-First** | Todo sin red | `local_auth` habla con el SO; activación y desbloqueo 100% locales; sin red/telemetría. |
| **II — Privacy by Design** | Datos no salen del dispositivo | La app **no** almacena ni transporta biometría; se apoya en el enrolamiento del SO; `FLAG_SECURE` se mantiene. |
| **III — Test-First** | Rojo→verde | §6 ordena unit(servicio) → widget(toggle) → widget(lock) → router → i18n; nada de código sin test rojo. |
| **IV — Simplicity & YAGNI** | Mínimo viable | Reutiliza el campo y hooks existentes; **botón** (no auto‑prompt); un solo servicio; sin migración/sin esquema nuevo. |
| **V — Data Integrity** | Decimal, nunca float | **No aplica**: no se toca dinero ni aritmética monetaria. Se deja constancia. |
| **VI — UX Consistency** | UX consistente | Toggle en el patrón *drill‑down* de Ajustes (≤2 toques); explicaciones claras en no soporte; fallback a PIN siempre disponible. |

**Complexity Tracking:** sin violaciones. El único requisito nativo no trivial (`FlutterFragmentActivity` +
`USE_BIOMETRIC`) es impuesto por el plugin y necesario para que `local_auth` funcione; no es
*future‑proofing*. Se documenta el cambio de superclase como paso explícito de D6.

---

## 8. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|--------|---------|-----------|
| `MainActivity` sigue siendo `FlutterActivity` | `local_auth` lanza `no_fragment_activity` en runtime | D6: cambiar a `FlutterFragmentActivity` (conservando `FLAG_SECURE`); verificación en dispositivo. |
| Falta `USE_BIOMETRIC` / `minSdk<23` | El *prompt* falla o no compila | D6: añadir permiso y fijar `minSdk≥23`. |
| Toggle consulta el plugin en cada frame | Jank / parpadeo | D3: resolver `status()` una vez por pantalla (caché/FutureBuilder). |
| Persistir `true` sin autenticar | Se activa biometría sin verificación | D4: persistir **solo** si `authenticate==true`; estado visual derivado de settings (no optimista). |
| Biometría usada para saltar lockout | Se debilita el rate‑limit de 011 | D5: botón deshabilitado con `_locked`; fallo biométrico no toca contador (FR‑012/013). |
| Emulador sin huella | No se puede probar el *prompt* real | Tests con `BiometricService` fake; D6 verificación manual en dispositivo/emulador con huella. |
| `biometricEnabled=true` restaurado en device sin enrolamiento | Botón “muerto” | D5/D7: `authenticate` falla cerrada → PIN; toggle reconciliado por `status()` (FR‑020). |
| Auto‑prompt y lockout incoherentes | UX confusa | D10: v1 = botón explícito; auto‑prompt fuera de alcance. |
| Strings hardcodeados | Rompe `no_hardcoded_strings_test` | D8/§6: todo al ARB es/en; test de paridad. |
| Regresión en `lock_screen_test` existente | Suite roja | §6 paso 3/6: solo **ampliar**, conservando firmas/DI actuales. |

---

## 9. Preguntas abiertas / supuestos

1. **Auto‑prompt**: v1 = **botón explícito** (no auto‑prompt). Se deja como mejora opt‑in. No bloquea.
2. **`minSdk`**: se fija en **23** si `flutter.minSdkVersion` es menor; se verifica en `build.gradle`. No bloquea.
3. **iOS**: solo nota (Face ID + `NSFaceIDUsageDescription`), fuera del build objetivo. No bloquea.
4. **Reconciliación de flag restaurado**: se resuelve por UI (`status()`); opcionalmente se puede forzar
   `biometricEnabled=false` si `status != supportedEnrolled` al abrir Ajustes. Se elige **reconciliar por UI
   (deshabilitado + explicación)** por simplicidad; no se reescribe el flag automáticamente.
5. **`biometricOnly`**: `true` (no se permite credencial del dispositivo como atajo; la app usa su propio PIN).

---

## 10. Definition of Done (para T2)

- [ ] `BiometricService` (`status`/`authenticate`) + `biometricServiceProvider`; falla cerrada; `biometricOnly/stickyAuth`.
- [ ] Toggle en **Ajustes → General → Seguridad** con *gating* (PIN + soporte/enrolamiento) y explicaciones.
- [ ] Activación: verifica soporte + `authenticate`; persiste `biometricEnabled` **solo** con éxito; desactivación persiste `false`.
- [ ] `LockGate` cablea `authenticateBiometric` (servicio) y `biometricEnabled`; `LockScreen` ofrece botón y **fallback a PIN**.
- [ ] **No bypass de lockout**: botón deshabilitado con lockout; fallo biométrico no cuenta como fallo de PIN.
- [ ] Android: `MainActivity extends FlutterFragmentActivity` (conservando `FLAG_SECURE`), `USE_BIOMETRIC`, `minSdk≥23`.
- [ ] Sin migración/esquema nuevo: se reutiliza `AppSettings.biometricEnabled`.
- [ ] i18n es/en completo; `no_hardcoded_strings_test` verde.
- [ ] Tests §6 verdes; matriz FR→test completa; suite existente (≈415) intacta.
- [ ] `flutter analyze` 0; `flutter test` verde; `dart format` (solo archivos tocados) sin diffs; verificación en dispositivo.
- [ ] Sin tocar keystore/CI/Obtainium; sin cambios de dinero/esquema destructivo.
