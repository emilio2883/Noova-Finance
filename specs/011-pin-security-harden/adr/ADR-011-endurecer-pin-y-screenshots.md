# ADR-011 — Endurecer PIN: PBKDF2‑HMAC‑SHA256 + sal + pimienta en keystore, migración idempotente, FLAG_SECURE global y lockout persistente

- **Estado**: Aceptado
- **Fecha**: 2026-12-05
- **Feature**: `011-pin-security-harden` (Backlog B — seguridad)
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas (tests/lint/CI). Por ser P1 (dinero/seguridad) requiere aprobación humana y merge manual.
- **Ejecuta** los riesgos residuales dejados por **ADR-009 §5** (PIN en claro + miniatura/`FLAG_SECURE`). No toca el cifrado en reposo (sigue fuera → spec aparte).
- **Relacionados**: `specs/011-pin-security-harden/{spec.md,plan.md,threat-model.md}`, `specs/009-relock-pin-resume/adr/ADR-009-relock-pin-resume.md`, `specs/008-backup-inversiones/adr/ADR-008-cobertura-total-colecciones-v2.md`, Constitución (`.specify/memory/constitution.md`, Art. I–VI)

---

## 1. Contexto

Noova Finance es una app **offline‑first** de finanzas personales protegida por **PIN** (4–6 dígitos). La inspección directa del código (ver `plan.md` §2; `graphify` no está disponible en el entorno, igual que en ADR‑009) confirma tres defectos:

1. **PIN en claro.** `lib/features/settings/widgets/pin_setup.dart:90` hace `settings.pinHash = pin;` y la comparación de cambio es `first != settings.pinHash` (`:55`). El campo se llama `pinHash` pero almacena el PIN legible. `lib/features/auth/lock_screen.dart:61` verifica con `_entered == widget.pinHash`. `backup_service.dart:228` **exporta** y `:483` **reimporta** ese valor tal cual. ⇒ Filtrar la DB de Isar o un `.noova` entrega el PIN.
2. **Sin `FLAG_SECURE`.** `grep` no encuentra `FLAG_SECURE` en `lib/`, `android/` ni `ios/`. `MainActivity.kt` es un `FlutterActivity` vacío. ⇒ Capturas y miniatura de recents muestran datos financieros.
3. **Límite de intentos evadible.** `lock_screen.dart:38‑89`: `_strikes` y cooldown de 30 s viven **en memoria** del `State`. Matar/reabrir el proceso (o reiniciar el equipo) los resetea ⇒ brute‑force del PIN trivial entre reinicios.

Además, el PIN de 4–6 dígitos tiene **entropía baja** (10⁴–10⁶ combinaciones): ninguna KDF convierte un PIN débil en uno fuerte. El objetivo realista es **eliminar el PIN en claro**, **encarecer** el ataque offline y **cerrar** los vectores de captura/miniatura y brute‑force interactivo, dejando documentados los residuales que requieren cifrado en reposo o compromiso total del dispositivo.

### El activo clave: el atacante del enunciado no tiene el dispositivo

El problema declarado es "**si se filtra la DB/backup**, el PIN queda expuesto". Ese atacante tiene **solo los bytes** de la DB/backup, **no** el keystore del dispositivo. Esto habilita la decisión arquitectónica central: **añadir una pimienta (pepper) secreta guardada en el keystore del SO, fuera de la DB y del backup**. Sin la pimienta, un atacante con la DB **no puede verificar candidatos offline** aunque conozca la KDF y la sal. La pimienta transforma el modelo de amenaza del caso real (fuga de archivo) de "10⁴ intentos offline" a "requiere extraer también el keystore del dispositivo".

## 2. Decisión

**Adoptar PBKDF2‑HMAC‑SHA256 con sal aleatoria por credencial + pimienta de 32 bytes en el keystore (`flutter_secure_storage`), en un formato versionado y auto‑descriptivo; migrar el PIN legado en claro de forma idempotente y no bloqueante; activar `FLAG_SECURE` global en Android fijado nativamente; y persistir un lockout con backoff escalado.**

