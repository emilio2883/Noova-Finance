# Plan técnico — Endurecer PIN/seguridad

**Feature**: `011-pin-security-harden` (Backlog B — seguridad, P1)
**Spec fuente**: `specs/011-pin-security-harden/spec.md`
**ADR**: `specs/011-pin-security-harden/adr/ADR-011-endurecer-pin-y-screenshots.md`
**Threat model**: `specs/011-pin-security-harden/threat-model.md`
**Fecha**: 2026-12-05 · **Rama de trabajo**: `main` (esta tarea **no** crea branch; solo artefactos en `specs/011-…/`)
**Estado**: Draft de diseño (no implementado)

> Documento de **qué y cómo** construir. **No** contiene código de producción ni toca `lib/`. La
> implementación se ejecuta en la tarea T2 (siguiente del pipeline) siguiendo este plan y el ciclo
> TDD de la constitución (Art. III). **No** toca dinero (Art. V no aplica) ni keystore/CI/Obtainium.

---

## 1. Objetivo

Eliminar el **PIN en claro** de DB y backup, encarecer el ataque offline, bloquear **capturas/miniatura**
y frenar el **brute‑force** del PIN, sin rediseñar el flujo de bloqueo y sin perder datos ni bloquear a
los usuarios existentes. Mecanismo: **PBKDF2‑HMAC‑SHA256 + sal aleatoria + pimienta en keystore**, formato
versionado; **migración idempotente** del PIN legado; **`FLAG_SECURE` global** nativo; **lockout persistente**
con backoff; **backup sin PIN**.

Alcance y out‑of‑scope se heredan literalmente de `spec.md`.

---

## 2. Hallazgos de inspección (estado actual del código)

`graphify` **no está disponible** en el entorno (`command -v graphify` → no encontrado; sólo se menciona
en `AGENTS.md` como fuente de verdad deseada, igual que se documentó en `specs/009/plan.md`). El análisis
de impacto se realizó por **inspección directa** de `lib/`, `test/`, `android/` (lectura + `ripgrep`).
Hallazgos verificables:

