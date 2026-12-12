# Spec: Hardening de import y restauración (020)

**Branch**: `020-fix-import-backup` · **Risk**: P1 (datos)

## Contexto (bugs reportados en dispositivo)
- Importar Excel "no carga a la primera" (a la 2ª/varías) y a veces no cargan los datos al confirmar.
- No se guarda el registro (historial) del archivo importado.
- Restaurar un respaldo no carga, ni reintentando.

## Causa probable
`FilePicker.pickFiles(withData: true)` en Android devuelve `bytes` nulos/intermitentes
para archivos grandes o según el origen; además, un fallo al guardar el registro
podía abortar el post-proceso del import (sin mostrar error).

## Fixes
- **FR-001**: Import y Restore leen el archivo desde `path` (`File.readAsBytes`),
  con fallback a `bytes`; sin `withData`.
- **FR-002**: `importPlan` envuelto en try/catch; error visible; el guardado de
  `ImportRecord`+`settings` no bloquea la UI ni los datos; invalidación amplia
  (`dashboard`, `categoryRepo`, `transactionRepo`) para reflejar al instante.
- **FR-003**: Restore invalida `settingsRepo` tras cargar.
- **FR-004**: Se elimina warning de analyze (`node.key`).

## Nota
El núcleo de `BackupService.restoreJson` ya está cubierto por tests round-trip
(verdes); si tras esto el restore sigue fallando, el mensaje exacto del snack
permitirá aislar el caso.
