# 004 — QR / CUFE · Facturas deducibles

## Objetivo
Escanear el QR de una factura electrónica de la DGI (Panamá), extraer el CUFE y datos disponibles, y registrar el gasto marcado como deducible.

## Flujo
1. Ajustes → Funciones Avanzadas → **QR / CUFE** (`/receipts/qr`).
2. Escanear con cámara o pegar el texto/URL del QR.
3. `QrInvoiceParser` extrae CUFE, monto/fecha/comercio/RUC cuando existan.
4. Revisar monto, fecha, categoría; marcar/desmarcar **gasto deducible**.
5. Guardar `Transaction` con `isTaxDeductible`, `cufe` y `taxDocumentType`.

## Privacidad y límites
- Procesamiento local; el QR solo identifica el documento (CUFE).
- No descarga XML/PDF ni consulta la DGI; no es asesoría fiscal.
- Si el QR no trae monto/fecha, se completan manualmente.
- `Transaction` conserva CUFE para futuras declaraciones y deducciones.
