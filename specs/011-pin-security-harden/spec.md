# Feature Specification: Endurecer PIN y seguridad de pantallas

**Feature Branch**: `011-pin-security-harden` (Backlog B — seguridad)

**Created**: 2026-12-05

**Status**: Draft (diseño consolidado T1 — sin código)

**Input**: Post-ADR-009 (re-bloqueo en resume) quedan tres fugas de seguridad en Noova Finance:

1. `AppSettings.pinHash` guarda el **PIN en claro** (pese al nombre; `pin_setup.dart` hace `settings.pinHash = pin`). Si se filtra la DB de Isar o un backup `.noova`, el PIN queda expuesto.
2. **Sin `FLAG_SECURE`**: screenshots y la miniatura del app-switcher (recents) pueden mostrar datos financieros.
3. **Sin límite de intentos persistente**: el cooldown actual (3 strikes → 30 s) vive en memoria de `LockScreen` y **se resetea al matar/reabrir el proceso** → brute-force del PIN trivial entre reinicios.

## Alcance

Este cambio endurece **el almacenamiento del PIN**, la **privacidad de pantalla** y el **rate-limit del desbloqueo**. **No** rediseña el flujo `LockScreen`/`LockGate` (se reutiliza), **no** cifra Isar en reposo (fuera de alcance v1 → spec aparte) y **no** toca keystore de firma, CI ni Obtainium.

Términos operativos:

- **PIN en claro**: el PIN como cadena de 4–6 dígitos legible (p. ej. `"1234"`), verificable por comparación directa.
- **Credencial de PIN (v2)**: cadena versionada y auto-descriptiva que contiene algoritmo, iteraciones, sal, hash derivado, id de pimienta y longitud — **nunca** el PIN. Ver formato en `plan.md` §3.
- **Sal (salt)**: bytes aleatorios únicos por PIN, almacenados junto al hash; evita tablas precomputadas y que dos PIN iguales produzcan el mismo hash.
- **Pimienta (pepper)**: secreto aleatorio de 32 bytes guardado **fuera** de la DB, en el almacén seguro del SO (`flutter_secure_storage` → Android Keystore). No viaja en el backup. Es defensa en profundidad: sin la pimienta, filtrar solo la DB no permite verificar PINs offline.
- **KDF**: función de derivación de clave lenta (PBKDF2-HMAC-SHA256 en v1). Ver ADR-011.
- **Lockout**: bloqueo temporal del desbloqueo tras N fallos, medido en tiempo y **persistido** (sobrevive reinicio de proceso y de dispositivo).
- **Migración de PIN**: conversión idempotente del PIN legado en claro → credencial v2, sin bloquear al usuario ni perder el PIN válido.
- **FLAG_SECURE**: bandera de ventana de Android que impide capturas de pantalla y oculta la miniatura en recents.

## Relación con cambios previos

- **ADR-009 / spec 009** (re-bloqueo en resume): dejó *fuera de alcance* endurecer el PIN, `FLAG_SECURE` y el cifrado en reposo (riesgos residuales documentados en ADR-009 §5). **Este cambio ejecuta esos residuales de PIN y pantalla** (el cifrado en reposo sigue fuera → spec aparte).
- **spec 008 / ADR-008** (backup v2): el backup serializa `AppSettings.pinHash` tal cual (`backup_service.dart:228`) y lo reimporta (`:483`). Este cambio **ajusta** el backup para que no transporte material del PIN.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - El PIN nunca se guarda en claro (Priority: P1)

Como usuario, si alguien accede a la base de datos o a mi archivo de respaldo, no quiero que pueda leer mi PIN en texto legible.

**Why this priority**: Es el defecto central del backlog. Un PIN en claro convierte cualquier fuga de DB/backup en compromiso directo de la app.

**Independent Test**: Configurar PIN `"1234"`; inspeccionar `AppSettings.pinHash` en Isar y el JSON exportado: no debe aparecer `"1234"` ni un patrón `^\d{4,6}$`; debe aparecer una credencial v2 (`pbkdf2-sha256$v1$…`). El desbloqueo con `"1234"` sigue funcionando.

**Acceptance Scenarios**:

1. **Given** un PIN configurado, **When** se lee `AppSettings.pinHash` de la DB, **Then** el valor NO es una cadena de 4–6 dígitos y cumple el formato v2.
2. **Given** un PIN configurado, **When** se exporta el backup `.noova`, **Then** el JSON **no contiene** ninguna clave ni valor con material del PIN (ni claro ni hash).
3. **Given** la credencial v2 almacenada, **When** el usuario introduce el PIN correcto, **Then** el desbloqueo ocurre; **When** introduce uno incorrecto, **Then** permanece bloqueado.

