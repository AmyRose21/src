# DÓNDE SE MANEJA LA ANIMACIÓN DE DANTE — explicación completa

> Repo: https://github.com/AmyRose21/src · explicación revisada en la sesión 49
> (2026-12-29), sobre el código de la versión **S49** de los scripts de Dante.
> Todas las líneas citadas fueron comprobadas una por una con un test
> automático (`scripts/test_s49.py`).
> Documento hermano en inglés: `CACHE.md` §18 y §19 (índice técnico).

---

## 1. La respuesta corta

La animación de Dante **no vive en un solo archivo**. Son **3 archivos
principales** que trabajan en cadena, y cada uno responde a una pregunta
distinta:

| # | Pregunta | Archivo | Dónde va en Studio |
|---|---|---|---|
| 1 | **¿QUIÉN anima?** (el motor que reproduce las animaciones en el cuerpo de Dante) | `StarterGui/client/DanteAnimator.client.luau` | `StarterGui > client > DanteAnimator` (LocalScript) |
| 2 | **¿QUÉ animaciones?** (los IDs de cada animación) | `StarterGui/client/dataStorage.luau` → tabla `animations.dante` | `StarterGui > client > dataStorage` (ModuleScript) |
| 3 | **¿CÓMO LLEGA el cuerpo al jugador?** (el morph que mete el rig de Dante dentro del personaje) | `Server/game/morphs.server.luau` (bloque ATTACH) | `ServerScriptService > game > morphs` (Script) |

Y hay un **respaldo** del motor, por si algún día el rig trae su propio
animador pegado dentro:

| Archivo | Rol |
|---|---|
| `Workspace/characters/Dante/DanteAnimate.client.luau` | Animador **interno** (S46). Va pegado DENTRO del rig como hijo llamado `DanteAnimate`. Es opcional: si existe y funciona, el externo se retira. No recibió los cambios de salto de S49. |

**Regla práctica para ti:**
- ¿Quieres **cambiar una animación** de Dante (idle, walk, run, salto…)?
  → Editas **solo** `dataStorage` (tabla `animations.dante`).
- ¿Quieres **cambiar cuándo se reproduce** cada animación (por ejemplo, añadir
  un estado nuevo)?
  → Editas **solo** `DanteAnimator`.
- El `morphs` **no se toca** para nada de animación.

---

## 2. El flujo completo (paso a paso)

```
  PANTALLA DE SELECCIÓN
        │  el jugador elige "dante"
        ▼
  Server/game/morphs.server.luau  (SERVIDOR)
        │  1. Busca el rig R15 de Dante (Workspace.characters.Dante,
        │     que al arrancar el juego se mueve a ServerStorage.characters)
        │  2. Lo clona y lo nombra "DanteRig"
        │  3. Le pone al personaje el tag "dante"
        │  4. Mete el rig DENTRO del personaje del jugador y lo suelda
        │  5. Vuelve invisible al avatar del jugador (el "proxy")
        ▼
  El personaje ahora = avatar INVISIBLE (física) + DanteRig VISIBLE (cuerpo)
        │
        ▼
  StarterGui/client/DanteAnimator.client.luau  (CLIENTE)
        │  6. Ve el tag "dante" en tu personaje
        │  7. Espera a que aparezca el hijo "DanteRig"
        │  8. Busca el Humanoid y el Animator del rig
        │  9. Pide los IDs:  dataStorage.animations.dante
        │ 10. Carga una pista (AnimationTrack) por cada estado
        │ 11. Cada 0.1 s mira qué está haciendo el personaje y
        │     reproduce la animación que corresponde. Los SALTOS además
        │     se detectan en el instante en que ocurren (S49)
        ▼
  Dante se mueve, salta, cae, corre… animado
```

**Idea clave (arquitectura "proxy"):** la física del juego la lleva el
avatar invisible del jugador; el cuerpo de Dante es solo lo que **se ve**.
El `DanteAnimator` **lee** el estado del avatar invisible (corriendo,
saltando, cayendo, aturdido, muerto…) y **reproduce** en el cuerpo visible de
Dante la animación que corresponde a ese estado. Nunca escribe nada en la
física.