| # | Archivo | Hallazgo relevante (verificado) |
|---|---------|----------------------------------|
| 1 | `lib/data/models/app_settings.dart:11,71` | `String? pinHash;` documentado como "Hash of the PIN", pero en la práctica guarda el PIN **en claro**. `@collection` Isar; `app_settings.g.dart` generado. |
| 2 | `lib/features/settings/widgets/pin_setup.dart:90` | `settings.pinHash = pin;` — **guarda el PIN legible**. `:55` `first != settings.pinHash` compara el PIN actual en claro. `:49` exige `length >= 4`; `:115` `maxLength: 6`. |
| 3 | `lib/features/auth/lock_screen.dart:55,61` | `if (_entered.length == widget.pinHash.length) _verify();` y `if (_entered == widget.pinHash)` — verificación por **comparación directa en claro**; la **longitud de los puntos** deriva de `pinHash.length`. |
| 4 | `lib/features/auth/lock_screen.dart:38-89` | `_strikes`/`_locked`/`_cooldownTimer`/`_cooldownSeconds` viven en el `State` **en memoria**. `_startCooldown()` (3 strikes → 30 s) se pierde al reabrir la app ⇒ **evadible**. |
| 5 | `lib/core/router.dart:157-196` (`LockGate`) | `final pin = snap.data?.pinHash;` → `LockScreen(pinHash: pin, ...)`. `onUnlocked` hace `unlocked=true; go('/dashboard')`. **No** lee lockout ni longitud separada. |
| 6 | `lib/main.dart:37` | `UnlockState.instance.pinRequired = settings.pinHash?.isNotEmpty ?? false;`. Sólo presencia, no formato. `MigrationRunner.run(isar)` en `:27` — punto único de migración al inicio. |
| 7 | `lib/data/migrations/migration_runner.dart:17-33` | Migración versionada por `AppSettings.dbSchemaVersion` (0→1 con `LotsMigration`). Patrón idempotente reutilizable; comentario `// Future migrations: if (version < 2) {…}` listo para la migración de PIN (nueva versión 2). |
| 8 | `lib/data/services/backup_service.dart:224-249,483` | `_snapshot()` exporta `'pinHash': settings.pinHash`; `restoreJson()` lo reimporta (`pinHash: s['pinHash'] as String?`). ⇒ El PIN (hoy en claro) **viaja en el backup**. |
| 9 | `lib/features/settings/screens/settings_data_screen.dart:192` | "Borrar datos" hace `settings.pinHash = null; settings.biometricEnabled = false;`. Debe también resetear contador/lockout. |
| 10 | `pubspec.yaml:37-39` | `local_auth ^2.3.0` y `flutter_secure_storage ^9.2.2` **declarados**. `flutter_secure_storage` hoy **sin uso** en `lib/` → disponible para la pimienta. **No** hay paquete de cripto declarado (`crypto` ausente). |
| 11 | `lib/data/database.dart:24-40` | `Isar.open([... AppSettingsSchema ...])`, sin `migration` callback. Añadir campos aditivos **nullable** evita romper el esquema; Isar los migra (campos nullable con default null). Regenerar `.g.dart`. |
| 12 | `android/app/src/main/kotlin/com/noova/noova_finance/MainActivity.kt` | `class MainActivity: FlutterActivity()` vacío — **punto de entrada** para fijar `FLAG_SECURE` nativo. |
| 13 | `android/app/src/main/AndroidManifest.xml` | Activity `singleTop`, `LaunchTheme`; **sin** `android:excludeFromRecents` ni flags de ventana. `FLAG_SECURE` se fija en código, no en manifest. |
| 14 | `lib/data/repositories/settings_repo.dart` | `get()`/`update(s)` sobre `appSettings` (id=0). Base para persistir contador/lockout. |
| 15 | `test/features/auth/lock_screen_test.dart` | Instancia `LockScreen(pinHash:'1234', onUnlocked:…)` y `_FakeSettingsRepo(AppSettings(pinHash:'1234'))`. **T2 deberá adaptar** estas firmas al nuevo `verifyPin`/`pinLength`. |
| 16 | `test/data/services/backup_service_test.dart` | Round‑trip exporta/reimporta settings (incluye `pinHash`). **T2 deberá actualizar** para asertar que el PIN **no** viaja. |
| 17 | `pubspec.yaml:6` + código | Isar 3.1.0, `build_runner`/`isar_generator` en dev. Añadir campo al modelo requiere `dart run build_runner build`. |

### 2.1 Consecuencia de impacto (resumen)

- **Radio medio, acotado a seguridad**: modelos (`AppSettings`), un **servicio nuevo** de hashing, un
  **servicio nuevo** de lockout, migración, `LockScreen`/`LockGate`, `pin_setup`, `backup_service`,
  `settings_data_screen` y `MainActivity.kt`.
- **Sin cambios monetarios** (Art. V N/A) ni de esquema destructivo: los campos nuevos son **aditivos y
  nullable**; el resto del modelo no se toca.
- **Backup**: cambio de contenido (omite PIN) manteniendo `schemaVersion = 2` (tolerante en ambos sentidos).
- **No** se toca el flujo de navegación/re‑bloqueo de ADR‑009 (compatible).

---

## 3. Enfoque técnico (decisiones de diseño)

### D1 — Credencial de PIN v2 y formato almacenado
`AppSettings.pinHash` pasa a guardar una cadena **versionada y auto‑descriptiva** (nunca el PIN):

```
pbkdf2-sha256$v1$<iter>$<saltB64>$<dkB64>$<kid>$<len>
```

| Campo | Contenido | Notas |
|-------|-----------|-------|
| `pbkdf2-sha256` | identificador de algoritmo | permite añadir `argon2id` a futuro |
| `v1` | versión de formato | permite evolución de formato |
| `<iter>` | iteraciones (entero decimal) | base 210 000; almacenado para no invalidar hashes al subirlo |
| `<saltB64>` | base64 de 16 bytes aleatorios (`Random.secure()`) | único por credencial |
| `<dkB64>` | base64 del derivado final (32 bytes) | = HMAC(pimienta, PBKDF2) si `kid≠none`, si no = PBKDF2 |
| `<kid>` | id de pimienta (`k1`) o `none` | enlaza el hash a una pimienta concreta del keystore |
| `<len>` | longitud del PIN (4–6) | para puntos/auto‑envío **sin** exponer el PIN |

