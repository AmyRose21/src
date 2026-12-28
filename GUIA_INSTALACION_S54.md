# GUÍA DE INSTALACIÓN — SESIÓN 54 (S54) · v4
# Dante Parte 2: sus 2 habilidades + la Hurtbox como hitbox válida del TD

> **Base**: `origin/main` = `ccfd53e` (tu repo ya tiene TODO lo de S54: la primera
> entrega, el parche del cableado, el parche de la pose T y la duración del
> Wingbeat — los 2 commits que subiste con mis zips — y tus ids de animación
> publicadas). Verificado con fetch el 2026-12-29.

---

## 1. Qué corrige esta versión (v4)

El Wingbeat tiene **3 estados de animación** (así los tiene el juego de origen):
**preparación** (mientras apuntas), **lanzamiento** (mientras vuelas) y **golpe**
(al impactar a un EXE). Me dijiste que la de preparación no se veía y la de golpe
ni salía ni se quedaba hasta tocar el suelo. Eran 2 fallos del animador:

| Fallo | Causa | Arreglo |
|---|---|---|
| **wingbeatPrepare no se reproduce** (Dante se queda parado normal al apuntar) | Las animaciones cargan con retraso y el animador, si a los 6 s una aún no había cargado, le prestaba **para siempre** la animación de parada (idle) a ese estado. La preparación se veía como idle aunque tu animación terminara de cargar 1 s después | El préstamo ya no es fijo: cada vez que la habilidad pide el estado, se mira si tu pista propia ya está viva y se usa esa. Si aún no está disponible, esa vez se ve el hermano y **te avisa una vez en Output** con el nombre exacto del estado |
| **wingbeatHit no sale al golpear al EXE ni se mantiene hasta tocar el suelo** | El animador le quitaba el bucle a la pista de golpe ("se reproduce 1 vez y punto"). En el juego de origen **nadie toca el bucle**: lo trae tu animación publicada (la de golpe es en bucle) y el vuelo la corta al tocar el suelo | El animador ya **nunca** escribe el bucle de las animaciones de habilidad — lo manda tu asset, como en el original. Si tu animación de golpe no tuviera bucle, una red de seguridad la relanza mientras dure el vuelo, así que se mantiene igual hasta tocar el suelo |

Lo del vuelo (rebote +100 al golpear, 0.5 s de gracia, termina al tocar suelo) y
la invulnerabilidad mientras vuelas **ya estaban bien** — no se toca nada de eso.

## 2. Archivo que REEMPLAZAS por el del zip (1)

Solo este — es el único código que cambia:

| Archivo en el zip | Dónde está en el explorador de Studio | Tipo |
|---|---|---|
| `StarterGui/client/DanteAnimator.client.luau` | `StarterGui > client > DanteAnimator` | LocalScript |

Importante:

- Pega el archivo **completo**, sin aplicar cambios a mano.
- **`dataStorage.luau` NO va en este zip y no lo toques**: tiene tus ids
  publicadas (swing1 125614243837947, swing2 102831718121320, wingbeatPrepare
  82676677816660, wingbeatLeap 73677989351581, wingbeatHit 83182412049801).
  Se conservaron tal cual.
- `CACHE.md` y `LEARNING.md` van en el zip pero **no se pegan en Studio**
  (documentación; el detalle técnico en `CACHE.md §24.9-11`).
- El resto de archivos de S54 ya los tienes en el repo (`ccfd53e`): no van.

## 3. Cómo comprobar que quedó bien instalado

| Cuándo | Línea esperada | Si NO aparece / sale otra cosa |
|---|---|---|
| Al arrancar (servidor) | `[DANTE-ABILITIES-SV] S54 Modulo de habilidades de Dante (Quick Swing + Wingbeat) cargado…` | Falta el `dante` del servidor (pero ya lo tienes en el repo). |
| Al morphear a Dante (cliente) | `[DANTE-ANIMATOR] … S54 externo activo … wingbeatPrepare:dataStorage, wingbeatLeap:dataStorage, wingbeatHit:dataStorage, …` | Si un estado dice `MUERTA(...)` o `(hermano)`, esa animación no cargó → abajo la prueba te dice cuál falla. |
| Al apuntar con Q, si la de preparación no carga | Una sola vez: `[DANTE-ANIMATOR] La animacion de 'wingbeatPrepare' todavia no esta disponible…` | Ese aviso = la id de ESA animación está tardando o muerta: re-súbela y pon su id. Solo sale 1 vez por estado. |
| Al pulsar E / Q | **Nada** que diga `[Abilities] Nativa sin cablear` | Cableado viejo (ya no deberías verlo: está en `ccfd53e`). |

