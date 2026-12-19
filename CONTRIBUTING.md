# Contributing — Noova Finance

Guía corta y obligatoria para cualquier sesión, persona o agente que trabaje en este repositorio. Si algo contradice `AGENTS.md`, `AGENTS.md` manda. **Nota operativa:** la referencia histórica de `AGENTS.md` a ramas `001-...` se implementa como `feat/001-...`; esta guía es la convención vigente para ramas nuevas.

## 1. Antes de tocar código

- Leer `AGENTS.md`, este archivo y `docs/WORKFLOW.md`.
- Revisar `git status` y `git log -5`; no pisar cambios locales de otra sesión.
- Para cambios no triviales, crear `specs/<nnn>-<slug>/` con `spec.md`, `plan.md` y `tasks.md`.
- Mantener el scope pequeño: una rama = un cambio coherente.

## 2. Ramas

| Tipo | Formato | Ejemplo |
|---|---|---|
| Feature | `feat/<nnn>-<slug>` | `feat/027-dashboard-invest-budget` |
| Fix | `fix/<slug>` | `fix/fab-modal` |
| Mantenimiento | `chore/<slug>` | `chore/repo-hygiene` |
| Documentación | `docs/<slug>` | `docs/readme` |

- Siempre desde `main` actualizado.
- Minúsculas, kebab-case, sin espacios ni nombres genéricos (`cambios`, `test`, `tmp`).
- La rama se elimina al mergear; no dejar ramas merged en GitHub.
- `main` está protegido: no push directo, aunque seas admin.

## 3. Commits

Formato **Conventional Commits** en español:

```text
feat(scope): resumen en imperativo
fix(scope): resumen
chore(scope): resumen
test(scope): resumen
docs(scope): resumen
```

- Un commit = un cambio coherente; no mezclar features con reformateos masivos.
- **No ejecutar `dart format` sobre una pantalla legacy completa para un patch de pocas líneas**: genera diffs enormes y rompe el blame. Formatear solo archivos nuevos o el bloque tocado.
- No commitear `*.dll`, `*.apk`, `*.aab`, `build/`, `audit/`, `HTML-Sesiones/`, `.hermes/` ni credenciales.

## 4. Pull Request

- Título = mismo formato que el commit principal: `feat(scope): ...`.
- Cuerpo obligatorio: **Resumen**, **Riesgo**, **Validación**, **Spec/issue** y **Notas de release**.
- El template `.github/pull_request_template.md` ya incluye los campos.
- Checks obligatorios:
  - `flutter analyze` → 0 issues.
  - `flutter test` → suite completa verde.
  - `analyze + secrets + deps` (Security Audit) verde.
- Rama al día con `main`; squash merge únicamente. La rama se borra automáticamente.
- No mergear con CI rojo ni con conversaciones pendientes.

## 5. Formato y calidad de código

- `dart format` sobre los archivos tocados; `flutter analyze` sin warnings.
- Dinero: `int amountBps` + `Decimal`; nunca `double`/float.
- UI: usar `context.app.colors` / `context.app.typography` y las reglas de `ui-ux-pro-max`.
- Textos nuevos: `tr()` o ARB ES/EN; sin literales hardcodeados.
- Tests nuevos junto al cambio; los tests de migración deben usar `MigrationRunner.currentVersion`, no un literal.

## 6. Release

- `main` no publica; **solo un tag `vX.Y.Z`** dispara el release.
- El tag debe coincidir exactamente con `version:` de `pubspec.yaml` (`2.1.0+110` ↔ `v2.1.0`).
- Secuencia:
  1. PR fusionado y `main` verde.
  2. `git switch main && git pull --ff-only`
  3. `git tag -a vX.Y.Z -m "Noova Finance vX.Y.Z — resumen"`
  4. `git push origin vX.Y.Z`
  5. Verificar workflow `Build & Release APK` + asset `app-release.apk` + gate 16 KB.
- No publicar una serie `v1.1.x` después de `v2.x`.
- Beta: `vX.Y.Z-beta.N` y marcar pre-release; producción: `vX.Y.Z`.

## 7. Qué hacer si una sesión no sigue estas reglas

No adaptar el repo a la sesión: corregir la sesión. Abrir un PR de higiene, actualizar la skill `noova-finance-features` y dejar constancia en el PR. Las reglas compartidas son las de este repositorio, no las de una conversación.