Separador `$`; `base64` estándar (`base64.encode`). `PinHasher.parse(stored)` devuelve `{iter, len, kid, alg, version}`.
**Detección de legado** (`isLegacyPin`): `!stored.startsWith('pbkdf2-sha256$')` **y** `RegExp(r'^\d{4,6}$').hasMatch(stored)`.

### D2 — Derivación PBKDF2 + pimienta
```
hash(pin):
  salt = randomBytes(16)                         # Random.secure()
  dk0  = PBKDF2-HMAC-SHA256(password=UTF8(pin), salt, iter=kTargetIter, dkLen=32)
  (pepper, kid) = getOrCreatePepper()            # keystore; si no disponible -> (null,'none')
  dk   = kid != 'none' ? HMAC-SHA256(key=pepper, msg=dk0) : dk0
  return "pbkdf2-sha256$v1$<iter>$<b64(salt)>$<b64(dk)>$<kid>$<len(pin)>"

verify(pin, stored):
  p = parse(stored)
  dk0 = PBKDF2-HMAC-SHA256(UTF8(pin), p.salt, p.iter, 32)
  if p.kid != 'none':
     pepper = secureStorage.read('noova.pin.pepper.'+p.kid)
     if pepper == null: return false              # FALLA CERRADA
     dk = HMAC-SHA256(pepper, dk0)
  else:
     dk = dk0
  return constantTimeEquals(dk, p.dkB64decoded)
```
- **PBKDF2** se implementa como bucle estándar sobre `Hmac(sha256, …)` de `package:crypto` (añadir `crypto:
  ^3.0.x` a `pubspec.yaml`). Es pequeño, puro Dart y testeable con vectores publicados de PBKDF2‑HMAC‑SHA256.
- **Pimienta**: `getOrCreatePepper()` lee `noova.pin.pepper.k1` de `flutter_secure_storage`; si falta, genera
  32 bytes (`Random.secure()`), los guarda y devuelve `kid='k1'`. Si el almacén seguro lanza (no disponible),
  devuelve `(null,'none')` (degradación, **nunca** PIN claro).
- **Iteraciones**: `const int kTargetIter = 210000;` (ajustable). Medir en el dispositivo objetivo; si una
  derivación es muy lenta, bajar hasta ≈250–300 ms; si es muy rápida, subir. El valor **real** se persiste en
  la credencial. En `verify`, si `p.iter < kTargetIter`, tras un login exitoso se **re‑hashea** con el objetivo
  actual (FR‑018) — requiere el PIN en claro disponible en ese momento (lo está: el usuario lo tecleó).
- **Tiempo constante**: `constantTimeEquals(List<int> a, List<int> b)` recorre `max(len)` con XOR acumulado,
  sin corto‑circuito ni comparación de longitud temprana.

### D3 — Ejecución fuera del hilo de UI
La derivación (≥ 250 ms) corre en `Isolate.run(() => _deriveSync(...))` (o `compute`). `verify` es `async`.
`LockScreen._verify` pasa a `async`: al completar la longitud, deshabilita el teclado, muestra estado
"verificando" (spinner/`CircularProgressIndicator` pequeño) y, según el resultado, desbloquea o registra fallo.
El hash en `pin_setup` también es `async` (mismo aislamiento).

### D4 — Migración idempotente y no bloqueante (nueva versión de `dbSchemaVersion`)
`MigrationRunner.currentVersion` sube a **2**. Nueva `PinSecurityMigration` (o bloque dentro de `run`):
- `final s = await isar.appSettings.get(0)`; si `s?.pinHash` es **legado** (`isLegacyPin`):
  - `final v2 = await PinHasher.hash(s.pinHash!);` (genera sal/pimienta)
  - persistir `s..pinHash = v2` en la **misma** `writeTxn` que el incremento de `dbSchemaVersion`.
- Si el hashing lanza (almacén seguro caído/inesperado): **no** tocar `pinHash`; dejar legado; `dbSchemaVersion`
  **no** avanza para ese registro ⇒ reintenta en el próximo arranque; el lock usa **ruta legado** (D5) para no
  bloquear.
