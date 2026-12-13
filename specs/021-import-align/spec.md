# Spec: Alineación de tipos en import + lectura robusta de archivos (021)

**Branch**: `021-import-align` · **Risk**: P1 (datos)

## Contexto
- Tras transformar en la vista previa una subcategoría de Gasto→Ingreso (ej. “Progreso”),
  en Ajustes → General → Categorías seguía apareciendo como gasto.
- Restaurar un respaldo guardado en Google Drive seguía fallando.

## Causa / Fix
- **FR-001**: Una subcategoría no puede colgar de un principal de tipo opuesto. Al
  cambiar su tipo en la vista previa se **desvincula** (`parentKey=null`) y
  `importPlan` fuerza `parentId=null` si el padre es de otro tipo. Así en Categorías
  aparece como categoría de Ingreso correctamente.
- **FR-002**: Import y Restore leen el archivo por tres vías: `bytes` → `path`
  (`File.readAsBytes`) → `readStream` (necesario para archivos de Google Drive /
  content URIs). Se pide `withReadStream: true`.
- **FR-003**: Test: subcategoría nueva bajo grupo de gasto, cambiada a ingreso,
  se crea como ingreso y sin padre.

## Nota
`BackupService.restoreJson` está cubierto por tests round-trip verdes; con la lectura
por stream se cubre el caso Drive. Si persiste, el mensaje exacto del snack permitirá
aislar.