---

## 3. Archivo por archivo

### 3.1 LOS 3 PRINCIPALES

#### A) `StarterGui/client/DanteAnimator.client.luau` — EL MOTOR (S49)

LocalScript de 963 líneas. Es **el que anima a Dante**. Mapa interno:

| Líneas | Qué hace esa parte |
|---|---|
| 1–70 | Explicación del script (comentarios) |
| 86–97 | `DEFAULT_IDS`: los IDs de respaldo si dataStorage no se puede leer (casi todos son los que tú subiste; `crawl` y `downed` son los viejos) |
| 103 | `JUMP_MIN_TIME = 0.3`: tiempo mínimo en pantalla de la animación de salto normal **(S49)** |
| 106–108 | `FADE_IN`: fundido de entrada por estado; el salto entra en 0.05 s **(S49)** |
| 112–115 | `STATE_KEYS`: los 10 estados que maneja: `idle, walk, run, jump, fall, crawl, downed, die, stunned, grabbed` |
| 117–127 | `FALLBACK_STATE`: si un estado no tiene animación válida, cuál usa en su lugar (p. ej. `run → walk`, `walk → idle`). Así **nunca** queda en pose T |
| 129–140 | `TRACK_PRIORITY`: prioridad de cada pista (Core para movimiento, Action para downed/muerte/stun) |
| 143–145 | `DRAWER_ALIASES`: nombres alternativos de los cajones viejos del rig |
| 150–189 | `animationIdFromDrawer`: lee un ID desde los "cajones" viejos del rig (formatos del dump original) |
| **231–267** | **`harvestDataStorage`**: **AQUÍ LEE TU TABLA** `animations.dante` (línea 250: `requestAsset("animations", "dante")`) |
| 269–285 | `harvestDrawers`: lee los cajones `Animate_Drawers` / `Animate` del rig (2ª fuente de IDs) |
| 288–297 | `buildSessionCandidates`: arma la lista de candidatos por estado, en orden: dataStorage → cajones → DEFAULT_IDS |
| 300–320 | `loadTrack`: `LoadAnimation` en el Animator del rig, con caché |
| 322–336 | `pickTracks`: elige el primer candidato que carga, para cada estado |
| 344–355 | `resolveLiveFallback`: busca un estado "hermano" con animación viva |
| 357–416 | `validateTracks`: detecta IDs muertos (pista con `Length == 0`) y los cambia en caliente por el siguiente candidato vivo |
| 418–436 | `reportSummary`: imprime en consola `[DANTE-ANIMATOR] S49 externo activo … idle:dataStorage, walk:dataStorage, …` |
| 441–464 | `findProxyCharacter` / `refreshProxyMode`: encuentra el avatar invisible y lee sus stats |
| 466–482 | `setCurrentState`: para la animación anterior y reproduce la nueva; publica `rig.DanteAnimState` |
| 486–494 | `horizontalSpeed`: velocidad real del personaje en el suelo |
| 499–507 | `isReallyRunning`: "de verdad corriendo" = sprint activado **y** velocidad por encima de caminar + 4 **(S49)** |
| 510–513 | `noteJump`: registra el instante de un salto **(S49)** |
| **515–600** | **`computeState`**: el cerebro. Decide qué estado corresponde ahora (ver §4) |
| 604–614 | `refreshCurrentTrack`: cambio en caliente tras revalidar IDs |
| 621–637 | `onProxyStateChanged`: reacciona al EVENTO de salto del Humanoid en el mismo instante **(S49)** |
| 641–658 | `bindProxyState`: mantiene conectado el evento anterior al avatar invisible **(S49)** |
| 664–718 | Bucle `Heartbeat`: corre todo lo anterior 10 veces por segundo; reintenta leer dataStorage hasta 15 s; re-valida IDs a los 2.5 s y 6 s |
| 722–749 | `stopSession`: limpieza al perder el rig |
| 751–873 | `startSession`: montaje de cada rig (espera Humanoid/Animator, convivencia con el animador interno, publica `rig.DanteAnimateBuild = "S49-ext"`) |
| 878–918 | Vigila tu personaje: tag "dante" → busca el hijo "DanteRig" (hasta 45 s) |
| 934–961 | Vigila el **"dante dummy"** de la pantalla de selección y le anima la parada desde fuera |