- Idempotente: una credencial v2 no es legado ⇒ no‑op. `if (version < 2) { PinSecurityMigration.upgrade; version = 2; }`.
- **Rollback**: ver ADR‑011 §D3. Formato desconocido ⇒ tratar como "PIN inválido ⇒ reconfigurar", no desbloquear.

### D5 — Verificación en `LockScreen` desacoplada del almacenamiento
`LockScreen` deja de recibir `pinHash` (string) y recibe primitivas **inyectables**:
```dart
LockScreen({
  required Future<bool> Function(String pin) verifyPin,   // PinHasher.verify o fake en tests
  required int pinLength,                                  // para puntos/auto-envío
  required VoidCallback onUnlocked,
  LockoutSnapshot? initialLockout,                         // fallos + lockoutUntil
  Future<void> Function()? onFailure,                      // persistir fallo
  Future<void> Function()? onSuccess,                      // reset contador
  bool biometricEnabled = false,
  Future<bool> Function()? authenticateBiometric,
})
```
- **Compatibilidad con legado**: `LockGate` construye `verifyPin` así: si `isLegacyPin(stored)` ⇒
  `(pin) async => constantTimeEquals(utf8(pin), utf8(stored))` **y** tras el éxito dispara la migración (D4) para
  ese registro; si es v2 ⇒ `PinHasher.verify`. Así, si la migración del arranque falló, el PIN de siempre sigue
  funcionando y se reintenta endurecer en el próximo login.
- **Longitud** (`pinLength`): v2 → `PinHasher.parse(stored).len`; legado → `stored.length`. Nunca `stored.length`
  de la credencial v2 (que es larga).

### D6 — Lockout persistente
`lib/data/services/pin_lockout.dart`:
- `const int kMaxAttempts = 5;` y `const List<Duration> kBackoff = [30s, 1m, 5m, 15m, 30m];` (tope final).
- `LockoutSnapshot evaluate(AppSettings s, DateTime now)` → `{locked: bool, remaining: Duration, attempts}`.
- `Future<AppSettings> recordFailure(AppSettings s, DateTime now)`: incrementa `pinFailedAttempts`; si `>= kMaxAttempts`, fija `pinLockoutUntil = now + kBackoff[min(attempts - kMaxAttempts, kBackoff.length-1)]`.
- `Future<AppSettings> recordSuccess(AppSettings s)`: `pinFailedAttempts = 0; pinLockoutUntil = null`.
- `LockGate` lee settings, calcula snapshot y se lo pasa a `LockScreen`; conecta `onFailure`/`onSuccess` a
  `recordFailure`/`recordSuccess` vía `SettingsRepository.update`.
- `LockScreen` cuenta atrás desde `lockoutUntil` **absoluto** con `Timer.periodic(1s)` recalculando
  `remaining = lockoutUntil - DateTime.now()` (no decremento de un entero que se reinicia al recrear el widget).
- Campos aditivos **nullable** en `AppSettings`: `int? pinFailedAttempts; DateTime? pinLockoutUntil;` (lectura `?? 0`).

### D7 — `FLAG_SECURE` global (Android)
`MainActivity.onCreate`:
```kotlin
override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
}
```
- Global e incondicional (cubre splash/primer frame y todas las pantallas). Sin dependencia de Dart.
- (Opcional, no en v1) `MethodChannel('noova/secure')` con `enable/disable` para política por pantalla futura.
- **iOS (nota)**: sin `FLAG_SECURE`; aplicar blurred overlay en `applicationWillResignActive` (documentado; fuera
  del build objetivo).

### D8 — Backup sin material del PIN
- `backup_service.dart::_snapshot()`: **quitar** `'pinHash': settings.pinHash` del mapa `settings`.
- `backup_service.dart::restoreJson()`: **ignorar** `s['pinHash']`; construir `AppSettings(... pinHash: null ...)`.
  En particular, un backup v1/v2 pre‑011 con PIN **en claro** **no** se reimporta: el PIN resultante es `null`.