Decisiones concretas:

### D1 — Algoritmo: PBKDF2‑HMAC‑SHA256 (no Argon2/bcrypt/SHA256 simple)
- **KDF = PBKDF2‑HMAC‑SHA256**, `dkLen = 32` bytes, iteraciones objetivo **≥ 210 000** (base OWASP 2023 para PBKDF2‑SHA256), ajustadas para que una derivación tarde **≈ 250–300 ms** en el dispositivo Android objetivo (medido y almacenado en la credencial).
- **Sal = 16 bytes** aleatorios de `Random.secure()`, única por credencial.
- **Pimienta = 32 bytes** aleatorios de `Random.secure()`, en `flutter_secure_storage` bajo clave versionada `noova.pin.pepper.<kid>`. Se aplica como **HMAC‑SHA256(pepper, dk_pbkdf2)** (construcción de "pepper" sobre la salida del KDF). Si no hay pimienta, la credencial se guarda en modo `kid=none` (PBKDF2 puro, sin pimienta).
- **Formato almacenado** (String en `AppSettings.pinHash`):
  ```
  pbkdf2-sha256$v1$<iter>$<saltB64>$<dkB64>$<kid>$<len>
  ```
  auto‑descriptivo: algoritmo, versión de formato, iteraciones, sal, derivado final, id de pimienta y longitud del PIN. **Nunca** contiene el PIN.

**Por qué PBKDF2 y no Argon2id/bcrypt:**

| Opción | Pros | Contras en este proyecto | Veredicto |
|--------|------|--------------------------|-----------|
| **PBKDF2‑HMAC‑SHA256** | Estándar, vetted; implementable sobre `package:crypto` (HMAC/SHA‑256) con un bucle PBKDF2 estándar, sin dependencias pesadas; **testeable con vectores publicados**; rápido de integrar; barato en CPU comparado con Argon2 | Menor resistencia a GPU que Argon2 en aislamiento | ✅ **Elegido** — la **pimienta en keystore** ya neutraliza el ataque offline por fuga de DB; la dureza extra de Argon2 es marginal para el caso declarado |
| Argon2id | Mejor opción OWASP; memory‑hard, resiste GPU/ASIC | Requiere `pointycastle`/paquete argon2; **costoso en CPU/RAM en gama baja**, debe correr en isolate, vectores de test más laboriosos; mayor complejidad de implementación/mantenimiento para un equipo pequeño | Reservado como **upgrade futuro** (el formato versionado por `alg` lo permite sin romper hashes previos) |
| bcrypt | Maduro | Dart: sin paquete de referencia estándar tan simple; límite de 72 bytes (irrelevante para PIN) pero ecosistema menos directo | No |
| SHA‑256 + sal + iteraciones "casero" | Simple | **No** es una KDF endurecida estándar; iterar SHA‑256 manual es propenso a errores y no aporta garantías | No |

> **Nota de honestidad de ingeniería:** con un PIN de 4–6 dígitos, **ninguna** KDF es "segura" ante un atacante que posea el dispositivo + keystore. La decisión óptima para el **caso declarado (fuga de DB/backup)** es la **pimienta fuera del backup**; el KDF lento es defensa en profundidad para el residual en‑dispositivo. Se documenta en `threat-model.md` y se recomienda (fuera de alcance v1) subir la longitud mínima del PIN.

### D2 — Pimienta fuera de la DB y del backup (defensa en profundidad decisiva)
- Pimienta en `flutter_secure_storage` (Android Keystore vía EncryptedSharedPreferences). **No** es parte de `AppSettings` ⇒ **no** viaja en el backup `.noova`.
- Verificación **falla cerrada**: si la credencial declara `kid=k1` pero la pimienta no existe/está corrupta (p. ej. tras un reset de keystore), `verify` devuelve **false** y se ofrece reconfiguración de PIN (nunca "desbloqueado").
- Si el almacén seguro no está disponible al crear/migrar, se usa `kid=none` (PBKDF2 con sal, **sin** PIN en claro). Se documenta como degradación aceptada.
- Rotación futura de pimienta: nueva `kid` + re‑hash oportunista tras login; el campo `kid` en el formato lo habilita.

