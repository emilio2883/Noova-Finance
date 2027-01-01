# Changelog

Todos los cambios notables de Noova Finance se documentan en este archivo.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/)
y el proyecto adhiere a [Versionado Semántico](https://semver.org/lang/es/).

## [2.3.0] - 2026-01-01

### Deuda técnica + actualización de dependencias (specs 057–062)
- Cobertura en CI (`--coverage` + artifact) y plan en `docs/tech-debt-plan.md`.
- Refactors de archivos "god": `UpcomingPaymentsCard` extraído de `dashboard_screen` (833→617) y `MovementsSection` de `quincenal_screen` (1251→905).
- Fixes de tests: `loansDebtProvider` aislado (Isar sin HTTP mockeado); `quincenal_selection_test` ya no depende de la fecha.

### Majors actualizados
- `permission_handler` 11→13 · `fl_chart` 0.69→1.3 · `go_router` 14→18.
- `flutter_local_notifications` 17→23 + `timezone` 0.11 (API con parámetros nombrados).
- Clúster XLSX: `syncfusion_flutter_xlsio` 29→36, `archive` 3→4, `xml` 6→7; se elimina `excel` (fixture de test pasa a syncfusion).
- `flutter_secure_storage` 9→**10** (ruta segura con `migrateOnAlgorithmChange`+`migrateWithBackup`; **v11 se hará en un release posterior** para no perder el pepper del PIN), `share_plus` 10→13, `file_picker` 8→13.
- Eliminadas dependencias sin uso: `printing`, `excel`.

## [2.2.2] - 2026-12-26

### Editor de recurrentes: temblor al tocar Gasto/Ingreso (spec 058)
- **Causa real:** al cambiar de tipo (Gasto ↔ Ingreso) el selector de categoría recargaba y mostraba una **barra de progreso de 2 px** y luego el campo completo (~56 px); ese salto de altura hacía que toda la tarjeta "saltara" (temblor).
- **Fix:** mientras recarga, el selector muestra un **esqueleto del campo con la misma altura** (sin barra que colapse). Además el *bottom sheet* del editor ahora tiene **altura fija** (el contenido hace scroll dentro) en todos los puntos de apertura (Recurrentes, Suscripciones, detalle de movimiento, voz).

## [2.2.1] - 2026-12-26

### Editor de recurrentes: se elimina el "temblor" (spec 056)
- Al tocar botones/opciones del editor de reglas el contenido temblaba. Causa: el `AmountInput` **auto-enfocaba** al abrir (abría teclado y reajustaba el sheet por `viewInsets`), y el selector de categoría podía re-disparar el auto‑select en cada rebuild.
- Ahora el monto **no roba el foco** dentro del sheet (`AmountInput(autoFocus:false)`) y el auto-select del selector de categoría se ejecuta **una sola vez** (se resetea al cambiar de tipo).

## [2.2.0] - 2026-12-26

### Quincenal correcto + respaldo cifrado + arranque/Play (spec 055)
- **Quincenal ahora son dos movimientos al mes (día 1 y día 16).** Antes generaba uno solo (en el día elegido). La lógica de ocurrencias se centralizó (`recurring_occurrences.dart`) y la comparten generador, lista de recurrentes y mapa de calor. En el editor, "Quincenal" muestra "Día 1 y 16 de cada mes".
- **Respaldo cifrado con contraseña:** los `.noova` se cifran con **AES‑GCM + PBKDF2**; al restaurar se pide la contraseña. Los respaldos antiguos en texto plano siguen siendo compatibles.
- **Arranque robusto:** si falla abrir la base o una migración, se muestra una pantalla de error con instrucciones (ya no crash/pantalla en blanco).
- **Play Store:** se declaran permisos `CAMERA` (escáner QR) y `POST_NOTIFICATIONS` (Android 13+); se añade `docs/play-store-readiness.md` (Data safety y justificación de permisos).

## [2.1.31] - 2026-12-26

### Selector "Día del mes" (spec 054)
- Nuevo selector reutilizable **"Día del mes"** para elegir el día de recurrencia/pago:
  - **Atajos**: Día 1 (inicio), Día 15, Último día.
  - **Vista previa**: "Próximo pago: <fecha>" calculado en vivo.
  - **Aviso** en 29–31: "En meses sin ese día se usa el último día" (ya es el comportamiento real).
- Aplicado en **Recurrentes** (reglas de gasto/ingreso y suscripciones) y en **Préstamos** (editar préstamo y asistente), **reemplazando el campo de texto libre** del día de pago.
- En frecuencia **quincenal** se elige *Día 1* o *Día 16* como opciones claras.
- La etiqueta pasa de "Día de activación" a **"Día del mes"**.

## [2.1.30] - 2026-12-26

### Recurrentes · categorías de ingreso (spec 053)
- **Corregido:** al definir una regla recurrente y cambiar el tipo a *Ingreso*, el selector de categoría **seguía mostrando solo categorías de gasto**. El `CategorySelector` cacheaba la carga y no recargaba al cambiar de tipo.
- Ahora recarga al cambiar **Gasto ↔ Ingreso** y muestra las **categorías/subcategorías del tipo elegido** (ingreso o gasto).
- En suscripciones, el selector y la creación de categoría también usan el tipo actual.

## [2.1.29] - 2026-12-26

### Crear Meta (teclado) + categorías de préstamos (spec 052)
- **Crear/editar Meta:** el diálogo ahora es *scrollable*; al abrir el teclado, el contenido se desplaza y los botones **quedan dentro de la tarjeta** (ya no flotan fuera).
- **Pago recurrente de préstamo → jerarquía correcta:** al crear el recurrente se asegura una categoría principal **"Prestamo"** y el **préstamo se crea como subcategoría** (ej. `Prestamo → Hipoteca Casa`). Si creas otro préstamo, se reutiliza la categoría y se agrega la nueva subcategoría.
- **Movimientos de pago de préstamo** usan esa subcategoría (antes usaban una categoría suelta "Pago de Préstamo"), por lo que ahora **sí aparecen en "Gastos por Categorías"** y en **Consumo**.
- **Limpieza de duplicados:** al iniciar, una migración idempotente reasigna los movimientos antiguos de "Pago de Préstamo" a la subcategoría del préstamo y oculta la categoría legacy cuando queda vacía.
- **Reportes:** "Gastos por Categorías" y la hoja de Consumo ahora también muestran categorías sueltas (sin grupo), para que ningún gasto quede invisible.

## [2.1.28] - 2026-12-26

### Inicio · filtrar próximos pagos por día (spec 051)
- En la tarjeta **"Próximos pagos"** del inicio, las celdas del calendario (tira de 7 días) ahora son **tocables**: al tocar un día *con pagos* (celda roja) se **filtra** la lista a los pagos de ese día; al tocarlo de nuevo —o pulsar **"Ver todo"**— se muestra la lista completa.
- Cada celda muestra el número de día; el día seleccionado se resalta con borde. Los días sin pagos no son tocables.
- El filtro aplica solo dentro del **período de 7 días** de la tira; sin selección se ve *todo*.

## [2.1.27] - 2026-12-26

### Préstamos · pago recurrente + mapa de calor (spec 050)
- **Pago recurrente de préstamo simplificado:** el diálogo ya **no muestra todas las categorías**. Ahora eliges el *préstamo* (solo los préstamos creados) y la *fecha del próximo pago*; la categoría de gasto se asigna sola (busca "Préstamo/Deuda/Cuota").
- **Fecha de próximo pago:** nuevo selector de fecha (editable) al crear el recurrente; luego puedes cambiarla desde *Recurrentes* (editor), conservando el vínculo con el préstamo.
- **Sincronización con el mapa de calor:** al crear/editar/borrar un recurrente (incluido el del préstamo) se invalida el dashboard, así el *"Próximos pagos"* del inicio se actualiza.
- **Ventana ampliada a 30 días:** el mapa de calor de próximos pagos pasa de 7 → *30 días* (etiqueta actualizada ES/EN) para que las cuotas **mensuales** de préstamos y sus cambios de fecha sí aparezcan.

## [2.1.26] - 2026-12-26

### Mi Retiro — paquetes por país LATAM (spec 049)
- **Catálogo por país (data-driven):** los productos recomendados llevan ahora un país (`pais`). Se siembran *Panamá + Colombia + México + genérico LATAM*. Añadir un país = añadir su *pack* de datos, sin tocar la lógica.
  - 🇨🇴 CO: Pensión Voluntaria, CDT, FIC conservador/balanceado, Cuenta de ahorro, ETF (supervisor Superfinanciera).
  - 🇲🇽 MX: PPR, AFORE, CETES, Fondo de deuda, Fondo balanceado, Cuenta de ahorro (supervisores CONSAR/CNBV/Banxico).
  - 🇵🇦 PA: el catálogo existente (PJP, renta vitalicia, fondos, depósito, ETF).
  - *Genérico* para otros países (instrumentos neutrales, regulador local) — no muestra productos de Panamá a usuarios de otros países.
- **Filtrado por moneda del usuario:** `retirementProductsProvider` muestra solo el pack del país según `defaultCurrency` (PAB/USD→PA, MXN→MX, COP→CO, resto→genérico). Ej. un usuario en COP ve el catálogo colombiano; en MXN, el mexicano.
- El *motor de cálculo* y el perfil no cambian (siguen exactos, sin float).
- **Nota:** cifras *indicativas*, no asesoría; validar datos fiscales/regulatorios por país antes de publicar.

## [2.1.25] - 2026-12-26

### Onboarding con moneda (spec 048)
- **El onboarding pide la moneda** en el último paso, con *preselección por país del dispositivo* (mapa LATAM → divisa; fallback USD). Ej.: país PA→PAB, MX→MXN, CO→COP, AR→ARS, CL→CLP, PE→PEN, BR→BRL, etc.
- La elección se guarda en `AppSettings.defaultCurrency`, se aplica al instante (`MoneyFormat.configure`) y queda para siempre (cambiable luego en Ajustes → Idioma → Moneda).
- No cambia el número de páginas del onboarding (se integra al paso de perfil), así que no altera la navegación ni los dots.

## [2.1.24] - 2026-12-26

### Multi-moneda para LATAM — Opción A (spec 047)
- **Moneda por usuario:** nuevo selector *Ajustes → Moneda* con ~17 divisas LATAM (USD, PAB, MXN, COP, ARS, CLP, PEN, BRL, DOP, GTQ, CRC, PYG, UYU, BOB, HNL, NIO, EUR). Se guarda en `AppSettings.defaultCurrency`.
- **Formato por moneda:** `MoneyFormat` ahora respeta *símbolo* y *decimales* por divisa (CLP/COP/PYG sin centavos), todo *exacto* (Decimal, sin float; regla Art. V). El monto se muestra igual en toda la app (dashboard, listas, hero).
- **Sin conversión:** solo cambia la presentación (símbolo + decimales); no altera los valores guardados. La moneda por usuario es la base para lanzar en toda LATAM.

## [2.1.23] - 2026-12-26

### Captura multi-fuente — "Aprender fuente" (spec 046b)
- **Aprender cualquier banco/billetera:** nueva pantalla *Ajustes → Captura de pagos → Fuentes*. El botón *"Aprender (60 s)"* abre una ventana nativa en la que se capturan notificaciones de *cualquier* app; haces un pago de prueba en tu banco y luego *guardas* esa fuente.
- **Fuentes personalizadas persistentes:** las fuentes que agregas se guardan en el dispositivo y se suman a la lista que escucha el listener (catálogo + tus fuentes).
- **Gestión:** ver/eliminar tus fuentes y ver las incluidas de fábrica.
- Con esto, cubrir *cualquier* app de LATAM no requiere esperar un release: el usuario la "enseña" una vez.

## [2.1.22] - 2026-12-26

### Captura multi-fuente LATAM (spec 046 — Fase 0)
- **Lista de apps configurable:** el listener ya no escucha solo Google Wallet; toma una *lista de paquetes* (semilla LATAM: Yappy, Banco General, Nequi, Daviplata, Mercado Pago, Ualá) y pasa el `packageName` al bridge.
- **Parser genérico + ingreso/gasto:** detecta el *tipo* (ingreso vs gasto) por palabras ("Recibiste/Abono/Te transfirió…" vs "Pagaste/Compra…") y soporta monedas LATAM (`B/.`, `R$`, `S/`, `$`). Al aprobar se registra con el tipo correcto.
- **UI:** la captura muestra la *fuente* (Yappy, banco, etc.) y un badge *Ingreso/Gasto*; el selector de categoría usa el tipo detectado.
- Base *country-agnostic*: sumar un banco/billetera = agregar su paquete al catálogo (o con el futuro "aprender fuente").

## [2.1.21] - 2026-12-25

### Wallet — capturas que dejaban de aparecer (spec 045)
- **Fix raíz:** el dedup de capturas era **permanente por contenido** (nativo guardaba `título|texto` en `seen` sin caducidad; en Dart se descartaba por `contentHash` monto+comercio contra *toda* transacción aprobada). Resultado: **un pago nuevo con el mismo monto+comercio que uno anterior nunca aparecía**, y el `seen` sobrevivía a las actualizaciones del APK → parecía que la captura "no funcionaba".
- **Ahora el dedup es acotado en el tiempo (30 min):** se siguen suprimiendo los *re-posts* de Wallet (mismo pago re-publicado al llegar otro), pero un pago legítimamente repetido en otra fecha **sí se captura**. Cambios en `WalletNotificationListener.kt` (TTL) y `NotificationCaptureService` (`drain`/`approve` con ventana).
- **Recordatorio operativo:** si el ícono de captura no aparece, revisar en *Ajustes → Captura de pagos* que el interruptor esté **ON** y *Acceso a notificaciones* **concedido** (las actualizaciones por Obtainium a veces revocan el acceso; se re-concede con un toque).

## [2.1.20] - 2026-12-20

### Capturas, barra inferior y privacidad (spec 044)
- **Regla por comercio (auto-categorización):** al asignar manualmente la categoría de una captura, se guarda/actualiza una **regla comercio → categoría**; las próximas compras de ese comercio se auto-sugieren (visible en "Reglas"). Ya existía el motor de reglas+historial; ahora aprende de tus asignaciones.
- **Barra inferior que tapaba mensajes:** se hace *opt-out* del edge-to-edge forzado de **Android 15** (`values-v35`/`values-night-v35`, `windowOptOutEdgeToEdgeEnforcement=true`), de modo que la barra de gestos/sistema reserve espacio y no cubra contenido ni snackbars.
- **Privacidad (ojo):** botón de ojo para **ocultar/mostrar montos** con `••••••` en **"Disponible para gastar"** (inicio) y en **"Valor del portafolio"** (inversiones).

## [2.1.19] - 2026-12-20

### Google Wallet — duplicados y nombre del comercio (spec 043)
- **Fix raíz de la captura que reaparecía:** el dedup usaba un hash con el *minuto* de la notificación; Wallet re-publica el mismo pago con otro `postTime` (y a veces sin la línea de tarjeta), así que el hash cambiaba y la captura ya aprobada volvía. Ahora se deduplica por **contenido estable** (monto + comercio), sin minuto ni tarjeta, contra pendientes y transacciones aprobadas. El listener nativo también deduplica por contenido (título+texto).
- **Nombre del comercio:** el parser extrae el comercio en más formatos reales ("at/en/to/para <comercio>", título = nombre de tienda, recorta "· ••1234"/"with Visa"), para que la captura llegue con el nombre pre-cargado además del monto.

## [2.1.18] - 2026-12-20

### Registro de gasto — temblor al escribir descripción (spec 042)
- **Fix: la pantalla ya no "tiembla" al escribir/borrar en la descripción.** El selector de categoría recalculaba su carga en *cada* rebuild; al tipear la descripción (que hacía `setState` por carácter) el selector mostraba su barra de carga por un frame y volvía → parpadeo/reflow. Ahora el selector **cachea** su carga (stateful) y la descripción ya **no** reconstruye por tecla. Aplica a *todas* las pantallas con selector de categoría (registrar gasto, editar movimiento, capturas de Wallet, recurrente).

## [2.1.17] - 2026-12-20

### Onboarding (spec 041)
- **Saltar** discreto (arriba a la izquierda) para entrar rápido sin fricción.
- **Tarjetas de funciones interactivas** (se tocan para expandir su descripción) y recortadas a **6 beneficios clave** (menos "texto innecesario").
- **Puntos animados** (el activo se alarga) y **animación de entrada** (fade + slide) por paso.
- **Confirmación visual inmediata** al elegir *Importar* o *Empezar de cero* (check + haptic).
- Micro-haptic al continuar/finalizar.

## [2.1.16] - 2026-12-20

### Diseño — detalles "premium" (spec 040)
- **Sombras**: unificadas a las tintadas navy (`AppShadows`); se quitaron las sombras de negro puro.
- **Radios anidados**: helper `inner = outer − padding` y aplicado (esquinas concéntricas en cajas dentro de cards).
- **Color**: reemplazados los grises/azul/negro puros que quedaban por tokens de marca.
- **Íconos**: quitados glifos sueltos "✓" de mensajes (set único de íconos).
- **Números**: montos grandes con **centavos más pequeños** (widget `MoneyText`) en el saldo del inicio.

## [2.1.15] - 2026-12-20

### Arranque / marca
- Splash "circular reveal": animación un poco más lenta (~0.9 s) para que se aprecie mejor. El efecto aplica igual en apertura normal y en el primer arranque con onboarding (es a nivel raíz de la app, sobre todas las rutas).

## [2.1.14] - 2026-12-20

### Arranque / marca
- **Splash de marca con intro animado "circular reveal" (spec 039).** Al abrir, la app se revela desde el centro sobre fondo navy con el logo Nova (handoff sin flash desde el splash nativo). Respeta *"reducir movimiento"* (sin animación cuando está activo) y corre mientras la app arranca, sin añadir carga artificial.

## [2.1.13] - 2026-12-20

### Capturas (Google Wallet)
- La aprobación de una captura de Google Wallet ahora usa el **mismo selector de categorías** que el registro manual: hoja con **búsqueda** instantánea, **favoritas primero + alfabético**, **"Grupo › Subcategoría"**, **Recientes** y **estrella** para marcar favoritas. (Antes era un dropdown plano.)

## [2.1.12] - 2026-12-20

### Registro por voz
- **Ahora entiende montos con decimales.** Antes se quedaba con el entero (ej. "20 con 50" → 20). Detecta: separadores `20,50` / `20.50`, el conector hablado *"20 con 50"* y *"20 dólares con 50 centavos"*, coma decimal de un dígito (*"20,5"*) sin confundir miles (*"1,250"*), y montos en palabras (*"veinte con cincuenta"*).

## [2.1.11] - 2026-12-20

### Préstamos
- **Alta simplificada a una sola pantalla (spec 035).** Se muestra solo lo esencial (tipo, nombre, banco, modo, montos, tasa, cuota); *base anual, convención, FECI, seguro y comisión* pasan a **"Opciones avanzadas"** colapsadas. Fechas con **selector de fecha**, botón **"Calcular cuota"** (anualidad estándar) y **garantía opcional** (solo se guarda si se ingresa un valor, manteniendo el análisis de Venta).
- **Tarjeta global de préstamos:** se quitó *"Equity de garantías"*; ahora muestra **Cuota mensual total**, **% pagado** y **#préstamos activos** (datos derivados de los préstamos, sin depender de garantía).

## [2.1.10] - 2026-12-20

### Categorías
- **Selector de categoría con buscador (spec 034).** Al registrar un gasto la categoría se elige en una hoja con **búsqueda** instantánea (insensible a mayúsculas/acentos, busca también por el grupo), **favoritas primero y luego alfabético**, mostrando "Grupo › Subcategoría", **Recientes** y una **estrella** para marcar/desmarcar favoritas. Pensado para muchas categorías: encontrar y elegir es mucho más rápido.

## [2.1.9] - 2026-12-20

### Capturas / Notificaciones
- **Fix: ya no reaparece una captura aprobada al llegar una notificación nueva.** Google Wallet re-publica/actualiza la notificación anterior; el listener nativo la reencolaba (su id usaba el minuto y la cola se vaciaba al drenar) y, como la captura aprobada se borraba, el deduplicado no la reconocía → volvía a la bandeja. Ahora el listener mantiene un *set de vistos* persistente por `notification.key + contenido` (no se vacía al drenar), y el `drain` de Dart además ignora notificaciones ya aprobadas (transacción con ese `importHash`). Las descartadas quedan como tombstone para deduplicar. Solo deberían aparecer capturas nuevas.

## [2.1.8] - 2026-12-20

### Préstamos
- **Fix: el abono hecho hoy ya baja el saldo actual y el % pagado.** Un abono con fecha de hoy (o entre cuotas) se proyectaba en la *próxima* cuota (futura), por lo que la tarjeta y el "saldo hoy" del detalle no lo reflejaban hasta esa cuota. Ahora el saldo a hoy y el progreso restan los abonos ya efectivos (fecha ≤ hoy) aunque la cuota siguiente sea futura. Las cuotas anteriores siguen intactas y el plan se recalcula igual.

## [2.1.7] - 2026-12-19

### Préstamos
- **Fix: la tarjeta del préstamo refleja el abono.** En préstamos con inicio en "saldo actual", la tarjeta mostraba un saldo congelado (el valor guardado) y no descontaba los abonos a capital, aunque el detalle sí. Ahora el **valor actual** y la **barra de % pagado** descuentan los abonos ya efectivos (con fecha hasta hoy), quedando consistentes con el detalle y la deuda consolidada. Un abono con fecha futura no altera el saldo actual hasta su fecha.

## [2.1.6] - 2026-12-19

### Préstamos
- **Fix: el abono a capital respeta su fecha.** Antes, un abono con fecha posterior se tomaba como el primer pago y eliminaba las cuotas anteriores (p. ej. un abono en marzo borraba enero y febrero). Ahora el cronograma se proyecta normal y el abono se aplica **en su fecha**: las cuotas previas se mantienen intactas, el saldo baja en el mes del abono y de ahí en adelante se recalculan interés y cuotas.

## [2.1.5] - 2026-12-19

### Préstamos
- **Editar y borrar abonos a capital (spec `033-capital-payment-edit-delete`).** El menú `Pago a capital` de cada préstamo ahora abre una hoja para **gestionar** los abonos a capital: verlos, **agregar**, **editar** (monto y fecha) y **eliminar**. El plan, el resumen, las estrategias y el export XLSX se recalculan al instante.

## [2.1.4] - 2026-12-19

### Préstamos
- **Pago a capital desde la tarjeta (spec `032-loan-capital-payments`).** Se agrega `Pago a capital` al menú de cada préstamo con monto y fecha; el abono reduce el saldo, impacta Resumen/Plan/Estrategias y aparece en la nueva columna **Abono a capital** del plan y del XLSX. Se retira la pestaña `Valor` del detalle.

### Consumo
- **Ajustes manuales más rápidos (spec `031-consumo-adjustments`).** El calendario en español muestra `M` para miércoles; Movimientos permite mantener presionado para seleccionar varios registros y borrarlos en lote; el detalle de un salario importado permite editar ISR, Seguro Social y Seguro Educativo, reconciliando sus egresos asociados.

### Inversiones
- **Histórico de valor fuera de Inversiones y formularios unificados (spec `030-investment-cards`).** Se elimina la tarjeta de histórico de la pantalla de Inversiones y se migran los registros de dividendo y venta al patrón de hoja inferior del resto de formularios del módulo, con validación previa al guardado.

### Repositorio
- **Higiene y convenciones (spec `029-repo-hygiene`).** Se elimina `libisar.dll` del control de versiones, se documenta el flujo de ramas/commits/PR/release en `CONTRIBUTING.md`, se alinea `docs/WORKFLOW.md` y se actualiza la versión a `2.1.0` para cortar la serie errónea `v1.1.92`/`v1.1.93` posterior a `v2.0.9`.

### Seguridad
- **Activación biométrica como conveniencia sobre el PIN (spec `012-biometric-activation`, ADR-012).**
  Habilita **activar/desactivar biometría** desde *Ajustes → General → Seguridad* y **desbloquear con
  huella/rostro** en el *lock*, sin cambiar que el **PIN siga siendo la credencial**. Al **activar** se exige
  una **verificación biométrica real** (`local_auth.authenticate`, `biometricOnly:true`); **solo con éxito**
  se persiste `AppSettings.biometricEnabled = true` (campo existente, sin migración). Si el SO cancela/bloquea
  o falla la autenticación, **no** se persiste, se informa al usuario y **no** cuenta como fallo de PIN.
  Dispositivo **sin hardware o sin enrolamiento** ⇒ opción **deshabilitada con explicación** (sin PIN,
  “Configura un PIN primero”). En el lock, con biometría activa aparece un **botón explícito** con **fallback
  seguro a PIN**; con **lockout de PIN vigente** la acción biométrica está **deshabilitada** y **no** salta ni
  reinicia el lockout (fallos biométricos no tocan `pinFailedAttempts`/`pinLockoutUntil`). Se encapsula en un
  seam único `BiometricService` (falla cerrada). Setup nativo Android obligatorio: `MainActivity` →
  `FlutterFragmentActivity` (conserva `FLAG_SECURE`), permiso `USE_BIOMETRIC` y `minSdk = 23`. Nuevas cadenas
  i18n es/en. Offline (Art. I/II), sin `double` (Art. V N/A); sin tocar keystore/CI/Obtainium.
- **Endurecer PIN + privacidad de pantalla + lockout persistente (spec `011-pin-security-harden`, ADR-011, P1).**
  El PIN deja de guardarse en claro: `AppSettings.pinHash` pasa a almacenar una **credencial v2** versionada y
  auto-descriptiva (`pbkdf2-sha256$v1$<iter>$<salt>$<dk>$<kid>$<len>`) derivada con **PBKDF2-HMAC-SHA256**
  (≥210 000 iteraciones, sal aleatoria de 16 B por credencial) y una **pimienta de 32 B en el keystore**
  (`flutter_secure_storage`, fuera de Isar y del backup; falla cerrada si falta). La verificación compara en
  **tiempo constante** y el KDF corre **fuera del hilo de UI** (`Isolate.run`) con estado "verificando". La
  migración legado→v2 es **idempotente y no bloqueante** (`MigrationRunner` v2) con ruta de compatibilidad y
  re-hash tras login. Se activa **`FLAG_SECURE` global** nativo en `MainActivity.onCreate` (bloquea capturas y
  miniatura de recents). El lockout pasa a ser **persistente** (N=5, backoff 30 s…30 min, hora absoluta de fin,
  sobrevive reinicio) con campos aditivos `pinFailedAttempts`/`pinLockoutUntil`. El **backup omite el PIN** y el
  restore lo deja sin configurar (incluido no reimportar un PIN en claro legado). Nuevas cadenas i18n es/en.
  Sin tocar dinero (Art. V N/A), keystore de firma, CI ni Obtainium.

### Añadido
- **Módulo Préstamos: plan de amortización, conciliación con banco y estrategias (spec `013-prestamos`, ADR-013, P1).**
  Nuevo módulo con **motor de amortización de doble modo**: `real` reproduce el estado del banco **al centavo**
  usando el **interés real registrado por pago** (`capital = cuota − interésReal − FECI − seguro − comisión`,
  con el `ajusteInicial` aplicado **solo** en el primer pago real), y `calc` calcula el interés por fórmula
  (**30/360** o **días reales** actual360/365) sobre el saldo. Registra `Loan`, `ConditionSegment` (tramos por
  fecha), `LoanPayment` y `Strategy` como **colecciones Isar aditivas** con dinero/tasas en **`int` bps** y
  aritmética **`Decimal`** (redondeo half-up a 2 decimales **por período**, cierre de la última cuota a saldo
  `0.00`; **cero `double`** en cálculo — Art. V). Guardas de **amortización negativa** (`negAmort`) y **tope de
  1500 períodos**. Migración **V2 → V3 idempotente** (`LoansMigration` + `MigrationRunner`, sin pérdida de
  datos). **UI** con lista (saldo/cuota/% pagado/badge) y detalle en **4 tabs** (Resumen/Plan/Condiciones/
  Estrategias), con **interés editable** por pago real en Plan (recalcula el plan) y **KPI Total Pagado
  acumulado**; **estrategias** (`abonoMensual`, `cuotaPct`, `abonoAnual`, `pagoUnico`, `metaFecha` por
  **búsqueda binaria**) sobre la porción proyectada con descripción e impacto. **Export Excel** (10 columnas,
  syncfusion), integración **recurrente → `LoanPayment`** (idempotente por período, sin duplicar Transaction),
  **dashboard de deuda consolidada** reflejada en el patrimonio neto y **backup** que incluye las 4 colecciones
  nuevas (16 totales, compatible hacia atrás). i18n es/en; offline; sin tocar keystore/CI/Obtainium.
- **i18n fase (b): resto de pantallas 100 % ES/EN (spec `010-i18n-fase-b`, ADR-010).**
  Cierra la internacionalización **al 100 %**: los **17 grupos / 36 archivos** del inventario (auth/lock,
  presupuestos, categorías, análisis/gráficas, dashboard-resto, metas, importar, inversiones-resto,
  onboarding, consumo/quincenal, recurrentes, búsqueda, ajustes hijas + PIN, suscripciones, detalle de
  transacción, voz-UI y shared-resto) obtienen su texto del catálogo `AppLocalizations` en `es` y `en`,
  **reutilizando** la infraestructura de la fase (a) sin duplicarla. Se localizan además las **superficies
  fuera de pantalla**: **notificaciones locales** (canales/cuerpo a claves `notif*`, con `AppLocalizations`
  inyectado **por parámetro**) y el **reporte PDF** (`PdfExporter.buildReport(l10n, locale)`), manteniendo
  los servicios de dominio sin `BuildContext` (Art. IV/VI). **Dinero exacto** (Art. V): `MoneyFormat` pasa a
  locale-aware **sin `double`** (parte entera como `int` + fracción exacta —`$1.234,56` vs `$1,234.56`, misma
  cifra) y las fechas de UI usan `AppDateFormat` por locale. Guardián **ampliado**
  (`no_hardcoded_strings_test`) recorre todo `lib/` (allowlist ADR-010: datos semilla, CSV/Excel, marca,
  `ValueKey`, léxico de voz) y detecta `channelDescription:`, argumentos posicionales de notificación y
  literales devueltos por métodos `label()`, con self-test que falla con el código viejo de F1/F2. Nuevos
  tests: render es/en **por pantalla** (17 grupos), **paridad** de catálogo es↔en (100 %), superficies **fuera
  de pantalla** (PDF + notificaciones) y formato dinero/fecha por locale. **Fase (a) intacta**; sin RTL (solo
  es/en LTR); sin cambios en keystore/CI/Obtainium.
- **Backup/restore de inversiones y cobertura total de colecciones (schemaVersion 2 · spec `008-backup-inversiones`, ADR-008).**
  El respaldo local `.noova` pasa a incluir **todas** las colecciones de datos del usuario (12): añade
  `holdings`, `holdingContributions`, `priceSnapshots`, `investmentLots` e `importRecords`, y persiste
  **`settings.localeMode`** más el resto de campos de `AppSettings` (onboarding, inversiones, recordatorios,
  avatar, posición del FAB, fechas de export/backup y `dbSchemaVersion`) en lugar de revertirlos a default.
  Sube el formato a **`schemaVersion = 2`** con **compatibilidad v1** (un respaldo v1 sin inversiones restaura
  sin error; clave ausente = colección vacía y `localeMode` = `'es'`). Round-trip **fiel**: montos
  `amountBps`/`*Bps` intactos (enteros, sin `double`; Art. V) y FKs `holdingId`/lotes consistentes. El restore
  es **atómico** (un único `writeTxn`, full-replace, orden padre→hijo) e invalida los providers de inversiones
  tras restaurar para reflejar los datos sin reiniciar. Sin cambios en keystore/CI/Obtainium.
- **Lotes de compra por ticker con costo promedio ponderado (Cambio 3 · spec `007-lotes-inversiones`, ADR-007).**
  En **Inversiones › Mercado** cada ticker admite **agregar, editar y borrar lotes** (fecha, cantidad, precio
  por acción y comisión opcional); los lotes son la **entidad fuente de verdad (1..N)** y el activo expone el
  **costo total, nº de acciones y precio promedio ponderado** recalculados tras cada alta/edición/borrado.
  Todo el cálculo monetario es **exacto** con `Decimal`/`amountBps` (diezmilésimas, sin `double`; redondeo
  half-up a 4 decimales, comisiones incluidas; `investedBps` guarda el costo total exacto). Incluye
  **migración Isar versionada, idempotente y reversible** (`AppSettings.dbSchemaVersion` + `MigrationRunner`
  + `LotsMigration`) que crea un lote inicial desde los holdings de Mercado existentes sin pérdida de datos;
  modelo **preparado para FIFO/P&L** (`remainingQtyBps`, orden por fecha) sin implementarlo; y **cadenas
  nuevas i18n es/en** (`invLot*`) sin hardcodes nuevos. El respaldo de `InvestmentLot`/`Holding` queda como
  follow-up documentado.
- **Arranque y reanudación siempre en Inicio (Cambio 2 · spec `004-cambio2-arranque-inicio`).**
  Nuevo resolver puro `resolveEntryDestination` y observador de ciclo de vida en `lib/app.dart`
  con precedencia `Onboarding > Bloqueo > Inicio`; en `resume` se entra a Inicio salvo que haya
  un borrador de captura *dirty*, que se preserva intacto.
- Estado global de borrador de captura (`activeDraftCountProvider`) que cuenta solo borradores
  con datos; un modal vacío no es borrador (FR-008).
- **Pruebas de hardening del arranque en Inicio.** Cobertura de regresión del desbloqueo
  (US4: PIN correcto/erróneo → `/dashboard`/`/lock`, en `lock_screen_test.dart`) y de la
  entrada desde notificación (US6: cold start y resume aterrizan en Inicio; sin deep-link en v1,
  en `notification_startup_test.dart`).
- **Idioma ES/EN con switch real (Cambio 4 · spec `006-idioma-es-en`, ADR-006).**
  Infraestructura i18n real (catálogos ARB `es`/`en` + `flutter_localizations`/`intl`, `gen-l10n` con
  `synthetic-package: false` y generados versionados) y **selector Auto · Español · English** en
  `/settings/idioma` que **aplica en vivo** (rebuild de la raíz `MaterialApp`) y **persiste** en
  `AppSettings.localeMode` con **default Español** (Auto sigue el idioma del sistema y cae a español si
  no es es/en). Se externalizan **sin strings hardcodeados** las **10 superficies de la fase (a)**
  (barra de navegación; hub y selector de Ajustes; Dashboard y tarjetas de saldo/utilidad; captura
  rápida y sus widgets de monto/categoría/fecha). El resto de pantallas permanece en español (fase b).

### Cambiado
- **Formato normalizado repo-wide (chore `G4b`, tarea `t_59d33b54`).** `dart format` aplicado a `lib/`,
  `test/`, `integration_test/` y `tool/` (185 archivos escaneados, 33 reformateados) y corrección de 3 lints
  `curly_braces_in_flow_control_structures` añadiendo llaves. Cambio **semánticamente nulo** (sin cambios de
  lógica). `flutter analyze` = 0 issues y suite `+381` en verde. Sin cambios en keystore/CI/Obtainium.
- **Re-bloqueo de PIN al volver del segundo plano (G3 · spec `009-relock-pin-resume`, ADR-009).**
  Con PIN configurado, un `paused`→`resumed` (con `hidden` como equivalente de plataforma) vuelve a exigir
  el desbloqueo (`/lock`) antes de exponer cualquier contenido, cerrando la fuga de la deuda de ADR-004 §D9
  (`unlocked` ya no permanece `true` durante toda la sesión). Tras desbloquear se entra en **Inicio**
  (`/dashboard`). Rige la precedencia **SEGURIDAD > borrador**: con PIN, un borrador *dirty* **no** se
  preserva ni se muestra sin desbloquear (supersede ese edge case de spec 004). Las transiciones
  `inactive`/`detached` (diálogos del sistema, notificaciones, selector de apps) **no** re-bloquean; el
  **cold start** con PIN sigue intacto; sin PIN el comportamiento del Cambio 2 no cambia. Grace period por
  defecto **0 s** (constante `kRelockGracePeriod`). Incluye el **punto de extensión biométrico** en `/lock`
  (flag + autenticador inyectable; inerte en producción hasta la pantalla de activación). Cambio perceptible:
  con PIN, volver del segundo plano exige re-teclear el PIN. Sin cambios en keystore/CI/Obtainium.
- Al volver del segundo plano (resume) la app deja de restaurar la última pantalla visitada y
  entra en Inicio (`/dashboard`), salvo que exista un borrador de captura abierto con datos.
- El arranque en frío (cold start) se mantiene en Inicio, ahora blindado con pruebas
  (FR-001…FR-003).
- **Ajustes agrupados en seis secciones navegables (Cambio 1 · spec `005-ajustes-agrupados`, ADR-005).**
  La pantalla Ajustes pasa de una lista plana a un hub con **General · Apariencia · Inversiones/Portafolio
  · Datos y respaldos · Idioma · Acerca de**; cada grupo abre una pantalla hija de un solo nivel
  (rutas `/settings/<grupo>`) con lista plana de sus ajustes, de modo que las **20 funciones** siguen
  accesibles en **≤2 toques**. El grupo **Idioma** queda reservado ("Próximamente", sin controles
  funcionales). Sin pérdida de funciones ni cambios de lógica (interruptores, exportar/respaldar/
  restaurar, PIN y accesos de navegación intactos; back regresa al hub y la pestaña Ajustes sigue activa).

### Corregido
- **Base 100 % verde: i18n de presupuestos, onboarding y datos de ejemplo (saneamiento [PR-S]).**
  Se localizan las cadenas que aún estaban hardcodeadas en `budgets_screen` (enfoque de presupuesto),
  `onboarding_screen` (diálogo de datos de ejemplo y cabecera de features) y `settings_data_screen` (sección
  de pruebas, tiles y diálogos cargar/borrar), y se ajustan `phase_a_render_test` (viewport realista del hub de
  Ajustes de 7 grupos) y `lock_screen_test` (biometría con auth OK desbloquea; nuevo caso de fallo biométrico).
  Deja verdes los 6 tests heredados de la base, sin relajar la seguridad.
- La app ya no reabre en la última pantalla (p. ej. Metas) tras un cold start o un resume.
- **Falso-borrador al usar «Guardar y otro».** Tras guardar, el formulario solo limpiaba importe
  y descripción; la categoría se volvía a autoseleccionar y el modal quedaba registrado como
  borrador con datos. Ahora se limpia por completo (importe, categoría, tipo, fecha, recurrencia)
  y no se re-registra, de modo que un `resume`/cold start posterior entra en Inicio como
  corresponde (FR-008; regresión en `quick_add_modal_save_and_another_test.dart`).

### Notas
- Cambio perceptible de comportamiento en resume (documentado en `ADR-004`).
- Fuera de alcance v1: deep-links desde notificaciones (el destino se ignora y se entra en
  Inicio). El re-bloqueo al pasar a segundo plano ya se implementa en G3 (spec `009`, ADR-009).
