# Threat Model — Endurecer PIN/seguridad (Noova Finance)

**Feature**: `011-pin-security-harden`
**Documentos relacionados**: `spec.md`, `plan.md`, `adr/ADR-011-endurecer-pin-y-screenshots.md`
**Metodología**: STRIDE + análisis de superficies/activos y registro de riesgos residuales aceptados.
**Fecha**: 2026-12-05 · **Estado**: Draft (T1, sin código)

---

## 1. Alcance

Este threat model cubre la **autenticación por PIN**, el **almacenamiento del PIN**, la **privacidad de
pantalla** (capturas/miniatura) y el **rate‑limit del desbloqueo**. Es un análisis **defensivo** de una app
**offline‑first** de finanzas personales en **Android** (objetivo primario; iOS como nota).

**Dentro de alcance:**
- PIN en reposo (Isar) y en backup `.noova`.
- Verificación del PIN en `/lock`.
- Migración del PIN legado en claro.
- `FLAG_SECURE` (capturas y miniatura de recents).
- Lockout tras N fallos.

**Fuera de alcance (documentado; ver §7):**
- **Cifrado en reposo de Isar** (SQLCipher / gestión de claves) → spec aparte.
- Root/jailbreak, malware con privilegios, atacante con acceso físico + instrumentación de depuración.
- Firma de la APK, cadena de suministro, CI/CD, Obtainium (DevOps).
- Biometría (su activación/UI; hoy inerte).
- Robo/borrado remoto, anti‑tamper de reloj robusto, attestation de hardware.

---

## 2. Activos

| Activo | Sensibilidad | Dónde vive |
|--------|--------------|------------|
| PIN (secreto de autenticación) | Alta | Entrada del usuario; **nunca** debe persistir en claro |
| Datos financieros (transacciones, saldos, inversiones) | Alta | Isar local (`noova_finance`) |
| Credencial de PIN v2 (sal+hash) | Media | `AppSettings.pinHash` (Isar) |
| Pimienta (pepper) | Alta | `flutter_secure_storage` (Android Keystore) |
| Contador de fallos / hora de lockout | Baja | `AppSettings` (Isar) |
| Backups `.noova` (JSON) | Alta | Almacenamiento del usuario / compartido |
| Contenido de pantalla (screens) | Alta | Render de UI / captura / recents |

---

## 3. Límites de confianza (trust boundaries)

1. **Usuario ↔ app**: el usuario introduce el PIN; la app no debe filtrar el secreto ni los datos.
2. **App ↔ almacenamiento local (Isar)**: persistencia en claro de datos; el PIN no debe estar en claro aquí.
3. **App ↔ almacén seguro (Keystore)**: la pimienta vive aquí, protegida por hardware en la mayoría de equipos; **fuera** de la DB y del backup.
4. **App ↔ archivo de backup**: el `.noova` puede salir del dispositivo (compartir); **no** debe contener el PIN.
5. **App ↔ SO/capturas**: el marco de ventanas del SO puede capturar la pantalla o la miniatura de recents.
6. **Límite del dispositivo**: todo lo que cruza a "atacante con el archivo/dispositivo" (ver §4).

El caso declarado en el backlog (**"si se filtra la DB/backup"**) cruza **sólo** los límites 2 y 4 — el atacante **no** posee el límite 3 (keystore). Esa asimetría es la base de la defensa (pimienta).

---

## 4. Adversarios y capacidades

| # | Adversario | Capacidad | Objetivo | ¿Posee dispositivo/keystore? |
|---|------------|-----------|----------|------------------------------|
| A1 | **Fuga de archivo** (el del backlog) | Tiene copia de la DB Isar y/o un `.noova` | Recuperar PIN / leer finanzas | **No** (solo bytes) |
| A2 | **Curioso físico casual** (hand‑off del teléfono desbloqueado o en segundo plano) | Sostiene el dispositivo, abre recents, intenta capturas | Ver datos / adivinar PIN | Sí (UI), pero sin herramientas forenses |
| A3 | **Brute‑force interactivo** en el lock | Teclea PINs repetidamente; puede matar/reabrir la app | Entrar | Sí (UI) |
| A4 | **Forense con el dispositivo + keystore** (root, extracción) | Extrae memoria, DB, keystore | PIN y datos | **Sí (completo)** |
| A5 | **Atacante de plataforma** (capturas del SO, grabación) | Captura screenshots/recents | Ver contenido | Parcial (SO) |