### Prueba funcional (2 minutos)

1. **Puntería (Q)**: Dante debe quedarse en la **pose de preparación** todo el
   tiempo que apuntes (hasta ~2.8 s o hasta que hagas clic).
2. **Vuelo (clic)**: la animación de **lanzamiento** mientras vuelas (esta ya
   te salía bien).
3. **Golpe al EXE en el aire**: al impactar cambia a la animación de **golpe**
   y **se mantiene** (el rebote +100 te sube) **hasta tocar el suelo**. Ese es
   el comportamiento del original: la de golpe la corta el aterrizaje.
4. Quick Swing (E) sigue igual — no se tocó.

## 4. Cómo funcionan (resumen fiel al juego de origen)

- **Quick Swing (E)**: 0.1 s de preparación, caja 4×5×6 delante, 15 fotogramas.
  0.8 s de invulnerabilidad al pulsar. Solo entra cuando Wingbeat no está
  apuntando. Alternar: primera pulsación = tajo **2**, siguiente = **1**.
- **Wingbeat (Q)**: puntería hasta 666 fotogramas (~2.8 s) con animación de
  preparación; salto 80 (+20 vertical) con 0.1 s de espera antes del bucle de
  vuelo; invulnerable 0.5 s refrescados; al impactar a un EXE: aturde 3 s
  (1.5 s con más supervivientes), rebote +100 con 0.5 s de gracia y **Quick
  Swing a 0**. Termina al tocar suelo.
- **Daño**: ninguna de las dos quita vida; solo aturde (como en PursuitCore).
- Las teclas E/Q y los iconos son los nativos del personaje (customizables
  desde el panel **L**).

## 5. Pendientes que solo puedes hacer tú en Studio

1. **Animaciones**: publicadas ✔ y en `dataStorage.animations.dante`.
2. **Iconos**: `93128054651045` / `13456497554` son los de PursuitCore; si se
   ven en blanco, sube los tuyos.
3. `ALLOWED_SKILLS_PER_CHARACTER.dante = {"punch","block","speedBoost"}` es un
   default mío — edítalo a tu gusto.

## 6. Qué se verificó y qué NO

**Verificado en el entorno de pruebas**

- Banco de pruebas sobre los archivos reales con mocks de la API de Roblox:
  **386 comprobaciones, 0 fallos, 0 errores de runtime** (incluye el cableado
  ejecutado con el router real del juego, la física del salto y las nuevas
  pruebas de los 3 estados: animación tardía usada en la siguiente pulsación,
  pista de golpe con su bucle de asset intacto, y golpe sostenido hasta el
  "aterrizaje").
- Las pruebas nuevas se corrieron **contra tu repo actual (`ccfd53e`)** y
  fallan en los sitios exactos de tus 2 reportes (9 fallos: el bucle forzado,
  el préstamo permanente y el golpe sin relanzar). Las pruebas de los arreglos
  anteriores (pose T, duración del vuelo) pasan ahí — no rompo nada de lo ya
  corregido.
- Compilación Luau oficial del archivo entregado: sin errores.

**NO verificado (necesita una partida real)**

- El "feel" de las 3 animaciones contra un EXE en movimiento y la réplica de
  cooldowns a los iconos.

Si algo falla, mándame las líneas del Output que empiecen por `[DANTE-ANIMATOR]`
o `[Abilities]`, desde el momento de morphear.

## 7. Si algo sale mal (cómo volver atrás)

- **Solo esta corrección**: vuelve a pegar `DanteAnimator` de tu repo
  (`github.com/AmyRose21/src`, commit `ccfd53e`) — es el único archivo que
  cambia.
- Nada de esto toca la física ni el Hip del proxy: los fixes S43–S51 siguen
  exactamente igual.

_Hecho en la sesión 54 (4ª ronda) — CACHE.md §24.9-11 tiene el detalle técnico._
