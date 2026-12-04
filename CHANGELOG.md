# Changelog

Todos los cambios notables de Noova Finance se documentan en este archivo.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/)
y el proyecto adhiere a [Versionado Semántico](https://semver.org/lang/es/).

## [No publicar / Unreleased]

### Añadido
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
- La app ya no reabre en la última pantalla (p. ej. Metas) tras un cold start o un resume.
- **Falso-borrador al usar «Guardar y otro».** Tras guardar, el formulario solo limpiaba importe
  y descripción; la categoría se volvía a autoseleccionar y el modal quedaba registrado como
  borrador con datos. Ahora se limpia por completo (importe, categoría, tipo, fecha, recurrencia)
  y no se re-registra, de modo que un `resume`/cold start posterior entra en Inicio como
  corresponde (FR-008; regresión en `quick_add_modal_save_and_another_test.dart`).

### Notas
- Cambio perceptible de comportamiento en resume (documentado en `ADR-004`).
- Fuera de alcance v1: deep-links desde notificaciones (el destino se ignora y se entra en
  Inicio) y re-bloqueo al pasar a segundo plano (cambio de seguridad separado).