- **`schemaVersion` se mantiene en 2** (la omisión de una clave opcional es tolerada por builds nuevas y viejas;
  cambiar a 3 rompería el restore de builds pre‑011 en un rollback). Se documenta que el PIN es **local** al
  dispositivo. Tras restaurar, la UI de datos debe indicar "reconfigura tu PIN".

### D9 — Cambio/deshabilitar/borrar PIN
- `pin_setup.dart`: al guardar/cambiar, `settings.pinHash = await PinHasher.hash(pin)`; al verificar el PIN
  actual para cambiar, `await PinHasher.verify(first, settings.pinHash!)` (o ruta legado). Al **deshabilitar**,
  `pinHash = null; pinFailedAttempts = 0; pinLockoutUntil = null;`.
- `settings_data_screen.dart` (borrar todo): además de `pinHash = null`, resetear los dos campos de lockout.

### D10 — i18n
Cadenas nuevas visibles (p. ej. "Verificando…", "Demasiados intentos, espera {n}", "Reconfigura tu PIN tras
restaurar") MUST añadirse a `AppLocalizations` (ARB es/en) según el patrón de spec 010, respetando
`test/l10n/no_hardcoded_strings_test.dart`.

---

## 4. Diagrama de flujo

**A) Desbloqueo (verify) con lockout:**

```mermaid
flowchart TD
  L[Montar /lock] --> E{lockoutUntil > now?}
  E -- sí --> W[mostrar cuenta atrás; teclado OFF]
  W --> E
  E -- no --> IN[entrada PIN]
  IN --> V[verifyPin off-isolate]
  V --> OK{correcto?}
  OK -- sí --> S[recordSuccess: reset contador] --> U[onUnlocked -> /dashboard]
  OK -- no --> F[recordFailure: ++contador; si >=N fijar lockoutUntil] --> L
```

**B) Arranque con PIN legado:**

```mermaid
flowchart TD
  A[main: MigrationRunner.run] --> B{pinHash es legado?}
  B -- no (v2) --> Z[lock normal con PinHasher.verify]
  B -- sí --> C[PinHasher.hash legado]
  C -- ok --> D[persistir v2 + dbSchemaVersion=2] --> Z
  C -- error seguro --> E[dejar legado; reintentar próximo arranque]
  E --> F[lock con ruta legado: compara en claro + migra tras login]
```

---

## 5. Archivos a crear / modificar

> **Esta tarea (B‑T1) NO toca código.** Tabla para la tarea de implementación (T2).

| Tipo | Ruta | Cambio |
|------|------|--------|
| **Nuevo** | `lib/data/services/pin_hasher.dart` | `hash`, `verify`, `parse`, `isLegacyPin`, `constantTimeEquals`; PBKDF2 sobre `crypto`; pimienta vía `flutter_secure_storage`; KDF off‑isolate. |
| **Nuevo** | `lib/data/services/pin_lockout.dart` | Política N/backoff; `evaluate`, `recordFailure`, `recordSuccess` sobre `SettingsRepository`. |
| **Nuevo** | `lib/data/migrations/pin_security_migration.dart` | Migración legado→v2 idempotente/no bloqueante (invocada por `MigrationRunner`). |
| **Modificar** | `lib/data/models/app_settings.dart` | `pinHash` reinterpretado como credencial v2; añadir `int? pinFailedAttempts`, `DateTime? pinLockoutUntil`. Regenerar `app_settings.g.dart`. |
| **Modificar** | `lib/data/migrations/migration_runner.dart` | `currentVersion = 2`; invocar `PinSecurityMigration.upgrade`. |
| **Modificar** | `lib/features/auth/lock_screen.dart` | Recibir `verifyPin`+`pinLength`+lockout (snapshot/callbacks) en vez de comparar `pinHash` en claro; estado "verificando"; cuenta atrás por hora absoluta. Conserva biometría (ADR‑009). |
| **Modificar** | `lib/core/router.dart` (`LockGate`) | Construir `verifyPin` (v2 o legado con migración‑tras‑login), `pinLength` y lockout desde settings; pasar a `LockScreen`. |
| **Modificar** | `lib/features/settings/widgets/pin_setup.dart` | Guardar con `PinHasher.hash`; verificar actual con `PinHasher.verify`/legado; limpiar lockout al deshabilitar. |
| **Modificar** | `lib/features/settings/screens/settings_data_screen.dart` | Reset de contador/lockout junto a `pinHash = null`. |
| **Modificar** | `lib/data/services/backup_service.dart` | Omitir `pinHash` en `_snapshot()`; ignorar `pinHash` en `restoreJson()`. |
| **Modificar** | `android/app/src/main/kotlin/com/noova/noova_finance/MainActivity.kt` | `FLAG_SECURE` global en `onCreate` (+ canal opcional). |
| **Modificar** | `pubspec.yaml` | Añadir `crypto: ^3.0.x` (o `pointycastle` si se prefiere PBKDF2 de librería). |
| **Modificar** | `lib/l10n/*.arb` (+ generados) | Cadenas nuevas (es/en). |
| **Nuevo/ampliar** | `test/data/services/pin_hasher_test.dart` | Vectores PBKDF2‑SHA256, round‑trip, sal única, pimienta ok/incorrecta/ausente, parse, legacy. |
| **Nuevo/ampliar** | `test/data/services/pin_lockout_test.dart` | Umbral N, backoff, persistencia, reset, evaluación por hora. |
| **Nuevo/ampliar** | `test/data/pin_security_migration_test.dart` | Legado→v2, idempotencia, fallback, datos preservados. |
| **Ampliar** | `test/data/services/backup_service_test.dart` | Export sin `pinHash`; restore deja PIN null; backup legado con PIN claro se ignora. |
| **Ampliar** | `test/features/auth/lock_screen_test.dart` | Adaptar a `verifyPin`/`pinLength`; lockout deshabilita y cuenta atrás. |