#### B) `StarterGui/client/dataStorage.luau` — LOS IDs

Tabla `animations.dante`, **líneas 1426–1442**:

```lua
dante = {
    idle = { 114242084724321, 114242084724321, 114242084724321 },
    walk = { 119704731157430, 119704731157430, 119704731157430 },
    run = { 73157125998404, 73157125998404, 73157125998404, 73157125998404 },
    jump = { 103691164485421 },
    fall = { 130153371373870 },
    land = { 0 },
    grabbed = { 104708347226899 },
    downed = { 140045885855455, 71615767369070 },
    dead = { 90560338106849 },
    stunned = { 114242084724321 },
    hallucinating = { 75783412643676 }
}
```

**Las animaciones originales de Dante están dentro de tu juego** (lo confirmó
el volcado del modelo): en `ServerStorage > RBX_ANIMSAVES > dante` están
`dante_idle`, `dante_walk`, `dante_runwip`, `dantejump`, `dantefall`,
`dante_DIE`, `dante_downidle`, `wingbeatprepare`, `wingbeatleap`,
`wingbeathit`, `swing1`, `swing2` y una de escalar. Las que ya publicaste
son las que tienes en la tabla. La que falta publicar es **`dante_downidle`**
(la de tirado en el suelo): publícala igual que las demás y pon su ID en la
clave `downed` (las dos posiciones). Así desaparece el aviso `MUERTA` de
esa animación. No existe una animación aparte de arrastrarse.

Otras partes de este archivo relacionadas con Dante (no son animación):
`characters.names`/`survivors` (líneas 29, 37), stats de velocidad
(línea 96), iconos (284, 334, 384, 437), auto-reporte de versión
(1605–1626). Funciones que usa el animador: `requestAsset` (línea 1488) y
`createAnimation` (línea 1580).

#### C) `Server/game/morphs.server.luau` — EL MORPH

| Líneas | Qué hace |
|---|---|
| 44 | `"dante"` en la lista `characterNames` |
| 233 | `resolveDanteRig()`: encuentra el rig (Model "Dante"/"dante" con Humanoid, o contenedor "Dante" con un `StarterCharacter` dentro) |
| 254 | `findDanteAnimateTemplate()`: busca una plantilla `DanteAnimate` para clonarla dentro del rig (respaldo del animador interno) |
| 367–377 | Clona el rig al seleccionar a Dante |
| 454–522 | Bloque ATTACH: normaliza los stats (walk 16 / run 30 / salto 60) y pone los tags `"dante"` + `"morphed"` |
| **524–548** | **[2] Animate**: el `Animate` viejo del rig se renombra a `Animate_Drawers` y se **desactiva**; si el rig trae un `DanteAnimate` lo activa, y si no, intenta clonar la plantilla |
| 550–572 | [3] Todas las partes del rig con `CanCollide = false`, `Massless` y sin anclar (solo el HRP del avatar invisible colisiona) |
| 574–621 | [4] El Humanoid del rig se pone en modo "títere" (estado Physics, no pelea con el del avatar) |
| 624–630 | [5] Mete el rig dentro del personaje como `"DanteRig"` y lo suelda (`NativeRigWeld`) |
| 661–688 | [7] Calcula la altura del proxy para que los pies de Dante toquen el piso |

### 3.2 ARCHIVOS DE APOYO (tocar solo si sabes lo que haces)

