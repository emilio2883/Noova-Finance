# Feature Specification: Importación flexible (ETL) + edición de categorías

**Feature Branch**: `019-import-categorias` · **Created**: 2026-12-12
**Risk**: P1 (datos) — revisar con cuidado antes de merge.

## Contexto
El usuario reportó que al importar su Excel no se cargaba a la primera (iba a Inicio en
cero) y que las categorías/subcategorías importadas no siempre corresponden a Ingresos
o Gastos. Import es **crítico**: cada usuario tiene su propio formato.

## Enfoque de analista de datos (ETL)
1. **Extraer**: `ExcelImporter.preview(bytes)` parsea el workbook a un `ImportPreview`
   en memoria — **no escribe nada** en la DB.
2. **Transformar**: pantalla `ImportPreviewScreen` muestra el árbol de
   categorías/subcategorías detectado y permite **agregar, renombrar, eliminar
   (excluir), mover entre categorías y cambiar tipo Ingreso↔Gasto** antes de cargar.
3. **Validar**: banner con movimientos detectados, categorías nuevas, movimientos que
   se omitirán y saldo inicial; el botón "Importar" se habilita solo si hay
   movimientos válidos.
4. **Cargar**: `ExcelImporter.importPlan(preview)` crea/actualiza categorías y
   inserta movimientos (idempotente por hash).

## Requisitos
- **FR-001**: Onboarding sin tarjeta QR/CUFE (funcionalidad retirada).
- **FR-002**: `ExcelImporter.preview` no debe escribir en la base de datos.
- **FR-003**: `ImportPreviewScreen`: editar árbol (add/rename/delete/move/type) y
  validar antes de importar.
- **FR-004**: `ExcelImporter.importPlan` respeta el plan editado y es idempotente.
- **FR-005**: Categorías: `changeType` migra categoría + hijos + **sus transacciones**
  (todas las quincenas/meses/años); `deleteCascade` elimina categoría + hijos +
  transacciones.
- **FR-006**: Import tolerante: una hoja inesperada no aborta todo; filas
  desconocidas dentro de un grupo se crean como subcategorías (import flexible).
- **FR-007**: Mensaje visible si el archivo no se puede leer.

## Success Criteria
- Tests: preview no escribe; importPlan importa plan transformado; changeType/deleteCascade.
- `flutter analyze` limpio · suite completa verde · l10n verde · format limpio.

## Out of Scope
- Edición celda-por-celda del Excel; reversión de importaciones.