El diseño neutraliza A1 (pimienta fuera del archivo), frena A2/A5 (`FLAG_SECURE`), frena A3 (lockout persistente). **A4 queda como residual** (requiere cifrado en reposo + hardware) y A5‑iOS queda parcial.

---

## 5. Análisis STRIDE

### 5.1 Spoofing (suplantación de identidad)

| ID | Vector | Mitigación | FR | Estado |
|----|--------|------------|----|--------|
| S1 | Adivinar/entrar sin el PIN correcto | Verificación por KDF con sal; sin PIN no hay derivado que coincida | FR‑001/002 | **Mitigado** (la entropía del PIN limita, ver R‑3) |
| S2 | Saltarse el lock por otra ruta | Guarda de router existente (ADR‑009) exige `/lock` si `pinRequired && !unlocked` (no se toca) | — | Cubierto (heredado) |
| S3 | Biometría como bypass | `local_auth` es un factor aparte con límites del SO; hoy inerte | — | Fuerza de A4/A5; documentado |

### 5.2 Tampering (manipulación)

| ID | Vector | Mitigación | FR | Estado |
|----|--------|------------|----|--------|
| T1 | Editar `pinHash` en la DB para poner un PIN conocido | Quien **escribe** la DB ya posee los datos (offline, sin cifrado); el lock es barrera de UI, no de integridad de datos | — | **Residual** (cifrado en reposo = spec aparte) |
| T2 | Editar contador/lockout en la DB para saltarlo | Igual que T1: requiere escritura en la DB. Un atacante físico casual (A2/A3) no edita la DB | FR‑011/012 | Mitigado para A2/A3; residual para A4 |
| T3 | Downgrade a build pre‑011 para usar el PIN viejo/comparación en claro | Migración de PIN de una sola vía; build vieja no entiende v2 (PIN deja de verificar); datos a salvo; formato desconocido ⇒ fallo cerrado | FR‑007 | Cubierto (no degrada a desbloqueo) |
| T4 | Manipular el reloj para saltar el lockout | Hora de pared; anti‑tamper robusto fuera de alcance | FR‑013 | **Residual** (ver R‑5) |

### 5.3 Repudiation (repudio)

| ID | Vector | Mitigación | Estado |
|----|--------|------------|--------|
| N1 | Negar acciones | N/A en esta capa (app personal, sin auditoría multiusuario) | — |

### 5.4 Information Disclosure (divulgación de información) — *vector principal del cambio*

| ID | Vector | Mitigación | FR | Estado |
|----|--------|------------|----|--------|
| **I1** | **Leer el PIN en claro de la DB Isar o de un backup `.noova`** (caso del backlog) | (a) PIN **solo** como credencial KDF+sal; (b) **pimienta en keystore fuera del backup** ⇒ filtrar el archivo no permite verificar PINs; (c) backup **omite** el PIN | FR‑001/003/004/014 | **Cubierto** |
| **I2** | **Captura de pantalla** con datos financieros | `FLAG_SECURE` global nativo | FR‑009/010 | **Cubierto** (Android) |
| **I3** | **Miniatura del app‑switcher (recents)** con últimos datos | `FLAG_SECURE` global oculta la miniatura | FR‑009/010 | **Cubierto** (Android) |
| I4 | Info por temporización en la comparación | Comparación en **tiempo constante** | FR‑002 | Mitigado |
| I5 | PIN/datos en memoria tras desbloqueo; Isar sin cifrar | Barrera de UI, no cifrado; el proceso conserva datos por diseño offline | — | **Residual** (R‑1; cifrado = spec aparte) |
| I6 | Snapshot de iOS al ir a segundo plano | Capa de privacidad (blur) al `applicationWillResignActive`; captura manual no bloqueable | FR‑010 | Mitigado parcial (nota iOS; R‑6) |

### 5.5 Denial of Service / brute‑force