| Archivo | Líneas | Rol en la animación |
|---|---|---|
| `StarterGui/client/DanteMovementDebug.client.luau` | 113, 533–580, 1081–1105 | Panel F8. La fila **"Anim"** muestra `estado · S49-ext`. Desde S49 también desactiva en el cliente cualquier colisión que el motor le devuelva al cuerpo de Dante (ver §9) |
| `StarterGui/client/animator/animationTables.luau` | 41–46 y 107–108 | Animador **del juego** (para el avatar invisible). Guardia S46: como tu tabla trae `land = { 0 }`, este guardia evita que se cree una pista de aterrizaje muerta |
| `Server/global/RigConverter.server.luau` | 49–71 | No anima, pero **protege el cuerpo**: el juego destruye rigs R15 y este bypass evita que destruya el de Dante |
| `StarterGui/client/selection/init.luau` | 183, 242–265 | Clona el **"dante dummy"** a Workspace para la pantalla de selección; luego el DanteAnimator lo anima |
| `StarterGui/client/DanteInstallCheck.client.luau` | 122–126 | Diagnóstico al entrar: avisa si falta `animations.dante` en el dataStorage |
| `StarterGui/client/animator/init.luau` | 15–18, 61–79, 231–240 | Animador **general** del juego. Anima al avatar invisible (proxy), **no** al cuerpo de Dante. Sus saltos (líneas 231–240) son la referencia que copió S49 |

### 3.3 LO QUE **NO** ANIMA A DANTE (confusiones frecuentes)

- `StarterGui/client/animator/init.luau` y compañía: animan al avatar
  invisible. No tocan el cuerpo de Dante.
- `ReplicatedStorage/dummies/selection/dante dummy/Animate.client.luau`:
  es un stub vacío del dump (`-- Decompiling is disabled`). **No hace nada.**
  El dummy lo anima el DanteAnimator desde fuera.
- El `Animate` viejo que venía dentro del rig: el morph lo renombra a
  `Animate_Drawers` y lo apaga. Pegar código ahí **no sirve** (fue la causa
  del fallo de S46). En tu modelo ese script está **vacío** (solo dos
  comentarios de la herramienta que copió el juego), así que no trae
  animaciones: la única fuente real de IDs es la tabla de `dataStorage`.

---

## 4. Los 10 estados y cuándo se activan

Definidos en `computeState` (DanteAnimator, líneas 515–600). Se evalúan en
este orden; gana el primero que se cumple:

| Prioridad | Estado | Cuándo |
|---|---|---|
| 1 | `die` | El personaje tiene el tag `dead` o salud ≤ 0 |
| 2 | `crawl` | Tag `downed` **y** el jugador se está moviendo |
| 3 | `downed` | Tag `downed` sin movimiento |
| 4 | `stunned` | Tag `stunned` (si hay pista de stun; si no, `idle`) |
| 5 | `grabbed` | Tag `grabbed` (si hay pista; si no, `idle`) |
| 6 | `fall` | En el aire **sin** ser un salto normal en curso |
| 7 | `fall` | Saltando **corriendo** (sprint activado y velocidad real de carrera) — **S49** |
| 8 | `jump` | Saltando normal; se mantiene al menos 0.3 s aunque el salto sea corto — **S49** |
| 9 | `walk` | Escalando o nadando |
| 10 | `run` | Con movimiento, si `isRunning` o velocidad > velocidad de caminar + 4 |
| 11 | `walk` | Con movimiento normal |
| 12 | `idle` | Sin movimiento |

Rig "suelto" (el dummy de selección): siempre `idle`.

**Cómo funcionan los saltos desde S49:**

- **Salto normal → `jump`.** El animador reacciona al evento de salto en el
  mismo instante (función `onProxyStateChanged`), con fundido de 0.05 s, y
  mantiene la animación un mínimo de 0.3 s (`JUMP_MIN_TIME`). Antes miraba
  el estado solo 10 veces por segundo con un fundido de 0.15 s, y un salto
  corto se cambiaba a `fall` antes de verse.
- **Salto corriendo → `fall`.** Ya no existe una animación propia de
  salto-corriendo. Para que cuente como "corriendo" tiene que estar el sprint
  activado **y** moverte de verdad a velocidad de carrera
  (`isReallyRunning`). Antes bastaba con tener Shift apretado (o el sprint en
  modo alternado) estando parado, y un salto normal salía como salto de
  carrera.

