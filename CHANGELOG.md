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

### Cambiado
- Al volver del segundo plano (resume) la app deja de restaurar la última pantalla visitada y
  entra en Inicio (`/dashboard`), salvo que exista un borrador de captura abierto con datos.
- El arranque en frío (cold start) se mantiene en Inicio, ahora blindado con pruebas
  (FR-001…FR-003).

### Corregido
- La app ya no reabre en la última pantalla (p. ej. Metas) tras un cold start o un resume.

### Notas
- Cambio perceptible de comportamiento en resume (documentado en `ADR-004`).
- Fuera de alcance v1: deep-links desde notificaciones (el destino se ignora y se entra en
  Inicio) y re-bloqueo al pasar a segundo plano (cambio de seguridad separado).