### D3 — Migración idempotente y no bloqueante (legado → v2)
Como el PIN legado **está disponible en claro** en `AppSettings.pinHash`, la migración puede hacerse **al inicio** (no requiere que el usuario teclee el PIN):
- En `MigrationRunner` (nueva versión de `dbSchemaVersion`, p. ej. `2`), detectar `pinHash` **legado** con `isLegacyPin(stored)`: no tiene prefijo `pbkdf2-sha256$` y coincide con `^\d{4,6}$`.
- Si es legado: generar sal (+ pimienta si hay almacén seguro), calcular `PinHasher.hash(legacyPin)` y persistir la credencial v2 **en la misma transacción** que el resto de settings; incrementar `dbSchemaVersion`.
- **Idempotente:** una credencial ya v2 no es "legado" ⇒ no se re‑hashea. Re‑ejecutar es no‑op.
- **No bloqueante / fallback:** si el hashing falla (almacén seguro caído, error inesperado), **se deja el valor legado intacto**, la app sigue arrancando y el **lock debe verificar contra el valor legado** (ruta de compatibilidad) y reintentar el hash tras un login exitoso. El usuario nunca queda afuera por una migración parcial.
- **Rollback:** la migración de **credencial** es de una sola vía; una build pre‑011 no entiende el formato v2 y el PIN deja de verificar. Los **datos financieros no se tocan** (Isar intacto; el backup no lleva PIN), por lo que el rollback es **data‑safe** y solo exige reconfigurar el PIN. Un `pinHash` de **formato desconocido** se trata como **fallo cerrado** (exigir re‑setup), nunca como desbloqueo.

### D4 — `FLAG_SECURE` global fijado nativamente (Android)
- `MainActivity.onCreate` fija `window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)` **incondicionalmente**.
- Se elige **global** (toda la app) y **nativo** por: (a) cubre el **primer frame** y el **splash** antes de que Dart arranque; (b) toda pantalla de esta app muestra datos financieros → granularidad por pantalla no aporta valor real (Art. IV, YAGNI); (c) cero dependencias nuevas, control total.
- Se deja preparado (opcional, no bloqueante) un `MethodChannel('noova/secure')` para una futura política por pantalla, pero **v1 no lo usa**.
- **iOS (nota):** no existe equivalente a `FLAG_SECURE` para capturas; se aplica **capa de privacidad sobre el snapshot** al pasar a segundo plano (`applicationWillResignActive` → blur/placeholder). Fuera del build objetivo (Android), se documenta.

### D5 — Lockout persistente con backoff escalado
- Campos aditivos en `AppSettings`: `pinFailedAttempts` (int?, se lee `?? 0`) y `pinLockoutUntil` (DateTime?). **Nullable** para que Isar los migre sin fricción (campos aditivos).
- Política: **N = 5** fallos consecutivos dispara lockout; el **5.º..n** aplica backoff **escalado** `[30 s, 1 min, 5 min, 15 min, 30 min (tope)]`. Cada fallo adicional dentro del lockout extiende el siguiente escalón (hasta el tope).
- La UI lee `pinLockoutUntil` **al montar** `/lock`; si `now < until`, deshabilita la entrada y muestra cuenta atrás desde la **hora absoluta** (no un `Timer` relativo que se reinicia). Al expirar, habilita. Un desbloqueo exitoso **resetea** contador y lockout.
- **Persistencia** ⇒ sobrevive matar la app y reiniciar el dispositivo (corrige el defecto actual). Se documenta el residual de manipulación de reloj (hora de pared).