---

## 6. Plan TDD / pruebas (Red → Green → Refactor)

Art. III exige test que falla primero. Orden:

1. **Unit `PinHasher`** (`pin_hasher_test.dart`):
   - Vectores publicados PBKDF2‑HMAC‑SHA256 (con `kid=none`, sin pimienta): derivado esperado para (pin, salt, iter) fijos.
   - Round‑trip: `verify(pin, hash(pin)) == true`; `verify(otro, hash(pin)) == false`.
   - Sal única: `hash(pin) != hash(pin)` (dos sales distintas) y ambos verifican.
   - Pimienta: con pimienta en keystore (mock) verifica; con pimienta distinta → false; con `kid=k1` pero sin pimienta → **false** (falla cerrada).
   - `parse`: extrae `len`, `iter`, `kid`, `alg`, `version` correctos.
   - `isLegacyPin('1234')==true`; `isLegacyPin(v2)==false`.
   - `constantTimeEquals` casos borde (longitudes distintas → false; sin excepción).
2. **Unit `PinLockout`** (`pin_lockout_test.dart`):
   - < N fallos ⇒ sin lockout; alcanzar N ⇒ lockout con backoff[0]; N+1.. ⇒ escalones; tope; `remaining` correcto; tras expirar ⇒ desbloqueado.
   - Persistencia: escribir en repo, re‑instanciar, `evaluate` mantiene el lockout (simula reinicio).
   - `recordSuccess` resetea contador y `lockoutUntil`.
3. **Migración** (`pin_security_migration_test.dart`, Isar en memoria):
   - Sembrar `AppSettings(pinHash:'1234')`; `MigrationRunner.run` → `pinHash` es v2; `verify('1234')==true`, `verify('9999')==false`; `dbSchemaVersion==2`.
   - Idempotencia: correr dos veces ⇒ segundo arranque no re‑hashea (valor v2 estable / aún verifica).
   - Fallback: almacén seguro que lanza en `hash` ⇒ `pinHash` sigue '1234' (no se corrompe), app no crashea, ruta legado verifica.
   - Datos preservados: otras settings intactas.
4. **Backup** (`backup_service_test.dart`):
   - `_snapshot()` sin clave `pinHash`.
   - `restoreJson` de un backup con `pinHash` (claro o v2) ⇒ `AppSettings.pinHash == null`.
   - Round‑trip de datos financieros intacto (sin PIN).
