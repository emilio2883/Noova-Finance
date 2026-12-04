# ADR-005 — Navegación de Ajustes agrupados: pantallas hijas de un nivel (drill-down)

- **Estado**: Aceptado
- **Fecha**: 2026-12-03
- **Feature**: `005-ajustes-agrupados` (Cambio 1 de 4)
- **Decisores**: Orquestador (noova-chief) + Arquitecto (noova-architect); validación por gates deterministas (tests/lint/CI)
- **Relacionados**: `specs/005-ajustes-agrupados/spec.md`, `specs/005-ajustes-agrupados/plan.md`, Constitución (`Art. III`, `Art. IV`, `Art. VI`)

---

## 1. Contexto

La pantalla **Ajustes** es hoy una `ListView` plana (`lib/features/settings/settings_screen.dart`) con
~20 acciones repartidas en 8 rótulos visuales sin jerarquía funcional (DATOS · GESTIÓN · APARIENCIA ·
SEGURIDAD · VOZ · INVERSIONES · ACERCA DE · PELIGRO). El objetivo del Cambio 1 es reorganizarla en
**seis grupos** (General · Apariencia · Inversiones/Portafolio · Datos y respaldos · Idioma · Acerca
de) con una **jerarquía clara**, conservando **todas** las funciones y garantizando **≤2 toques** por
ajuste, con un patrón de "lista agrupada tipo iOS/Material".

El requisito deja abierto el mecanismo de subsección: **"subsecciones expansibles o pantallas hijas"**.
Esta decisión fija cuál se usa y por qué, porque condiciona la navegación, la testeabilidad y la
escalabilidad futura (p. ej. el selector de idioma del Cambio 4 se añadirá dentro del grupo Idioma).

Contexto técnico verificado (`plan.md` §2):
- Router **plano** (`lib/core/router.dart`); `/settings` es una única ruta.
- La barra inferior ya resalta "Ajustes" con `location.startsWith('/settings')` → **soporta subrutas**
  `/settings/...` sin cambios.
- No hay tests de Ajustes; el patrón de pump existente usa `buildRouter()` y `GoRouter.of` para
  inspeccionar `currentConfiguration.uri.path`.

---

## 2. Decisión

**Se adopta un patrón de pantallas hijas (drill-down) de un solo nivel**: la pantalla raíz `/settings`
(hub) lista los **seis grupos**; al tocar un grupo se abre su **pantalla hija** en una ruta propia
`/settings/<grupo>`; dentro de la pantalla hija se muestra una **lista plana** de sus ajustes
(interruptores operados en la propia pantalla hija). Regla dura derivada: **no se anidan subsecciones
dentro de las pantallas hijas** (lo que produciría 3 toques).

Consecuencia de toques: **grupo (1) + ajuste (2) = 2** para toda función accionable; el indicador
pasivo de respaldo es visible al abrir su grupo (0 toques); el grupo Idioma (reservado) se ve al
abrirlo (1 toque).

Rutas (diseño; ver `plan.md` §7):

```
/settings                 → SettingsHubScreen        (6 grupos)
/settings/general         → SettingsGeneralScreen
/settings/apariencia      → SettingsAppearanceScreen
/settings/inversiones     → SettingsInvestmentsScreen
/settings/datos           → SettingsDataScreen
/settings/idioma          → SettingsLanguageScreen
/settings/acerca          → SettingsAboutScreen
```

---

## 3. Alternativas consideradas