### D6 — Backup: el PIN es local al dispositivo
- **Exportar:** omitir la clave `pinHash` del mapa `settings` (ni claro ni credencial). Se **conserva** `schemaVersion = 2` (la omisión de una clave es tolerada por builds nuevas y viejas; ver `plan.md` §3/§5) para no romper el round‑trip ni el rollback.
- **Restaurar:** ignorar cualquier `pinHash` presente (incluido un **PIN en claro** de backups v1/v2 pre‑011). Resultado: tras restaurar, el PIN queda **sin configurar**; el usuario lo reconfigura. Los datos financieros se restauran íntegros.
- Justificación: al ser el PIN local al dispositivo (y la pimienta local al keystore), transportar el hash a otro equipo no permitiría verificarlo (kid/pimienta distintos) y solo añadiría superficie. **No llevar el PIN** es la opción más segura y simple.
- Mitigación del cambio de comportamiento: la pantalla de datos debe indicar que, tras restaurar, hay que reconfigurar el PIN.

### D7 — Verificación en tiempo constante y fuera del hilo de UI
- `PinHasher.verify(pin, stored)` calcula el derivado (off‑isolate) y compara con `constantTimeEquals(bytesA, bytesB)` (longitud fija, sin corto‑circuito) para no filtrar información por temporización.
- La derivación (≥ 250 ms) corre en `Isolate.run`/`compute`; `LockScreen` muestra un estado "verificando" breve y deshabilita el teclado mientras tanto.

## 3. Alternativas consideradas

| # | Alternativa | Descripción | Por qué se descarta |
|---|-------------|-------------|---------------------|
| A | **Status quo (PIN en claro, sin FLAG_SECURE, cooldown en memoria)** | No tocar nada | Es el conjunto de defectos que motiva el ADR. Inaceptable. |
| B | **Guardar el PIN en `flutter_secure_storage` en claro (sin KDF)** | Mover el PIN al keystore tal cual | Mejora, pero un backup/DB no lo tendría… y si luego se exporta o el keystore se compromete, es claro. No satisface "nunca en claro" ni defensa en profundidad. Además el storage puede migrar/backupearse en algunos setups. |
| C | **SHA‑256(salt‖pin) simple** | Hash rápido con sal | Sin factor de trabajo ni memoria; un atacante con la DB hace 10⁴ hashes triviales. No es KDF endurecida. |
| D | **Argon2id primario** | KDF memory‑hard | Mejor contra GPU *en aislamiento*, pero costoso/inestable en gama baja, más complejo de implementar y testear; **aporta poco frente a la pimienta‑keystore** para el caso declarado. Se reserva como upgrade. |
| E | **FLAG_SECURE por pantalla con toggle de usuario** | Granular, controlable | Superficie extra (canal nativo + estado por ruta + riesgo de olvidar una pantalla); todas las pantallas muestran datos financieros. Se prefiere **global ON**. |
| F | **Lockout solo en memoria (con test de reinicio)** | Mantener `_strikes` | Evadible matando la app — el defecto actual. Requiere persistencia. |
| G | **Excluir el PIN del backup (sin pimienta) y guardar solo hash con sal** | Correcto pero sin defensa en profundidad | Válido como **baseline**; se adopta **además** de la pimienta. La pimienta es lo que defiende ante fuga de archivo. |
| ✅ | **PBKDF2‑SHA256 + sal + pimienta‑keystore; migración idempotente; FLAG_SECURE global; lockout persistente; backup sin PIN** | Combinación completa | Cubre el caso declarado (fuga de DB/backup) por la pimienta, encarece el residual en‑dispositivo, cierra captura/miniatura y brute‑force interactivo, con formato versionado para evolucionar. |

## 4. Consecuencias

### Positivas
- **El PIN nunca está en claro** en DB ni en backup (SC‑001/SC‑006).
- **Fuga de archivo** (DB o `.noova`) deja de permitir recuperar/verificar el PIN: falta la pimienta del keystore (modelo de amenaza del enunciado neutralizado).
- **Capturas y miniatura** bloqueadas globalmente, incluso en splash/arranque (fijado nativo).
- **Brute‑force interactivo** frenado por lockout persistente con backoff (sobrevive reinicios).
- **Migración transparente**: los usuarios existentes conservan su PIN; idempotente y con fallback.
- **Evolutivo**: formato versionado (`alg`/`v1`) permite Argon2id o más iteraciones en el futuro sin invalidar hashes.
- **Offline‑first intacto**; sin red ni telemetría (Art. I/II).