| ID | Vector | Mitigación | FR | Estado |
|----|--------|------------|----|--------|
| D1 | **Brute‑force interactivo** tecleando PINs (A3) | Lockout **persistente** N=5 + backoff escalado hasta 30 min; sobrevive reinicio | FR‑011/012/013 | **Mitigado** |
| D2 | Evadir el lockout matando/reabriendo la app (defecto actual) | Estado **persistido** en `AppSettings` (hora absoluta de fin) | FR‑011 | **Cubierto** |
| D3 | Brute‑force **offline** con la DB filtrada (A1) | Pimienta en keystore ausente ⇒ no se pueden verificar candidatos sin extraer el keystore; KDF lento si la pimienta estuviera ausente (`kid=none`) | FR‑003/004 | **Cubierto** para A1; residual si keystore comprometido (A4) |
| D4 | Bloqueo permanente por doble fallo/migración | Migración no bloqueante + fallback legado; lockout con fin temporal; un acierto resetea | FR‑006 | Mitigado |
| D5 | KDF lento causa ANR / DoS de UI | KDF off‑isolate; iteraciones ajustadas a ≈250–300 ms | FR‑005 | Mitigado |
| D6 | Backoff por reloj adelantado | Ver T4 | — | **Residual** (R‑5) |

### 5.6 Elevation of Privilege (elevación de privilegios)

| ID | Vector | Mitigación | FR | Estado |
|----|--------|------------|----|--------|
| E1 | Saltarse `/lock` por deep‑link/back‑stack | Guarda de router existente (`go('/lock')`, sin contenido debajo) — heredada de ADR‑009 | — | Cubierto |
| E2 | Rollback para recuperar comparación en claro | Ver T3 | FR‑007 | Cubierto |
| E3 | Formato desconocido en `pinHash` interpretado como "desbloqueado" | **Fallo cerrado**: formato no reconocido ⇒ exigir reconfigurar PIN | FR‑007 | Cubierto |
| E4 | Root/hook para saltar la verificación | Requiere compromiso total del dispositivo (A4) | — | **Residual** (R‑1) |

---

## 6. Análisis por componente

### 6.1 Almacenamiento del PIN (Isar `AppSettings.pinHash`)
- **Antes**: PIN en claro (`"1234"`). Una copia de la DB o del backup lo entrega directamente (I1).
- **Después**: credencial `pbkdf2-sha256$v1$<iter>$<salt>$<dk>$<kid>$<len>`. La sal impide tablas precomputadas; la pimienta (keystore) impide verificar offline con solo el archivo; `<len>` filtra la longitud (aceptado: bajo valor, necesario para la UI sin exponer el PIN).
- **Residual**: con el **keystore** comprometido (A4), un PIN de 4–6 dígitos es brute‑forceable offline con costo acotado (R‑3). Se mitiga parcialmente con KDF lento e iteraciones crecientes.

### 6.2 Verificación en `/lock`
- Derivación off‑isolate; comparación en tiempo constante (I4). Un PIN incorrecto cuenta como fallo → lockout (D1). Un acierto resetea.
- **Compatibilidad legado**: si la migración no pudo correr, se verifica contra el valor legado **sólo** para no bloquear, y se re‑hashea tras el acierto. Ventana transitoria: el valor legado permanece en claro hasta ese login — **solo** si el almacén seguro falló; se documenta (R‑4). En el camino normal, el arranque ya lo migró.

### 6.3 Capturas de pantalla y miniatura (recents)
- `FLAG_SECURE` global fijado en `MainActivity.onCreate` (antes de que Dart arranque): cubre splash, primer frame y todas las rutas. `adb screencap` → negro; recents → miniatura oculta (I2/I3).
- **iOS**: no hay bloqueo de captura manual; se aplica blur de snapshot al pasar a segundo plano (I6, R‑6). Fuera del build objetivo.

### 6.4 Lockout
- Estado persistido (contador + `lockoutUntil` absoluto). Sobrevive reinicio de app y de dispositivo (D1/D2). Cuenta atrás desde hora absoluta (no timer relativo reiniciable).
- **Residual**: manipulación de reloj (T4/D6) y edición de la DB por atacante con escritura (T2). Ambos requieren capacidades de A4.

### 6.5 Backup y migración
- **Export**: sin `pinHash` (I1). **Restore**: ignora `pinHash` (incluido **PIN en claro** de backups pre‑011) ⇒ no re‑expone ni reimporta secretos.
- **Migración**: legado→v2 al inicio, idempotente, no bloqueante; fallo ⇒ deja legado y reintenta (D4). Rollback: datos a salvo, PIN a reconfigurar (T3/E2).

