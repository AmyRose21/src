# GUÍA DE INSTALACIÓN — SESIÓN 56 (S56)
# Dante: brazos en la preparación · cámara quieta estable · Trophy Control arreglado (peso, minis, cartas, estatuas) · lobby sin colisiones

> **Base**: `origin/main` = `1a30437` (tu repo con todo lo de S55). Verificado
> con un clon fresco el 2026-12-29 (sin cambios nuevos arriba mientras
> trabajaba). Este zip trae **solo los archivos modificados o creados**.

---

## Archivos del zip (5 de código + 3 documentos)

| Archivo del zip | Dónde se pega en Studio | Qué arregla |
|---|---|---|
| `StarterGui/client/DanteAnimator.client.luau` | StarterGui › client › **DanteAnimator** (LocalScript) | Brazos que se bajan en la preparación / brazos distintos en el lanzamiento |
| `Client/Camara de OM.client.luau` | StarterPlayer › StarterPlayerScripts › **Camara de OM** (LocalScript) — **carpeta distinta**, ya la conoces de v2‑v5 | Cámara quieta de Dante con altura estable |
| `Server/game/misc/GrabServer.server.luau` | ServerScriptService › game › misc › **GrabServer** (Script) | Trofeos sin peso ni colisión, hasta 6 minis, cambiar minis de sitio, estatuas que sí reciben animaciones, cartas |
| `StarterGui/client/GrabClient.client.luau` | StarterGui › client › **GrabClient** (LocalScript) | Lista «Guardados», tarjetas Mano/Minis/Trofeos, botones ⇄ Minis / ⟳ Rotar, poses para Minis y Trofeos |
| `Server/other/collisions.server.luau` | ServerScriptService › other › **collisions** (Script) | En el lobby los personajes no chocan entre sí (todos los rigs, también R15) |
| `GUIA_INSTALACION_S56.md`, `CACHE.md`, `LEARNING.md` | No se pegan en Studio | Documentación |

**Importante**: `GrabClient` nuevo necesita **también** el `GrabServer` nuevo
(el GUI manda acciones nuevas: `SwapMinis`, `RotateMinis`, `EquipCard`,
`SummonTrophy`, `ReleaseCard`). Pega los dos.

## 1. Dante — la parada ya no mueve el brazo dentro de la preparación

Tu sospecha era exacta: **la Idle tenía la misma prioridad que la
preparación**. La causa estaba en tu `dataStorage`: `stunned` usa **la misma
id que `idle`** (114242084724321), así que los dos estados comparten una sola
pista de animación, y al configurar `stunned` (prioridad Action) la pista
compartida de la parada **subía a Action**. La capa de preparación también era
Action → misma prioridad → Roblox no garantiza cuál gana y las mezcla → el
brazo seguía a la parada. El Hit se veía bien porque su base es la de caer
(esa sí estaba en Core).

Qué cambia en el animador:

| Regla | Antes | Ahora |
|---|---|---|
| Pista compartida por varios estados | Prioridad del último que la configurara (idle = **Action**) | La prioridad **más baja** de todos (idle = **Core**) |
| Preparación / lanzamiento / golpe | Action (empatado con la parada) | **Action2**, por encima de cualquier estado base |
| Lanzamiento (Wingbeat) | Forzado en bucle: se **repetía** durante el vuelo | Se reproduce **una vez**, como en el juego de origen (su bucle es el del asset) |
| Preparación y golpe (poses de 1 frame) | Agarre de bucle + re-lanzado | Igual (se mantienen) |

Comprueba en Output al morph a Dante:
`[DANTE-ANIMATOR] Animador EXTERNO de Dante S56 cargado …`. Si dice S55, el
archivo no se reemplazó.

## 2. Cámara quieta de Dante — también estable en altura

En el repo la cámara **conservaba** el arreglo de S51 (orbita desde la raíz,
sin seguir la cabeza). Como la cámara solo puede moverse con la raíz del
personaje, la v6 añade un **estabilizador de altura** para los personajes de
cámara quieta (Dante): en el suelo ignora el micro-rebote, suaviza los
cambios pequeños y sigue directos los saltos (escalones, saltos, teleport);
en el aire sigue a la raíz sin filtro. Los personajes TD no cambian nada.