### Negativas / costos asumidos
- **Desbloqueo ligeramente más lento** (~250–300 ms por KDF): se mitiga con estado "verificando" y ejecución off‑isolate; es deliberado.
- **Cambio de comportamiento del backup**: tras restaurar hay que **reconfigurar el PIN** (antes se reimportaba). Aceptado por seguridad; debe comunicarse en UI/changelog.
- **Migración de PIN de una sola vía**: un downgrade a pre‑011 exige reconfigurar el PIN (datos a salvo). Documentado.
- **Pimienta no disponible** en algunos entornos ⇒ credencial degradada sin pimienta (nunca PIN claro).
- **Nueva superficie de test**: hashing/verify, migración, lockout persistente, backup sin PIN, y verificación de `FLAG_SECURE` en dispositivo (manual/instrumentada).

### Neutras
- El diseño visual de `/lock` no cambia (salvo estado "verificando" y mensaje de lockout).
- La biometría sigue inerte en producción (ADR‑009); su activación es cambio aparte.
- El cifrado en reposo de Isar sigue fuera de alcance (spec aparte).

## 5. Threat model ligero (STRIDE) — resumen

Detalle completo en `threat-model.md`. Tabla resumen:

| Amenaza (STRIDE) | Vector | Tratamiento en este ADR | Estado |
|------------------|--------|-------------------------|--------|
| **Spoofing** | Suplantar identidad para entrar | PIN verificado contra credencial (KDF); biometría opcional (inerte) | Cubierto |
| **Tampering** | Alterar credencial/estado de lockout en disco | Atacante con **escritura** en DB ya posee los datos (offline); lockout defiende al atacante físico casual sin escritura | Mitigado (residual documentado) |
| **Repudiation** | Negar acciones | N/A en esta capa | — |
| **Information disclosure** | **Leer PIN en claro de DB/backup** (vector principal) | KDF+sal; **pimienta‑keystore fuera del backup**; backup sin PIN | **Cubierto** (objetivo) |
| **Information disclosure** | **Captura de pantalla / miniatura de recents** | `FLAG_SECURE` global nativo; snapshot blur iOS (nota) | **Cubierto** (Android) |
| **Denial of service / brute‑force** | Probar PINs repetidamente | Lockout persistente + backoff; PIN baja entropía = residual | Mitigado (residual entropía) |
| **Elevation of privilege** | Rollback de build para saltar PIN | Migración de una vía; formato desconocido ⇒ fallo cerrado | Cubierto |
| **Elevation of privilege** | Manipular reloj para saltar lockout | Hora de pared; anti‑tamper robusto fuera de alcance | **Residual** (documentado) |
| **Memory retention / forense** | Datos/PIN en memoria o Isar sin cifrar | Bloqueo es barrera de UI; **cifrado en reposo fuera de alcance** | **Residual** (spec aparte) |

## 6. Implicaciones de implementación (resumen; detalle en `plan.md`)