5. **Widget `LockScreen`** (`lock_screen_test.dart`, adaptado):
   - `verifyPin` fake correcto ⇒ `onUnlocked`; incorrecto ⇒ no desbloquea.
   - `pinLength=4` con credencial v2 larga ⇒ 4 puntos, auto‑envío a los 4 dígitos.
   - Lockout vigente ⇒ teclado deshabilitado y cuenta atrás visible; al expirar habilita.
6. **FLAG_SECURE** (verificación de dispositivo, §7): captura negra / recents oculto; opcional `androidTest` sobre `window.attributes.flags`.
7. **Regresión**: suites existentes (lock, backup, settings, migraciones) verdes (base ≈224).

**Refactor:** aislar PBKDF2 puro (`deriveSync`) para testear con vectores sin keystore; aislar `getOrCreatePepper`
para inyectar doble en tests; `LockScreen` depende de callbacks, no de Isar.

**Matriz de trazabilidad FR → prueba:**

| FR | Prueba |
|----|--------|
| FR-001 (sin claro; formato v2) | 1 (parse/round‑trip), 3 (migración), 4 (backup) |
| FR-002 (verify correcto/incorrecto, tiempo constante) | 1, 5 |
| FR-003 (sal única) | 1 |
| FR-004 (pimienta keystore / falla cerrada) | 1 |
| FR-005 (off‑isolate) | 1/5 (verify async no bloquea; revisión) |
| FR-006 (migración idempotente/no bloqueante) | 3 |
| FR-007 (fallo cerrado ante formato desconocido; rollback) | 3, 5 |
| FR-008 (longitud por credencial) | 5 |
| FR-009 (FLAG_SECURE global nativo) | 6 |
| FR-010 (capturas/recents; iOS nota) | 6 |
| FR-011 (persistencia de lockout) | 2 |
| FR-012 (backoff N + reset) | 2 |
| FR-013 (evaluación al montar; cuenta atrás absoluta) | 2, 5 |
| FR-014 (backup sin PIN; restore ignora) | 4 |
| FR-015 (deshabilitar/borrar limpia) | 3/5 (y revisión de `pin_setup`/`settings_data`) |
| FR-016 (offline) | revisión (sin imports de red) |
| FR-017 (sin float/aritmética monetaria) | revisión |
| FR-018 (iteraciones almacenadas; re‑hash oportunista) | 1 |

Verificación final (harness del repo): `dart format` **solo archivos tocados**; `flutter analyze` (0);
`flutter test` (verde, sin romper ≈224); `dart run build_runner build --delete-conflicting-outputs` para
`app_settings.g.dart`.

---

## 7. Verificación de `FLAG_SECURE` (dispositivo)

`FLAG_SECURE` es una bandera de ventana nativa: **no** es observable por `flutter_test`. Estrategia:
- **Manual / instrumentada (obligatoria para SC‑004)** en dispositivo/emulador con la build:
  1. `adb shell screencap -p /sdcard/s.png` con la app abierta ⇒ imagen **negra** (sin contenido).
  2. Abrir el selector de recientes ⇒ miniatura de Noova **oculta/blanca**.
  3. (Opcional) `androidTest` que lea `activity.window.attributes.flags & FLAG_SECURE != 0`.
- El paso se documenta en el PR/QA de T2; no se inventa un test Dart que “simule” el flag nativo.

---

## 8. Constitution Check

| Artículo | Principio | Cómo lo cumple este plan |
|----------|-----------|--------------------------|
| **I — Offline-First** | Todo sin red | Hashing, lockout, FLAG_SECURE y migración son 100% locales; sin red ni telemetría. |
| **II — Privacy by Design** | Datos no salen del dispositivo | Se **refuerza**: PIN nunca en claro, backup sin PIN, capturas bloqueadas, pimienta fuera del backup. |
| **III — Test-First** | Rojo→verde | §6 ordena unit (hasher/lockout) → migración → backup → widget; nada de código sin test rojo. |
| **IV — Simplicity & YAGNI** | Mínimo viable | PBKDF2 (no Argon2) + pimienta; FLAG_SECURE **global** (no por pantalla); backup sin PIN; sin toggles. |
| **V — Data Integrity** | Decimal, nunca float | **No aplica**: no se toca dinero ni aritmética monetaria. Se deja constancia para el revisor. |
| **VI — UX Consistency** | UX consistente | Desbloqueo con breve "verificando"; lockout con cuenta atrás clara; tras restaurar, aviso de reconfigurar PIN. |