---

### User Story 2 - Migración sin bloquear a usuarios existentes (Priority: P1)

Como usuario que ya tenía PIN en versiones anteriores, al actualizar a esta versión quiero que mi PIN siga funcionando y que se endurezca automáticamente, sin que me obliguen a reconfigurarlo.

**Why this priority**: Una migración que bloquee o pierda el acceso a las finanzas es inaceptable. La actualización debe ser transparente.

**Independent Test**: Sembrar `AppSettings.pinHash = "1234"` (legado); arrancar con la versión nueva; `pinHash` queda como credencial v2; introducir `"1234"` desbloquea; introducir `"9999"` no. Re-ejecutar la migración no altera el resultado (idempotente).

**Acceptance Scenarios**:

1. **Given** un PIN legado en claro, **When** arranca la app nueva (migración al inicio), **Then** `pinHash` se reemplaza por la credencial v2 y el PIN original sigue verificando correctamente.
2. **Given** la migración ya aplicada, **When** se vuelve a ejecutar (segundo arranque), **Then** es idempotente (no re-hashea, no cambia el valor, no degrada).
3. **Given** que el almacén seguro no está disponible en el dispositivo, **When** se migra, **Then** el usuario NO queda bloqueado (se usa credencial sin pimienta) y el PIN sigue funcionando.

---

### User Story 3 - Impedir capturas y miniatura del app-switcher (Priority: P1)

Como usuario, no quiero que mis datos financieros aparezcan en capturas de pantalla ni en la miniatura de "apps recientes".

**Why this priority**: Fuga de información por captura/miniatura es un vector directo de exposición visual de las finanzas.

**Independent Test**: Con `FLAG_SECURE` activo en Android, un `adb shell screencap` produce imagen negra y la miniatura en recents aparece vacía/oculta. (Verificación de dispositivo; ver `plan.md` §6.)

**Acceptance Scenarios**:

1. **Given** la app abierta en cualquier pantalla, **When** se intenta una captura de pantalla, **Then** el contenido NO se captura (imagen negra).
2. **Given** la app en segundo plano, **When** se abre el selector de apps recientes, **Then** la miniatura NO muestra datos financieros (aparece oculta/en blanco).
3. **Given** iOS (solo nota, objetivo Android), **When** la app pasa a segundo plano, **Then** se documenta que se aplica una capa de privacidad sobre el snapshot (la captura manual de iOS no se puede bloquear).

---

### User Story 4 - Límite de intentos persistente (Priority: P1)

Como usuario, quiero que tras varios PIN erróneos la app imponga una espera creciente que no pueda saltarse reiniciando la app, para dificultar el brute-force.

**Why this priority**: El cooldown actual es en memoria y se evade matando la app; sin persistencia el límite es cosmético.

**Independent Test**: Fallar el PIN N veces; la pantalla queda bloqueada con cuenta atrás; matar y reabrir la app dentro de la ventana → sigue bloqueada; al expirar, vuelve a aceptar intentos.

**Acceptance Scenarios**:

1. **Given** intentos fallidos acumulados bajo el umbral N, **When** el usuario falla de nuevo, **Then** puede reintentar sin espera (hasta llegar a N).
2. **Given** N fallos consecutivos, **When** se alcanza el umbral, **Then** el desbloqueo se bloquea durante el backoff correspondiente y se muestra la cuenta atrás.
3. **Given** un lockout activo, **When** el usuario mata y reabre el proceso (o reinicia el dispositivo) antes de que expire, **Then** el lockout persiste hasta su hora de fin.
4. **Given** un desbloqueo correcto, **When** ocurre antes de alcanzar N, **Then** el contador de fallos se reinicia a 0.

---

### Edge Cases

