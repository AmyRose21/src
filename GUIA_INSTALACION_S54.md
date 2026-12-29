# GUÍA DE INSTALACIÓN — SESIÓN 54 (S54) · v6
# Dante Parte 2: sus 2 habilidades + la Hurtbox como hitbox válida del TD

> **Base**: `origin/main` = `b5bb63d` (tu repo tiene todo lo de S54 hasta la v4:
> habilidades, cableado, vuelo, los 3 estados de animación y tus ids). La v5
> (hitbox del arma) aún NO está en el repo: va incluida aquí otra vez por si no
> la pegaste. Verificado con fetch el 2026-12-29.

---

## 1. Qué corrige esta versión (v6)

Las 2 animaciones que son **poses de 1 frame en loop** (prepare e hit) no se
mantenían — y la de preparación ni salía:

| Fallo | Causa | Arreglo |
|---|---|---|
| **wingbeatPrepare no aparece al apuntar** (en el suelo) | Una animación de 1 frame (pose) tiene duración 0, y el animador trataba "duración 0" como "animación muerta" → le ponía la de parada (idle) encima | Una pista de duración 0 ahora es válida: es una pose. La animación de preparación sale y **se mantiene durante TODA la fase de apuntado** |
| **wingbeatHit se ve 1 frame y se apaga** | El bucle de la pose depende del flag del asset al publicarla, y puede perderse al subir la animación → se reproducía 1 frame y se fundía | El bucle ahora lo pone también el animador en su pista (exclusiva): la pose de golpe **se mantiene desde el impacto hasta tocar el suelo** |

Y tal como dijiste, la pose se apaga si pasa algo de **prioridad** (te derriban,
mueres, te aturden o te agarran) — eso ya estaba así y se re-verificó.

El Wingbeat en sí (vuelo, rebote, invulnerabilidad, cuando termina) y el Quick
Swing no se tocan.

## 2. Archivos que REEMPLAZAS por los del zip (3)

| Archivo en el zip | Dónde está en el explorador de Studio | Tipo | Ya lo pegaste en… |
|---|---|---|---|
| `StarterGui/client/DanteAnimator.client.luau` | `StarterGui > client > DanteAnimator` | LocalScript | — (nuevo de v6) |
| `StarterGui/client/abilities/abilityBasics/dante/quickSwing.luau` | `StarterGui > client > abilities > abilityBasics > dante > quickSwing` | ModuleScript | v5 (si ya la pegaste, es idéntica: no pasa nada) |
| `Server/game/abilities/dante.luau` | `ServerScriptService > game > abilities > dante` | ModuleScript | v5 (ídem) |

Importante:

- Pega cada archivo **completo**, sin aplicar cambios a mano.
- **`dataStorage.luau` NO va en este zip y no lo toques** (tus ids intactas).
- `CACHE.md` y `LEARNING.md` van en el zip pero **no se pegan en Studio**
  (documentación; detalle técnico en `CACHE.md §24.9-13`).

## 3. Cómo comprobar que quedó bien instalado

1. **Pulsar Q en el suelo**: Dante se queda en la **pose de preparación** todo
   el tiempo que apuntes (hasta ~2.8 s o hasta el clic) — ya no "no aparece".
2. **Impactar a un EXE en el aire**: pose de **golpe** desde el impacto y
   **se mantiene** (con el rebote) **hasta tocar el suelo**.
3. **Prioridades**: si te derriban/aturden/matcan a mitad de una pose, la pose
   se corta y sale la del estado correspondiente (downed/stunned/die).
4. **Output**: en la línea del `[DANTE-ANIMATOR]` de siempre, prepare/hit
   pueden decir `LEN0(id)` — ya **no** es error: significa "pose de 1 frame"
   (antes decía `MUERTA`, que confundía). `swing1:dataStorage…` etc. igual.
5. **Hitbox del arma (v5)**: el hacha golpea además de la caja — si venías de
   la v5 ya lo viste; si no, un EXE al que el cuerpo no llega pero el hacha sí
   pasa por encima, también se aturde.

## 4. Qué se verificó y qué NO

**Verificado en el entorno de pruebas**

- Banco de pruebas sobre los archivos reales: **401 comprobaciones, 0 fallos,
  0 errores de runtime**, compilación Luau oficial sin errores.
- Nuevas: la pose de duración 0 se resuelve como su propia pista (en el
  suelo), las pistas exclusivas de prepare/leap/hit quedan en bucle, la pose
  se sostiene latido a latido mientras dure la fase, el golpe se apaga al
  aterrizar y lo cortan downed/die, y una pista COMPARTIDA nunca se vuelve
  bucle (los saltos normales siguen de un solo pase).
- Contra tu repo actual (`b5bb63d`): fallan exactamente las **16** comprobaciones
  de estas poses (más las 4 del arma si no pegaste la v5). Todas las anteriores
  (pose T, vuelo, animaciones, prioridades) pasan en tu código.

**NO verificado (necesita una partida real)**

- El "feel" de las poses contra un EXE en movimiento.

Si algo falla, mándame las líneas del Output que empiecen por
`[DANTE-ANIMATOR]`, desde el momento de morphear.

## 5. Si algo sale mal (cómo volver atrás)

- Vuelve a pegar los 3 archivos de tu repo (`github.com/AmyRose21/src`,
  commit `b5bb63d`) — son los únicos que cambian.

_Hecho en la sesión 54 (6ª ronda) — CACHE.md §24.9-13 tiene el detalle técnico._