---

## 7. Riesgos residuales aceptados

| ID | Riesgo residual | Por qué se acepta en v1 | Camino de cierre |
|----|-----------------|-------------------------|------------------|
| **R‑1** | Datos/PIN vivos en memoria e Isar **sin cifrar**; atacante forense (A4) puede leerlos | Cifrado en reposo (SQLCipher/gestión de claves) está **fuera de alcance** por el backlog; es una feature mayor aparte | SPEC de cifrado en reposo |
| **R‑2** | Atacante con **escritura** en la DB puede alterar credencial/lockout | Si escribe la DB ya posee los datos; el lock es barrera de UI, no integridad | Cifrado en reposo + integridad |
| **R‑3** | **Baja entropía** del PIN (4–6 dígitos) permite brute‑force offline si se compromete el keystore | Ninguna KDF arregla la entropía; la pimienta‑keystore cubre el caso declarado (A1) | Subir longitud mínima / política de complejidad (cambio de UX) |
| **R‑4** | Ventana transitoria con PIN legado en claro **solo si** el almacén seguro falla y la migración no puede hashear | Evita bloquear al usuario (peor resultado); se reintenta en cada arranque/login | Reintento + alerta; almacén seguro casi siempre disponible |
| **R‑5** | Manipulación de reloj puede acortar el lockout | Anti‑tamper robusto offline es complejo; requiere capacidades de A4 | Reloj monotónico + sellado de tiempo |
| **R‑6** | iOS: captura manual de pantalla no bloqueable | El SO no ofrece equivalente a `FLAG_SECURE`; solo snapshot blur | Fuera del objetivo Android; nota |
| **R‑7** | Pimienta perdida (reset de keystore) ⇒ PIN no verificable | Se falla cerrado y se pide reconfigurar PIN; datos intactos | Aceptado (comportamiento correcto) |

---

## 8. Supuestos

- El atacante del enunciado (**A1**) tiene la DB/backup pero **no** el keystore → neutralizado por la pimienta.
- `flutter_secure_storage` se respalda en el Android Keystore (hardware‑backed en la mayoría de equipos). Su fortaleza depende del dispositivo.
- El objetivo es Android; iOS es nota. La app es mono‑usuario y offline.
- El lock es una **barrera de UI**; los datos no se cifran en v1 (R‑1).

## 9. Verificación del modelo (qué prueba cubre qué)

| Amenaza | Prueba / verificación |
|---------|-----------------------|
| I1 (PIN en claro) | `pin_hasher_test` (formato v2, sal, sin claro) + `backup_service_test` (export sin PIN) + `pin_security_migration_test` |
| I2/I3 (capturas/recents) | Verificación de dispositivo §7 del `plan.md` (screencap negro, recents oculto) |
| I4 (temporización) | Revisión de `constantTimeEquals` + unit borde |
| I5 (memoria/Isar sin cifrar) | **Residual** documentado (R‑1); no hay test que lo cierre en v1 |
| D1/D2 (brute‑force/lockout evadible) | `pin_lockout_test` (N, backoff, persistencia tras re‑instanciar) |
| D3 (offline con DB filtrada) | `pin_hasher_test` (sin pimienta `kid≠none` ⇒ falla cerrada; con pimienta correcta verifica) |
| T3/E2/E3 (rollback/formato desconocido) | `pin_security_migration_test` (formato desconocido ⇒ no desbloquea) |
| D4 (no bloquear usuarios) | `pin_security_migration_test` (fallback legado mantiene validez) |

---

## 10. Conclusión

El cambio **cierra el vector declarado** (I1: PIN en claro en DB/backup) mediante hash+sal+pimienta‑keystore y un backup sin PIN; **cierra** capturas/miniatura en Android (I2/I3) con `FLAG_SECURE` global; y **frena** el brute‑force interactivo (D1/D2) con lockout persistente. Los residuales R‑1/R‑2/R‑3/R‑5 (cifrado en reposo, integridad de DB, entropía del PIN, reloj) se **aceptan y documentan** como fuera de alcance v1, con su camino de cierre. No se marca `[NEEDS CLARIFICATION]`: las decisiones están cerradas en ADR‑011.