- **Arranque en frío con PIN legado**: la migración corre antes de mostrar `/lock`; el usuario ve el lock con su PIN de siempre (verificar contra valor legado como respaldo si la migración falló en este arranque).
- **Almacén seguro no disponible** (algunos emuladores/equipos): se degrada a credencial sin pimienta; nunca se vuelve a guardar el PIN en claro.
- **Fallback legado**: si la migración no pudo correr y `pinHash` sigue en claro, el lock debe seguir aceptando el PIN correcto (compat) y **reintentar** el hash tras un login exitoso; nunca dejar al usuario afuera por una migración parcial.
- **Restaurar un backup**: el PIN no viaja en el backup; tras restaurar, el usuario debe **reconfigurar** el PIN (los datos quedan intactos; el bloqueo es barrera de UI, no cifrado).
- **Backup antiguo que sí contiene PIN en claro** (v1/v2 pre-011): al restaurar, el PIN del backup se **ignora** (no se reimporta en claro); se exige reconfigurarlo.
- **Downgrade / rollback** a una build pre-011: la build vieja no entiende la credencial v2; el PIN deja de verificar. Los **datos quedan intactos**; se debe reconfigurar el PIN. Se documenta como migración de PIN de una sola vía.
- **Cambio de PIN / deshabilitar PIN**: debe limpiar el estado de lockout y reemplazar/anular la credencial.
- **Borrar todos los datos** (`settings_data_screen`): además de `pinHash = null`, resetear contador y lockout.
- **Reloj manipulable**: el lockout usa hora de pared; adelantar el reloj es un vector residual documentado (ver `threat-model.md`).
- **Biometría coexistente**: la biometría `local_auth` (hoy inerte) tiene su propio límite del SO; el lockout de PIN es independiente. No se cuenta un fallo biométrico como fallo de PIN (documentado).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El PIN MUST almacenarse **solo** como credencial derivada (KDF + sal), nunca en claro, en `AppSettings.pinHash`. El formato MUST ser versionado y auto-descriptivo (algoritmo, iteraciones, sal, hash, id de pimienta, longitud).
- **FR-002**: La verificación del PIN MUST comparar en **tiempo constante** el derivado calculado contra el almacenado; PIN correcto ⇒ desbloqueo; incorrecto ⇒ permanece bloqueado y cuenta como fallo.
- **FR-003**: La **sal** MUST ser aleatoria (criptográficamente segura) y única por credencial; dos PIN iguales MUST producir credenciales distintas.
- **FR-004**: La **pimienta** MUST almacenarse en `flutter_secure_storage` (keystore del SO), **fuera** de Isar y del backup. Si no está disponible, la credencial MUST degradarse a modo sin pimienta (nunca a PIN en claro) y la verificación MUST fallar cerrada si la credencial declara pimienta pero ésta no existe.
- **FR-005**: El cálculo del KDF MUST ejecutarse **fuera del hilo de UI** (isolate/`compute`) para no congelar la interfaz durante el desbloqueo.
- **FR-006**: Los registros con PIN **legado en claro** MUST migrarse a credencial v2 de forma **idempotente** (al inicio vía `MigrationRunner`, con respaldo de re-hash tras login exitoso), **sin bloquear** al usuario y **preservando** la validez del PIN original.
- **FR-007**: La migración de PIN es de **una sola vía** para la credencial; un formato desconocido en `pinHash` MUST tratarse como **fallo cerrado** (exigir reconfiguración de PIN), nunca como "desbloqueado". Los datos financieros MUST permanecer intactos ante rollback.
- **FR-008**: La UI del lock (número de puntos y auto-envío) MUST derivar la longitud del PIN de la credencial (campo `len`), **no** de la longitud de la cadena almacenada.
- **FR-009**: En Android MUST activarse `FLAG_SECURE` a nivel de ventana de forma **global** (toda la app), fijándolo nativamente al crear la actividad, de modo que cubra el arranque, el splash y todas las pantallas.
- **FR-010**: Con `FLAG_SECURE` activo, las capturas de pantalla y la miniatura de recents MUST quedar bloqueadas/ocultas. En iOS se documenta la limitación y se aplica capa de privacidad sobre el snapshot al pasar a segundo plano (nota; objetivo Android).
- **FR-011**: El conteo de fallos y la hora de fin de lockout MUST **persistir** en `AppSettings` (campos aditivos) y sobrevivir al reinicio del proceso y del dispositivo.
- **FR-012**: Tras **N fallos consecutivos**, el desbloqueo MUST imponer un **backoff creciente** (p. ej. 30 s, 1 min, 5 min, 15 min, tope 30 min). Un desbloqueo exitoso MUST reiniciar el contador y limpiar el lockout.
- **FR-013**: Al mostrar `/lock` MUST evaluarse el lockout persistido; si está vigente, la entrada MUST deshabilitarse y mostrarse la cuenta atrás calculada desde la **hora absoluta** de fin (no un temporizador relativo que se reinicia).
- **FR-014**: La **exportación** de backup MUST omitir todo material del PIN (ni claro ni credencial). La **restauración** MUST tratar el PIN como local al dispositivo (no importarlo), incluyendo ignorar un `pinHash` en claro de backups antiguos.
- **FR-015**: Deshabilitar el PIN y "borrar todos los datos" MUST limpiar la credencial, el contador de fallos y el lockout.
- **FR-016**: Todo MUST funcionar **offline**; sin red, sin telemetría (Art. I/II).
- **FR-017**: El cambio MUST NOT introducir aritmética monetaria ni `double`/float (Art. V es N/A aquí; se deja constancia).
- **FR-018**: El número de iteraciones MUST almacenarse en la credencial para permitir subirlo en el futuro sin invalidar hashes previos; tras un desbloqueo exitoso, si `iter` almacenado < objetivo actual, SHOULD re-hashearse de forma oportunista.

