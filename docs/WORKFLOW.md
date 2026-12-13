# Flujo de trabajo (Git + Release) — Noova Finance

Modelo: **trunk-based** con ramas cortas + **release por tag** + **canales beta/producción**.

## Ramas
- `main` = tronco protegido, **siempre desplegable**. Todo entra por **PR** (sin push directo).
- `feature/<tema>` = rama corta desde `main`; se borra al mergear.
- `fix/<tema>` = correcciones; `chore/<tema>` = infra/config.
- `hotfix/<tema>` = urgente de producción (sale del tag, vuelve a `main`, nuevo patch).
- `release/x.y` = solo si hay que congelar un release grande.

## Integración Continua (CI)
Cada PR y push a `main` ejecuta: `flutter analyze` + **`flutter test`** + Security Audit.
**Si el CI está rojo, no se mergea.** Esto protege los flujos críticos (backup/restore, migraciones, préstamos).

## Ambientes / Canales (no son ramas)
1. **Dev/Internal**: cada merge a `main` -> APK interno a testers (Firebase App Distribution / Play internal). Sin usuarios reales.
2. **Beta**: tag `vX.Y.Z-beta.N` -> GitHub Release marcado **pre-release**. Un Obtainium "beta" apunta a pre-releases.
3. **Producción**: tag `vX.Y.Z` -> GitHub Release **latest**. Obtainium "stable" lo recoge. En Play: **staged rollout 5→20→50→100%** con halt/rollback.

## Cómo liberar
1. Todo en `main`, CI verde, smoke-test en el APK beta (incluye backup/restore).
2. `git tag vX.Y.Z && git push origin vX.Y.Z` (o beta: `vX.Y.Z-beta.N`).
3. El workflow **Build & Release APK** compila, firma y publica el release.
4. Play: promover con staged rollout; monitorear; si falla -> **hotfix** + tag patch.

## Reglas
- PRs pequeños y frecuentes (menor riesgo).
- `main` protegido: PR + checks obligatorios + rama al día.
- SemVer en tags; release notes automáticas.
- Nunca publicar directo a producción sin pasar por beta + smoke.
- Si no está en un test y no corre en CI, no está protegido.

## Versionado
`pubspec.yaml` versión solo informativa; el tag define el release. `--build-number` = run number.