Comprueba al entrar a un mapa OM con Dante, en Output, **una vez**:
`[OM-CAM] camara QUIETA para <tu personaje> (v6 · S56 …)` y al cargar:
`[OM-CAM] Camara de OM v6 (S56) cargada`.

> Si aun así vieras temblor, dime **cuándo**: parado o caminando, en mapa OM o
> en uno normal, y si sale esa línea de Output. Con eso sé si es la raíz o la
 cámara.

## 3. Trophy Control — lo que estaba roto y por qué

| Lo que reportaste | Causa (verificada en código) | Arreglo |
|---|---|---|
| «Su peso hace que mi personaje vuele; no debería tener peso ni colisionar» | Al agarrar en mano/minis el trofeo quedaba con `Massless = false` y `CanCollide = true`: pesaba en tu cuerpo y chocaba contigo | Todo trofeo cargado (mano, mini, costado, guardado) y las estatuas van **sin peso y sin colisión**; al liberar se restauran |
| «No puedo tener más de 2 en mini» | El servidor solo tenía 2 huecos (izq/der) y al llenarse **no hacía nada** en silencio | Hasta **6 minis** (hombros y sobre la cabeza). Al llenarse avisa «Máximo de minis (6)» |
| «Al guardar no aparece para seleccionar y sacar en trofeo» | El juego **oculta la mochila de Roblox** (`default.luau`), y «Guardar» crea una carta (Tool) en esa mochila → nunca se veía | Nueva sección **Guardados**: cada carta con **Trofeo** (estatua), **Mano** (sacar) y **Liberar** |
| «En trofeo no funciona ordenar animaciones» | Las estatuas no estaban en ninguna lista del servidor → «NoTargets» | Las estatuas se guardan en la sesión: bailes, pausa, seguir, stop, emojis y «Liberar todo» **también les llegan** |
| «Cuando son mini no puedo colocarlos a hacer animaciones» | El GUI solo ofrecía Izq/Der y no mostraba los minis | Botones de pose **Todos / Mano / Minis / Trofeos** (e Izq/Der aparte). Tarjetas con **todos** los nombres |
| «No puedo cambiar los minis de lugar izquierda y derecha» | No existía | Botones **⇄ Minis** (izquierda ↔ derecha) y **⟳ Rotar** (el último pasa a ser el primero) |
| «El buscador y muchas otras funciones no funcionan» | El identificador de poses (MarketplaceService) tiene el mismo código que la versión que sí te funcionaba; no encontré un fallo en él | Se mantiene; si sigue sin identificar, dime qué número pusiste y qué texto salió en la tarjeta |

También: el botón **Mini** sigue igual (el de la mano pasa a mini; sin nada en
la mano, el último mini vuelve a la mano).

## 4. Lobby: los personajes ya no chocan entre sí

El script `collisions` solo metía en el grupo «sin colisión» a los rigs **R6**
y solo una vez, al aparecer. Tú eres **R15**, y las piezas que aparecen
después tampoco entraban. Ahora: todos los personajes en el lobby, vigilando
las piezas que aparezcan después. En ronda no se toca nada (el morph sigue
poniendo su grupo `Player` con la fricción del TD).

Comprueba en Output del servidor: `[COLISIONES] S56: en el lobby los personajes no colisionan entre sí …`.

## 5. Verificación hecha (regla 6)

- Compilador oficial de Luau 0.680 (`luau-compile`): los 5 archivos compilan.
  `luau-analyze` sin avisos nuevos (solo el ruido de tipos de Roblox).
- Banco de pruebas sobre los **archivos reales** con un mock de Roblox (245
  comprobaciones, 0 fallos): animador 38 · cámara 59 · servidor de trofeos 87
  · GUI de trofeos 54 · colisiones 7. Cada banco **falla en el código
  anterior** en los puntos exactos de tu reporte (idle en Action, capa
  empatada, salto en bucle, trofeo con peso y colisión).
- No verificable aquí (necesita el juego en marcha): el aspecto real de los
  minis sobre la cabeza, la fluidez de la cámara y la interacción con las
  animaciones de las víctimas cuando su propio cliente anima su personaje.
