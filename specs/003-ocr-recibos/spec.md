# 003 — OCR de recibos

## Objetivo
Escanear una foto de un recibo/factura, extraer monto, fecha y comercio con OCR **en el dispositivo** y proponer un gasto editable antes de guardarlo.

## Flujo
1. Ajustes → Funciones Avanzadas → **OCR de recibos** (`/receipts/ocr`).
2. Tomar foto o elegir de galería.
3. ML Kit Text Recognition (latín) procesa la imagen localmente.
4. `ReceiptParser` detecta monto (prioriza TOTAL), fecha y comercio; categoría sugerida por reglas de comercio.
5. El usuario corrige monto/fecha/categoría/notas y pulsa **Guardar gasto** → `Transaction` + `budget_checker`.

## Privacidad
- Procesamiento local; no se sube la imagen a la nube.
- Dependencias: `image_picker` (cámara/galería) y `google_mlkit_text_recognition` (modelo OCR en dispositivo).
- El resultado OCR es indicativo; siempre se confirma manualmente.

## Fuera de alcance
QR/CUFE DGI y facturas deducibles (feature separado), OCR de documentos múltiples, backend.
