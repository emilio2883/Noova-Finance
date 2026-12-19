# Spec 029 — Higiene de repositorio y convenciones Git/GitHub

**Branch**: `chore/repo-hygiene` · **Risk**: P2 (infra/docs)

## Objetivo

Dejar el repositorio y GitHub con una sola convención de nombres, formato, release e higiene, para que cualquier sesión (incluida Noova Finance II) trabaje con las mismas reglas.

## FR-001 — Artefactos fuera de Git

- Eliminar `libisar.dll` del índice y añadirlo a `.gitignore`.
- No versionar `*.dll`, `*.apk`, `*.aab`, `build/`, `audit/`, `HTML-Sesiones/` ni credenciales.

## FR-002 — Una sola guía de flujo

- `README.md` real del proyecto, no plantilla de Flutter.
- `CONTRIBUTING.md` y `.github/pull_request_template.md` con ramas, commits, PR y gates.
- `docs/WORKFLOW.md` alineado con la convención `feat/<nnn>-<slug>`.

## FR-003 — Release consistente

- `pubspec.yaml` y tag deben coincidir; próximo tag `v2.1.0`.
- No volver a una serie `v1.1.x` después de `v2.x`.
- Release solo desde `main` verde; gate 16 KB y squash merge.

## FR-004 — GitHub

- `delete_branch_on_merge` activo.
- Solo squash merge; sin merge commits ni rebase merge.
- Ramas merged históricas eliminadas (excepto `023-ux-fixes`).
- Historial de `main` no se reescribe.

## Acceptance

- `git ls-files` no contiene binarios.
- `flutter analyze` 0 y suite completa verde.
- El próximo release se publica como `v2.1.0` con APK verificado.
- Una sesión nueva que lea `AGENTS.md`, `CONTRIBUTING.md` y `docs/WORKFLOW.md` puede seguir el flujo sin preguntas adicionales.