### Key Entities

- **Credencial de PIN v2** (`AppSettings.pinHash` como String): formato `pbkdf2-sha256$v1$<iter>$<saltB64>$<dkB64>$<kid>$<len>`. No contiene el PIN.
- **Configuración de seguridad** (`AppSettings`, campos aditivos): `pinFailedAttempts` (int, nullable→0), `pinLockoutUntil` (DateTime?), `pinHash` (reinterpretado como credencial v2).
- **Pimienta**: secreto de 32 bytes en `flutter_secure_storage` (clave versionada por `kid`); nunca en Isar/backup.
- **Estado de lockout**: par (contador de fallos, hora de fin) persistido; política de backoff N→duración.
- **Snapshot de backup** (settings): mapa de settings **sin** clave `pinHash`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: **0** apariciones de PIN en claro (patrón `^\d{4,6}$`) en `AppSettings.pinHash` tras configurar/usar el PIN, y **0** en el JSON de backup (suite automatizada).
- **SC-002**: El **100%** de los casos de verificación (correcto→desbloquea; incorrecto→no desbloquea) pasan en la suite; comparación en tiempo constante.
- **SC-003**: El **100%** de los registros con PIN legado migran a v2 en el primer arranque y el PIN original sigue verificando; migración **idempotente** (segunda ejecución = no-op); **0** usuarios bloqueados.
- **SC-004**: `FLAG_SECURE` activo verificado en dispositivo: captura = negra; miniatura de recents = oculta (paso de verificación documentado).
- **SC-005**: Tras **N** fallos, el desbloqueo queda bloqueado durante el backoff; el lockout **persiste** tras matar/reabrir el proceso (test). Reinicio del contador tras un acierto.
- **SC-006**: El backup exportado **no** contiene material del PIN; restaurar un backup deja el PIN sin configurar (reconfiguración requerida) y **no** reimporta un PIN en claro legado.
- **SC-007**: **0 regresiones**: las suites existentes (lock, backup, settings, migraciones; base ≈224 tests) permanecen verdes; `flutter analyze` = 0; `dart format` sin diffs.

## Assumptions

- Objetivo primario **Android** (APK vía Obtainium). iOS es nota secundaria.
- `flutter_secure_storage ^9.2.2` y `local_auth ^2.3.0` ya están declarados en `pubspec.yaml`; se añadirá un paquete de criptografía ligero (p. ej. `crypto`) para HMAC/SHA-256 y se implementará PBKDF2 sobre él (ver `plan.md`).
- El PIN es de 4–6 dígitos (`pin_setup.dart` `maxLength: 6`, mínimo 4). Su baja entropía es una **limitación inherente**; el endurecimiento eleva el costo de ataque pero no lo elimina en escenarios de compromiso total del dispositivo (ver `threat-model.md`).
- El bloqueo del PIN es una **barrera de UI**, no cifrado; el cifrado en reposo de Isar está **fuera de alcance** (spec aparte).
- La migración de datos existente usa `MigrationRunner`/`AppSettings.dbSchemaVersion` (patrón ya usado por `LotsMigration`).

## Out of Scope

- **Cifrado en reposo de Isar** (SQLCipher / gestión de claves) → **spec aparte** (excluido explícitamente por el backlog).
- Activar/mostrar la **UI de biometría** (`biometricEnabled` sigue inerte; su activación es cambio de UX aparte).
- Aumentar la **longitud mínima** del PIN o políticas de complejidad (solo se documenta la limitación de entropía).
- Bloqueo de **capturas en iOS** a nivel de SO (no existe equivalente; solo capa de privacidad sobre snapshot, como nota).
- Módulos de `FLAG_SECURE` **por pantalla** con toggle de usuario (v1 = global ON).
- Detección de **root**, anti-tamper, attestation de hardware, borrado remoto, anti-manipulación de reloj robusta.
- Cambios en **keystore de firma, CI, Obtainium o pipeline de release**.

## Clarifications

Decisiones cerradas en esta spec y en ADR-011: (a) algoritmo **PBKDF2-HMAC-SHA256** con sal aleatoria + **pimienta en keystore** (defensa en profundidad), formato versionado; (b) migración **al inicio + re-hash de respaldo**, idempotente, con fallback legado; (c) `FLAG_SECURE` **global** fijado nativamente; (d) lockout **persistente con backoff escalado**. Sin `[NEEDS CLARIFICATION]`.