| # | Alternativa | Descripción | Por qué se descarta |
|---|-------------|-------------|---------------------|
| A | **Estado actual: lista plana** | Todo en una sola `ListView` con rótulos de sección | Es el problema a resolver: sin jerarquía, el usuario no encuentra rápido; no hay "grupos" navegables. |
| B | **`ExpansionTile` para todos los grupos** | Seis secciones expandibles en el hub; al expandir aparecen sus ítems | Uniforme y en una sola pantalla, pero: (1) el estado de expansión no es deep-linkable; (2) el test de navegación es menos determinista (depende de expandir/colapsar); (3) riesgo de anidar expansibles (grupo con subgrupo → 3 toques); (4) un hub largo con 6 expansibles mezcla "índice" y "contenido". |
| C | **Híbrido: expandibles para grupos-switch, hijas para grupos-complejos** | Apariencia/Inversiones inline; General/Datos/Acerca por hija | Rompe la **consistencia** (Art. VI): el usuario no puede predecir si tocar un grupo expande o navega. Dos modelos mentales. |
| D | **`ShellRoute` con barra de sub-navegación de Ajustes** | Un panel lateral/tab interno con las 6 subsecciones | Complejidad no justificada (Art. IV): añade un shell, estado de sub-navegación y un patrón de navegación distinto al resto de la app (que usa pantallas empujadas). |
| ✅ | **Pantallas hijas de un nivel (drill-down)** | Hub con 6 filas → una pantalla hija por grupo con lista plana | Máxima consistencia con la app (pantallas empujadas), testeable por ruta, escalable sin romper ≤2 toques, retorno claro al hub, URL por grupo. |

---

## 4. Consecuencias

### Positivas
- **Consistencia (Art. VI)**: un único patrón de interacción para los seis grupos; el back regresa al
  hub; la pestaña "Ajustes" sigue resaltada en subsecciones (`startsWith('/settings')`).
- **Testeabilidad determinista**: cada grupo es una ruta verificable (`currentConfiguration.uri.path`),
  lo que permite tests de navegación robustos (FR-015) sin depender de estados de expansión.
- **Escalabilidad sin romper la cota**: añadir ajustes a un grupo = añadir filas a su lista plana; la
  profundidad se mantiene en 2 toques. El Cambio 4 (selector de idioma) se añade como contenido de
  `/settings/idioma` sin tocar la estructura.
- **Trazabilidad URL** y composición natural con go_router (`push('/settings/<grupo>')`).
- **Bajo acoplamiento**: las pantallas hijas **reutilizan** los handlers/widgets existentes; no se
  reescribe lógica de negocio.

### Negativas / Trade-offs
- **Un toque extra para grupos de un solo switch** (Apariencia → Modo oscuro: 2 toques vs. 1 si fuera
  inline). Aceptable dentro de la cota ≤2 y compensado por la consistencia. Se podría revertir con un
  híbrido (alternativa C) si el producto prioriza accesos de 1 toque, asumiendo inconsistencia.
- **Más archivos/rutas** que un único archivo con expansibles (6 pantallas hijas delgadas + 6 rutas).
  Mitigado porque son contenedores de presentación mínimos y reutilizan widgets.
- **`pageBuilder`/`builder` por hija**: hay que añadir seis rutas al router; riesgo bajo (solo
  aditivo, no se modifican rutas existentes).

### Neutras
- El comportamiento de cada ajuste (switches, export/backup, PIN, navegación a pantallas de gestión)
  **no cambia**; solo cambia su ubicación y el número de pasos para llegar (siempre ≤2).

---

## 5. Cumplimiento constitucional

- **Art. III (Test-First)**: la decisión habilita tests de navegación deterministas por ruta; el plan
  los define antes de implementar (red→green).
- **Art. IV (Simplicity/YAGNI)**: un nivel de jerarquía, sin shells ni sub-navegación; se reutiliza lo
  existente; se evita el híbrido (complejidad) y los `ExpansionTile` anidables (riesgo de 3 toques).
- **Art. VI (UX Consistency)**: patrón único, retorno predecible, pestaña activa preservada, ≤2 toques
  garantizado por diseño.

---

## 6. Referencias
- `specs/005-ajustes-agrupados/spec.md` (FR-001..FR-015, SC-001..SC-006)
- `specs/005-ajustes-agrupados/plan.md` (§5 decisión, §6 mapeo, §7 rutas, §8 tests)
- `lib/features/settings/settings_screen.dart`, `lib/core/router.dart`, `lib/shared/widgets/main_nav_bar.dart`
- Constitución Noova Finance (`Art. III`, `Art. IV`, `Art. VI`)
