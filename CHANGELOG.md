# Changelog

Todos los cambios notables de Noova Finance se documentan en este archivo.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/)
y el proyecto adhiere a [Versionado Semántico](https://semver.org/lang/es/).

## [No publicar / Unreleased]

### Añadido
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

### Cambiado
- Al volver del segundo plano (resume) la app deja de restaurar la última pantalla visitada y
  entra en Inicio (`/dashboard`), salvo que exista un borrador de captura abierto con datos.
- El arranque en frío (cold start) se mantiene en Inicio, ahora blindado con pruebas
  (FR-001…FR-003).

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