**Complexity Tracking:** sin violaciones. La ejecución de KDF off‑isolate y un servicio nuevo se justifican
por seguridad y no por *future-proofing*; el formato versionado es mínimo necesario para poder subir iteraciones.

---

## 9. Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|--------|---------|-----------|
| KDF congela la UI (~250 ms) | Jank perceptible | D3: `Isolate.run`/`compute` + estado "verificando"; tuning de iteraciones. |
| Iteraciones muy altas en gama baja | Desbloqueo lento | D2: objetivo medido ≈250–300 ms; valor persistido y ajustable; re‑hash oportunista. |
| Campos aditivos rompen el esquema Isar | Crash al abrir DB | Campos **nullable**; `build_runner`; test de migración con Isar en memoria. |
| Almacén seguro no disponible | No se puede usar pimienta | D2/D4: degradar a `kid=none` (PBKDF2 con sal); **nunca** PIN claro; migración deja legado y reintenta. |
| Restaurar backup deja app sin PIN | Ventana sin protección | D8: aviso explícito "reconfigura tu PIN"; el bloqueo es barrera de UI; el usuario decide. Documentado. |
| Downgrade rompe verificación de PIN | Usuario no puede desbloquear tras rollback | ADR‑011 §D3: migración de una vía; datos a salvo; formato desconocido ⇒ reconfigurar (no desbloquear). |
| Manipulación de reloj salta lockout | Brute‑force en el tiempo | Residual documentado; hora de pared; anti‑tamper robusto fuera de alcance. |
| Pimienta perdida (reset de keystore) | PIN no verificable | Falla cerrada ⇒ reconfigurar PIN (datos intactos). Documentado. |
| PIN de 4 dígitos = baja entropía | Ataque offline residual | Pimienta en keystore neutraliza fuga de archivo; subir longitud mínima es cambio futuro (fuera de alcance). |
| Tests existentes dependen de `pinHash=='1234'` | Suite roja | T2 adapta `lock_screen_test`/`backup_service_test` a `verifyPin`/sin‑PIN; se listan en §5. |

---

## 10. Preguntas abiertas / supuestos

1. **Iteraciones**: se fija `kTargetIter = 210000` como base; se ajusta midiendo en el dispositivo objetivo (≈250–300 ms). Un solo punto. No bloquea.
2. **Pimienta**: se implementa con `flutter_secure_storage`; si el entorno no la soporta se degrada a `kid=none`. No bloquea.
3. **Restaurar backup**: se opta por **no** transportar PIN (reconfigurar tras restaurar). Se avisa en UI. No bloquea.
4. **`schemaVersion` de backup**: se mantiene en **2** (omisión de clave tolerada) para no romper rollback.
5. **Plataforma**: Android es el objetivo; iOS solo nota (snapshot blur).

---

## 11. Definition of Done (para T2)

- [ ] `PinHasher` (hash/verify/parse/isLegacyPin/constantTimeEquals) + pimienta keystore; PBKDF2 sobre `crypto`; KDF off‑isolate.
- [ ] `PinLockout` (N=5, backoff escalado, persistencia, reset) integrado en `LockGate`/`LockScreen`.
- [ ] Migración legado→v2 en `MigrationRunner` (idempotente, no bloqueante, fallback) + `dbSchemaVersion=2`.
- [ ] `AppSettings` con campos aditivos nullable; `app_settings.g.dart` regenerado.
- [ ] `LockScreen`/`LockGate`/`pin_setup`/`settings_data_screen` adaptados (sin comparación en claro; longitud por credencial).
- [ ] `backup_service` omite/ignora `pinHash`; restore deja PIN null.
- [ ] `MainActivity.kt` fija `FLAG_SECURE` global; verificación de dispositivo documentada.
- [ ] Tests §6 verdes; matriz FR→test completa; suite existente (≈224) intacta.
- [ ] `flutter analyze` 0; `flutter test` verde; `dart format` (solo archivos tocados) sin diffs.
- [ ] Sin tocar keystore/CI/Obtainium; sin cambios de dinero/esquema destructivo.