- **Nuevo** `lib/data/services/pin_hasher.dart`: `PinHasher.hash(pin)`, `PinHasher.verify(pin, stored)`, `PinHasher.parse(stored)` (→ largura/iter/kid), `PinHasher.isLegacyPin(stored)`, `constantTimeEquals`. KDF off‑isolate. Añadir `crypto` a `pubspec.yaml`.
- **Nuevo** `lib/data/services/pin_lockout.dart`: política N/backoff; `evaluate(AppSettings, now)`, `recordFailure(...)`, `recordSuccess(...)` sobre `SettingsRepository`.
- **Modificar** `lib/data/models/app_settings.dart`: reinterpretar `pinHash` como credencial v2; añadir `int? pinFailedAttempts`, `DateTime? pinLockoutUntil`. Regenerar `app_settings.g.dart` (`build_runner`).
- **Modificar** `lib/data/migrations/migration_runner.dart`: nueva versión de `dbSchemaVersion`; migrar PIN legado → v2 (idempotente, no bloqueante).
- **Modificar** `lib/features/auth/lock_screen.dart`: recibir `verifyPin` (Future<bool> Function(String)) + `pinLength` + estado/callbacks de lockout en vez de comparar contra `pinHash` en claro; estado "verificando"; cuenta atrás de lockout.
- **Modificar** `lib/core/router.dart` (`LockGate`): construir el verificador desde la credencial y el estado de lockout; pasar `pinLength` derivado.
- **Modificar** `lib/features/settings/widgets/pin_setup.dart`: guardar con `PinHasher.hash`; verificar el PIN actual con `PinHasher.verify`; limpiar lockout al deshabilitar.
- **Modificar** `lib/data/services/backup_service.dart`: omitir `pinHash` en `_snapshot()`; ignorar `pinHash` en `restoreJson()`.
- **Modificar** `android/app/src/main/kotlin/com/noova/noova_finance/MainActivity.kt`: `FLAG_SECURE` global en `onCreate` (+ canal opcional).
- **Nuevo/ampliar tests**: `test/data/services/pin_hasher_test.dart`, `pin_lockout_test.dart`, `test/data/pin_security_migration_test.dart`, ampliar `backup_service_test.dart`, `lock_screen_test.dart`.

## 7. Verificación (gates deterministas)

- **Unit** `PinHasher`: vectores publicados de PBKDF2‑HMAC‑SHA256 + round‑trip hash→verify; sal única; pimienta correcta/incorrecta/ausente (falla cerrada); formato parse; legacy detect.
- **Unit** `PinLockout`: umbral N, backoff escalado, persistencia (re‑instanciar repo), reset en éxito, evaluación por hora absoluta.
- **Migración**: legado `"1234"` → v2 verifica `"1234"`/rechaza `"9999"`; idempotencia; fallback si almacén seguro cae; datos preservados.
- **Backup**: export sin `pinHash`; restore deja PIN sin configurar; backup legado con PIN claro se ignora.
- **Widget** `LockScreen`: correcto/incorrecto con `verifyPin` inyectado; lockout deshabilita entrada y cuenta atrás; longitud por `pinLength`.
- **FLAG_SECURE**: verificación en dispositivo (captura negra / recents oculto) documentada; opcional `androidTest` sobre flags de ventana.
- **Sin regresión**: suites existentes verdes (base ≈224); `flutter analyze` = 0; `dart format --set-exit-if-changed` sin diffs.

Una decisión se considera cumplida cuando **todos** los tests de la matriz FR→test del `plan.md` §6 pasan (Art. III).

## 8. Referencias

- `specs/011-pin-security-harden/spec.md` — requisitos FR‑001…FR‑018, US1–US4.
- `specs/011-pin-security-harden/plan.md` — enfoque técnico, formato, migración, TDD, riesgos.
- `specs/011-pin-security-harden/threat-model.md` — STRIDE completo.
- `specs/009-relock-pin-resume/adr/ADR-009-relock-pin-resume.md` §5 — residuales que este ADR ejecuta.
- `specs/008-backup-inversiones/adr/ADR-008-cobertura-total-colecciones-v2.md` — backup v2 (se ajusta para no llevar PIN).
- `.specify/memory/constitution.md` — Art. I (offline), II (privacidad), III (TDD), IV (simplicidad), V (integridad; N/A), VI (UX).
- OWASP Password Storage Cheat Sheet (PBKDF2‑HMAC‑SHA256 ≥ 210 000 iteraciones, pepper).
- Código inspeccionado: `lib/features/settings/widgets/pin_setup.dart`, `lib/features/auth/lock_screen.dart`, `lib/core/router.dart`, `lib/main.dart`, `lib/data/services/backup_service.dart`, `lib/data/models/app_settings.dart`, `lib/data/migrations/migration_runner.dart`, `lib/data/repositories/settings_repo.dart`, `android/app/src/main/kotlin/com/noova/noova_finance/MainActivity.kt`, `pubspec.yaml`.