---

## 5. Cómo cambiar o añadir una animación

1. Abre `StarterGui > client > dataStorage` y baja hasta `dante = {` dentro
   de `animations` (línea 1426).
2. Cambia el ID que quieras. **Pon el mismo número en todas las posiciones**
   de la misma clave (así está hoy: `idle = { X, X, X }`). El DanteAnimator
   solo usa la **primera** posición de cada clave; el animador general del
   juego usa la 1ª y, para el sprint del avatar invisible, la 2ª de `run`.
3. Publica el cambio. Al volver a entrar y morphar a Dante, la consola
   imprime `[DANTE-ANIMATOR] S49 externo activo …` con el resumen.

**Equivalencia entre tu tabla y los estados:**

| Clave en dataStorage | Estado en el cuerpo de Dante |
|---|---|
| `idle[1]` | idle |
| `walk[1]` | walk |
| `run[1]` | run |
| `jump[1]` | jump |
| `fall[1]` | fall (también en el salto corriendo) |
| `downed[1]` | downed (tumbado) |
| `downed[2]` | crawl (arrastrándose) |
| `dead[1]` | die |
| `stunned[1]` | stunned |
| `grabbed[1]` | grabbed |
| `land` | No la usa el cuerpo de Dante (solo el avatar invisible; con `0` usa la genérica del juego) |
| `hallucinating` | No la usa el cuerpo de Dante |
| `sprintJump` | **S49 la ignora** (si existe en tu copia no pasa nada; el salto corriendo siempre usa `fall`) |

**Muy importante — de quién es la animación:** Roblox solo reproduce en tu
juego las animaciones subidas por **el dueño del juego** (o que él haya
compartido). Si pones un ID de otra persona, Roblox "lo carga" pero la pista
queda con duración 0 y no se ve nada. El DanteAnimator lo detecta a los
2.5 s y 6 s, lo marca en el resumen de consola como `MUERTA(id)` y usa
automáticamente otra animación hermana mientras tanto. Los IDs de `downed[1]` y `downed[2]`
(`140045885855455` y `71615767369070`) son **del juego viejo PursuitCore**: el propio
script los marca como "no carga aquí" (líneas 92–93 del DanteAnimator) y el
registro de sesiones anteriores los da por muertos. Mientras no los vuelvas a
subir con tu cuenta, Dante usa la animación hermana para esos estados.

---

## 6. Por qué hay dos animadores (externo e interno)

- **Externo** (`StarterGui/client/DanteAnimator.client.luau`, S49): vive en
  StarterGui y **encuentra el rig solo**. Es el que tienes que tener
  instalado. No hay que pegar nada dentro del rig.
- **Interno** (`Workspace/characters/Dante/DanteAnimate.client.luau`, S46):
  va pegado dentro del rig. Se dejó como respaldo porque en S46 fue difícil
  de instalar (había que pegarlo en un sitio exacto y el morph apagaba el
  script si se pegaba en el `Animate` viejo). No tiene los cambios de salto
  de S49: si algún día lo instalas, el externo se retira y los saltos
  volverían al comportamiento viejo.
- **Regla de convivencia** (DanteAnimator, dentro de `startSession`): nunca
  animan los dos a la vez. Si el interno existe, es LocalScript y funciona
  (publica `DanteAnimateBuild = "S46"`), el externo se retira. Si el interno
  está viejo o roto, el externo lo apaga y toma el mando.

---

## 7. Cómo saber si está funcionando (diagnóstico)

