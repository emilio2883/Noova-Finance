# Play Store readiness — Noova Finance

Checklist técnico y de política para publicar en Google Play.

## Permisos y justificación (Data safety / política)

- **INTERNET** — solo precios de mercado (Inversiones): se envían únicamente
  tickers. Mostrar en Data safety "datos de uso" si aplica; datos financieros
  NO se envían a servidores.
- **BIND_NOTIFICATION_LISTENER_SERVICE** (acceso a notificaciones) — captura
  de pagos/cobros (Wallet, Yappy, bancos). Es *función principal* de captura
  automática. Requiere **divulgación prominente en la app** antes de pedir el
  permiso + explicación del uso y que los datos quedan en el dispositivo.
- **RECORD_AUDIO** — dictado de movimientos por voz. Pedir en contexto; no
  grabar en segundo plano.
- **CAMERA** — escáner de facturas QR. Pedir en contexto.
- **USE_BIOMETRIC** — desbloqueo con huella/rostro (local_auth).
- **POST_NOTIFICATIONS** (Android 13+) — recordatorios locales de pagos.
- Todos los datos son **locales** (Isar). El respaldo se cifra con contraseña
  del usuario (AES-GCM + PBKDF2). El PIN no se restaura entre dispositivos.

## Data safety (resumen)

- Recolección: **ninguna** por defecto (offline). Opcional: tickers a un
  proveedor de precios si el usuario activa Inversiones.
- Datos financieros del usuario: almacenados **solo en el dispositivo**;
  no se comparten salvo que el usuario exporte/comparta un respaldo cifrado.
- Cifrado en tránsito (HTTPS) para precios; en reposo: respaldo cifrado.

## Build para Play

- Publicar como **App Bundle (.aab)** — Google reparte por ABI/densidad y baja
  el tamaño descargado (el APK universal ~92 MB; AAB por dispositivo ~40–55 MB).
- `minifyEnabled=true` y `shrinkResources=true` ya activos en release.
- Firma con keystore `upload` (ver `android/key.properties` / CI).

## Privacidad

- Incluir política de privacidad enlazada en la ficha y en Ajustes.
- Describir: app **offline**, datos en el teléfono, captura por notificaciones
  (opt-in), respaldos cifrados con contraseña.

## Pendientes sugeridos

- Añadir enlace a la política de privacidad dentro de la app (Ajustes).
- Revisar `mobile_scanner`/`local_auth` devoluciones en dispositivos sin cámara
  o sin biometría (degradar con mensaje).
