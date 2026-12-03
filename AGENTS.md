# AGENTS.md — Noova Finance (contexto para la fábrica de agentes)

> Este archivo lo leen TODOS los perfiles de la fábrica al entrar al repo.
> Es el contrato de contexto del proyecto. Mantenerlo corto y actualizado.

## Proyecto
Noova Finance — app **Flutter offline-first** de finanzas personales.
- Repo: `github.com/emilio2883/Noova-Finance` (rama `main`)
- Stack: Flutter · Isar DB · Riverpod · go_router · decimal · fl_chart · syncfusion xlsio
- Feature folders: `lib/features/*` · modelos `lib/data/models/*.dart` (`@collection` Isar + `.g.dart`)
- Repositorios en `lib/data/repositories/` · servicios estáticos con `Decimal` · `providers.dart`

## Invariantes NO negociables (constitución)
- **Art. V — Dinero exacto:** el dinero se guarda como `int amountBps` (diezmilésimas) y las tasas en puntos base. **Nunca `double`/float** en cálculos monetarios.
- Offline-first: toda función debe funcionar sin red.
- Ningún cambio toca la firma/keystore (`upload`) ni el pipeline de release sin pasar por DevOps + confirmación.

## Tema (navy Noova)
bg `#071C2C` · surface `#0E2A40` · primary cyan `#35C7EE` · mint `#3DDC97` · coral `#FF6B6B` · warn `#F6C453`

## Cómo trabajamos (fábrica spec-driven)
1. Nada se codifica sin `spec.md` + `plan.md` + `tasks.md` en `specs/<branch>/`.
2. TDD obligatorio: test que falla → implementación mínima → verde → commit.
3. Revisión en dos fases: **spec-compliance primero**, **calidad después**.
4. `graphify` es la fuente de verdad para impacto/relaciones del código; úsalo antes de estimar.
5. Contexto fresco por tarea; un solo agente por conjunto de archivos.
6. Los agentes proponen; los **gates deterministas** (tests, lint, SAST, CI) deciden.

## Comandos de verificación (arnés)
```bash
flutter analyze
flutter test
dart format --set-exit-if-changed .
# release (devops): tag vX.Y.Z → GitHub Actions → APK → Obtainium
```

## Protocolo de sincronización con GitHub
- rama por feature (`001-...` de spec-kit) → PR → review → merge a `main`.
- mensajes de commit convencionales (`feat:`, `fix:`, `test:`, `chore:`).
- el orquestador documenta decisiones como ADR y actualiza changelog antes del merge.