| Dónde | Qué debe aparecer |
|---|---|
| Consola (F9), al entrar | `[DANTE-ANIMATOR] Animador EXTERNO de Dante S49 cargado…` |
| Consola, al morphar | `[DANTE-ANIMATOR] S49 externo activo (jugador TU_NOMBRE). idle:dataStorage, walk:dataStorage, …` |
| Panel F8, fila **Anim** | `idle · S49-ext` (o el estado actual · S49-ext) |
| Consola, resumen con `MUERTA(id)` | El estado marcado tiene un ID que no es jugable en este juego (subido por otro dueño). El aviso de al lado dice qué animación se usa mientras tanto. Solución: volver a subir esa animación con tu cuenta y poner el nuevo ID en dataStorage |
| Consola, `COLISION ON en parte del rig '…' -> desactivada en cliente [S49]` | El motor intentó darle colisión al cuerpo de Dante y el script la quitó. Si este aviso aparece al caminar o en escalones, esa era la causa del movimiento lateral y de los tropiezos |

Si el panel dice **"SIN ANIMADOR"**: falta el LocalScript `DanteAnimator`
dentro de `StarterGui > client` (o está con otro nombre / otro tipo).
Si el resumen dice `cajon` o `default` en vez de `dataStorage`: el
dataStorage del cliente está viejo o no tiene la entrada `animations.dante`.

---

## 8. Lo que NO está en el repo (vive solo en Studio)

- **El rig de Dante** (los MeshParts R15, su Humanoid, las juntas Motor6D,
  la cola, las alas, el hacha): en Studio, en `Workspace.characters.Dante`
  (al arrancar el juego, `morphs` mueve esa carpeta a
  `ServerStorage.characters`). Por eso el repo no puede verlo.
- **Las animaciones en sí** (los archivos subidos a Roblox): el repo solo
  guarda sus IDs.
- **"dante dummy"** (el modelo del preview): solo está en el repo su script
  stub vacío; el modelo real está en
  `ReplicatedStorage > dummies > selection > dante dummy` en Studio.

## 9. El cuerpo de Dante y la física (movimiento lateral y escalones)

Dante funciona distinto a un personaje normal de TD:

- Un personaje normal de TD es **tu avatar** con piezas cosméticas soldadas.
  La física la lleva el avatar.
- Dante es **tu avatar invisible** (el "proxy", que lleva la física) **más un
  modelo R15 completo soldado dentro** (el cuerpo que se ve, con su propio
  Humanoid en modo "títere").

Por eso, lo único que debe tocar el suelo y los escalones es la "caja" invisible
del avatar (`HumanoidRootPart`). El cuerpo visible de Dante va **sin colisión**:
el servidor (`morphs.server.luau`, líneas 550–572) ya desactiva la colisión de
todas sus partes.

**Qué pasaba:** el motor de Roblox puede volver a activar la colisión de las
extremidades de un Humanoid **en el cliente**, que es quien simula tu
personaje. El servidor no ve esos cambios, y hasta S47 el panel de debug
**solo avisaba** sin corregir. Si una pierna o un pie de Dante quedaba con
colisión, rozaba el suelo a cada paso (pequeño desplazamiento lateral) y se
atascaba en el borde de los escalones (inclinaciones y deslizamiento lento).

**Qué hace S49** (`DanteMovementDebug.client.luau`, líneas 533–580): desactiva
en el acto, en el cliente, cualquier colisión que aparezca en una parte del
cuerpo de Dante, y además revisa todas las partes una vez por frame antes de
cada paso de física.

**Sobre el "hip":** el número de altura que ves en el panel (1.7 en tu rig) es
la altura del **avatar invisible**, calculado para que los pies de Dante
toquen el piso (`morphs.server.luau`, líneas 661–688). El cuerpo de Dante
conserva su propio valor (2.2). Subir ese número no arregla un cuerpo que
roza el suelo: lo que lo arregla es que el cuerpo no tenga colisión.

**Cómo confirmarlo:** camina y sube escalones con el panel F8 abierto.
- Si aparece el aviso `COLISION ON en parte del rig '…' -> desactivada en
  cliente [S49]`, el motor estaba dándole colisión al cuerpo y esa era la
  causa; el aviso dice que ya se corrigió.
- Si el movimiento lateral sigue igual **sin** ese aviso, el balanceo viene de
  la propia animación de caminar (mueve la cadera) y no de la física.

---

