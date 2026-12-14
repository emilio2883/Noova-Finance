# Baseline — P0 (previo al upgrade)

- **Fecha:** 2026-12-13
- **Rama:** `chore/flutter-upgrade` (desde `main`)
- **Commit base:** `1f67b6d`
- **Flutter:** 3.27.4 (stable) · **Dart:** 3.6.2
- **DB schema (Isar):** v5
- **Tag de referencia estable:** `v1.1.79`

## Resultados baseline
| Check | Resultado |
|---|---|
| `flutter analyze` | **No issues found** (duró ~928 s en esta máquina) |
| `flutter test` (full) | ⚠️ **Hang flaky**: se colgó en `test/features/quincenal/quincenal_screen_test.dart` → "estado vacío (014) … EmptyState y CTA" tras `+308`; **0 fallos `[E]`**; exit 4. |
| Nota | Una corrida previa completa dio **+600 all pass**. El hang es **intermitente** (animación/`pumpAndSettle` con animación infinita — p.ej. skeletons con `AnimationController.repeat`). |

## Conclusión / bloqueador
- **analyze: verde.** 
- **Test suite: inestable** (a veces cuelga). Como el CI nuevo corre `flutter test`, un hang puede **colgar/timeout el gate** de PRs. 
- **Acción antes de P1:** estabilizar los tests (reemplazar `pumpAndSettle` por `pump(Duration)` acotado en pantallas con animaciones infinitas; o desactivar animación de skeleton bajo `TickerMode`/en test). Dejar `flutter test` **verde y estable** como línea base real.

## Comandos usados
```
flutter --version      # 3.27.4 / Dart 3.6.2
flutter analyze        # No issues found
flutter test           # hang flaky (ver arriba)
```

## Corrección tras verificación (mismo día)
- `quincenal_screen_test.dart` **aislado → 3/3 pasan (~10 s)**.
- El cuelgue/crash ("Connection closed before test suite loaded") es **flakiness de la suite completa en esta máquina** (paralelismo/recursos), **no** del test ni de una animación infinita.
- Los tests están **verdes por archivo**; mitigación local: `flutter test --concurrency=1`; CI (runner limpio de Ubuntu) es la fuente autoritativa del baseline de tests.
