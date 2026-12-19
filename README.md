# Noova Finance

Aplicación Flutter **offline-first** de finanzas personales para Panamá. Todos los datos financieros, el perfil y las preferencias se guardan localmente; no hay cuentas, servidores ni analítica. Forma parte de **Noova Group**.

## Estado

- **Release pública:** `v2.1.1` (GitHub Releases + Obtainium).
- **Versión de desarrollo:** `2.1.1+111`; próximo release: `v2.1.2` si hay cambios.
- **Flutter:** 3.50.3 · **Dart:** 3.14.3 · **Android minSdk:** 23.

## Stack

Flutter · Isar Community (base local) · Riverpod · go_router · `Decimal`/`int amountBps` · fl_chart · Syncfusion XlsIO.

## Estructura

```text
lib/
  core/                 # router, tema, utilidades, i18n lite
  data/
    models/             # colecciones Isar + *.g.dart generados
    repositories/       # acceso a datos
    services/           # reglas de negocio (Decimal, sin float)
  features/             # pantallas por dominio
  shared/               # widgets y UI compartida
  theme/                # AppColors, AppTypography, AppTheme
specs/                  # spec + plan + tasks por cambio
test/                   # tests unitarios, widget, l10n y migraciones
.github/workflows/      # CI, security audit y release por tag
```

## Desarrollo local

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

- SDK local en este equipo: `C:/Users/earan/flutter_dev/bin/flutter.bat`.
- El dinero se guarda como `int amountBps` (diezmilésimas) y se opera con `Decimal`; **nunca `double`**.
- Las cadenas nuevas deben ir por `tr(context, 'ES', 'EN')` o por los catálogos `lib/l10n/app_es.arb` / `app_en.arb`.

## Reglas del repositorio

Leer antes de tocar código:

1. `AGENTS.md` — contrato de contexto de la fábrica.
2. `CONTRIBUTING.md` — ramas, commits, PR, gates y release.
3. `docs/WORKFLOW.md` — flujo trunk-based y canales.
4. Skill `noova-finance-features` — convenciones de producto, UI y pruebas.

Resumen: rama corta desde `main` → PR → checks verdes → squash merge; `main` no publica; **solo un tag `vX.Y.Z` publica** un APK en GitHub Releases. No commitear binarios, builds, `audit/` ni credenciales.

## Release

1. Actualizar `version:` en `pubspec.yaml` (debe coincidir con el tag).
2. Mergear el PR a `main` con CI verde.
3. `git tag -a vX.Y.Z -m "..."` y `git push origin vX.Y.Z`.
4. El workflow `Build & Release APK` compila, firma, verifica 16 KB y publica el APK.
5. En el teléfono, Obtainium recoge la release automáticamente.

Más detalle: [`docs/WORKFLOW.md`](docs/WORKFLOW.md) y [`CONTRIBUTING.md`](CONTRIBUTING.md).