## 10. Ficha del modelo real de Dante (según el volcado de Studio)

Datos que diste del modelo `Workspace.characters.dante` y lo que significan
para el juego:

| Dato del modelo | Qué significa |
|---|---|
| `HumanoidRootPart` con `Anchored = true` | Normal en modo edición. Al arrancar la partida el morph lo desancla junto con todas las piezas del cuerpo (`morphs.server.luau`, línea 560) |
| `Animate` vacío | Era la causa de la pose en T en el modelo original. En el juego ya no hace falta: anima `DanteAnimator` desde fuera |
| `Hurtbox` 3x6x3 con colisión | En la partida el morph le quita la colisión (línea 639); solo sirve para que los ataques puedan detectarte |
| `HipHeight = 2.2` | El juego usa este número tal cual para calcular la altura del avatar invisible: `2.2 + mitad del alto de la raíz (0.96 / 2)` = pies a 2.68 del centro de la raíz. Si el número del modelo es corto para las piernas reales, el cuerpo se ve hundido |
| Piernas: muslo 1.49 de alto, canilla 2.34 de alto | Son mucho más altos que lo que sugiere un `HipHeight` de 2.2. Puede ser porque las piernas van dobladas o inclinadas (la caja de la malla mide el largo de la pieza, no cuánto baja). Hay que medirlo (ver abajo) |
| `Stats` dentro del modelo (WalkSpeed 16, RunSpeed 30, Wingbeat, Quick Swing) | Es el sistema del juego viejo. El juego no lo usa: lee sus propias stats del jugador |
| Sonidos `Leap`, `Indicator`, pasos | Del juego viejo; el juego no los reproduce |
| `UsernameLabel` sobre la cabeza | Etiqueta de nombre del juego viejo. Si ves un nombre flotando sobre Dante, es esto |
| Animaciones en `RBX_ANIMSAVES.dante` | Las animaciones originales, guardadas dentro del juego. Publicar `dante_downidle` arregla la animación muerta de `downed` |

**Medir el hip real (10 segundos en Studio):** pega esto en la barra de
comandos de Studio (View > Command Bar) con el juego cerrado en edición:

```lua
local carpeta = workspace:FindFirstChild("characters")
local rig = carpeta and (carpeta:FindFirstChild("dante") or carpeta:FindFirstChild("Dante"))
local raiz = rig and rig:FindFirstChild("HumanoidRootPart", true)
local humano = rig and rig:FindFirstChildOfClass("Humanoid")
if not (rig and raiz and humano) then
	print("No encontre Workspace.characters.dante con Humanoid y HumanoidRootPart")
else
	local masBajo = math.huge
	for _, p in ipairs(rig:GetDescendants()) do
		local nombre = string.lower(p.Name)
		if p:IsA("BasePart") and (string.find(nombre, "leg") or string.find(nombre, "foot")) then
			for x = -1, 1, 2 do
				for y = -1, 1, 2 do
					for z = -1, 1, 2 do
						local esquina = p.CFrame * CFrame.new(x * p.Size.X / 2, y * p.Size.Y / 2, z * p.Size.Z / 2)
						if esquina.Position.Y < masBajo then
							masBajo = esquina.Position.Y
						end
					end
				end
			end
		end
	end
	print(string.format("HipHeight del modelo: %.2f", humano.HipHeight))
	print(string.format("HipHeight real medido: %.2f", raiz.Position.Y - masBajo - raiz.Size.Y / 2))
end
```

- Si el número medido es **parecido a 2.2**, el hip del modelo está bien y el
  cuerpo no se hunde: el problema de movimiento lateral viene de otro lado.
- Si el número medido es **mayor**, ese es el motivo de que el hip "no
  alcance". Selecciona el Humanoid del modelo y ponle en `HipHeight` el
  número medido, luego guarda. No hay que tocar ningún script: el juego
  calcula la altura del avatar invisible a partir del `HipHeight` del
  modelo cada vez que te conviertes en Dante.

---

La guía de instalación de la versión actual es `GUIA_INSTALACION_S49.md`.
