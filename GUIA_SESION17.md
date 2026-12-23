# Guía de instalación — Sesión 17: "Dante sigue sin poder moverse" (encontrado y arreglado)

## 1. Qué estaba pasando de verdad (causa raíz, probada en el código)

Tus capturas de consola eran el mapa del tesoro: los 6 avisos de **"Infinite
yield possible"** (`torso`, `arm1`, `leg1`...) y el error rojo de `intro:180`
apuntaban exactamente al asesino.

**El culpable principal:** `playerSounds/init.luau` línea 28 hace
`WaitForChild("leg1")` **sin timeout**. Ese script se llama desde el
callback "morphed" del animator (`animator/init.luau` línea 161). Dante es un
rig R15 anidado → **nunca tiene carpetas R6 "leg1"/"leg2"** → esa espera se
cuelga PARA SIEMPRE → **todo lo que viene después en ese callback muere en
silencio**, y justo después venía lo más importante del juego:

| Línea del animator | Qué se perdía para Dante |
|---|---|
| 172-175 | `movement.setMovementAttributes` — **EL controlador de movimiento** (WalkSpeed, canMove, canJump, correr con Shift) y `setRunningMechanic` (el sprint) |
| 162-190 | Atajos, efectos de correr, sonidos, FOV de carrera |
| 335+ | Todas las conexiones de animación/estado |

Resultado: Dante recibía la velocidad una única vez (línea 65) y **cero
gestión y cero protección después**. Cualquier cosa que le pusiera el
WalkSpeed en 0 (o un PlatformStand atascado, o una parte del rig anclada) lo
dejaba clavado para siempre — "como anclado", exactamente como lo describiste.
Los otros 5 avisos eran cuelgues paralelos del mismo tipo (cada uno mataba su
propio sistema: agua/ahogo, escudos, inclinación, HUD de habilidades).

El error rojo de `intro:180` era otra pieza: a Dante le faltaba su entrada en
la tabla de tips → `#tips` explotaba (nil).

## 2. Qué se corrigió (11 archivos, en 4 capas de defensa)

**Capa 1 — Desatascar la cadena (EL fix):**
- `playerSounds/init.luau`: leg1/leg2 ahora se buscan con timeout corto (2 s)
  y sigue sin sonidos de pies si no existen. **El cableado completo del
  animator ahora termina de correr para Dante** → movimiento, sprint,
  canMove y saltos gestionados como el resto.

**Capa 2 — Blindar el cliente:**
- `animator/init.luau`: piso de seguridad de velocidad (1 Hz): si ALGO deja
  el WalkSpeed de un PursuitCore en 0 sin que canMove/downed/dead/stunned lo
  pida → lo restaura. Está del lado del cliente porque el intro congela con
  `canMove` (que solo el cliente puede leer) — así el piso **respeta** el
  congelado del intro.
- `mechanics.luau` (4 puntos), `headRotation/init.luau`, `default.luau`
  (inclinación) y `abilities/init.luau`: todas las esperas de partes R6 ahora
  llevan timeout + salida limpia. Bonus: el sistema de **agua/ahogo ahora sí
  se conecta para Dante** (antes moría antes de cablearse).

**Capa 3 — Blindar el servidor (el puente, AMBAS ediciones:**
`pursuitBridge.luau` único y carpeta `pursuitBridge/pursuitCharacter.luau`):
- Al hacer attach: el proxy arranca **descongelado** (PlatformStand=false,
  Sit=false, WalkSpeed restaurado si venía en 0).
- El estado Physics del rig (titere) se **re-fuerza solo** si algo lo
  despierta (aterrizajes, scripts copiados) — la pelea de humanoides de la
  Sesión 16 no puede volver.
- **Guardián de movimiento** (1 Hz, solo PursuitCore): libera PlatformStand /
  Sit atascados y desancla partes del rig que alguien haya vuelto a anclar.
  Respeta TODOS los estados legítimos: downed/stunned/dead/knocked/grabbed/
  ragdolled, y si el juego ancló al personaje a propósito (tortura, Requiem,
  KingCrimson) no toca NADA. Cada corrección avisa en consola.
- `morphs.server.luau`: si venías jugando a Dante y re-seleccionás un
  personaje TD (force-select), el tag "pursuitcore" se limpia para que el
  RigConverter trate al nuevo personaje como TD normal.

**Capa 4 — Lo cosmético/datos:**
- `intro/shortcuts.luau`: tips de Dante (Quick Swing / Wingbeat / LMS) → se
  arregla el error rojo de `intro:180` y sus tips aparecen en el intro. Además
  el test funcional descubrió que **sallyspect, vanilla, fiona, maria,
  whisper, tangle y lilac TAMPOCO tenían tips** (el mismo error rojo les
  explotaba a ellos hoy, bug preexistente): `requestTips` ahora devuelve tips
  genéricos para cualquier personaje sin entrada — 26/26 cubiertos.
- `dataStorage.luau`: 4º placeholder en `run` (la tabla TD lee run[1..4]).

## 3. Instalación (5 minutos)

Reemplazá los 11 archivos del zip en sus rutas de siempre (las 3 primeras son
el puente — **aplicá la edición que uses: si tenés el ModuleScript único
`pursuitBridge`, ese; si tenés la carpeta, el de la carpeta**; ideal: ambos
como están en el zip):

1. `Server/game/misc/pursuitBridge.luau` (ModuleScript único)
2. `Server/game/misc/pursuitBridge/pursuitCharacter.luau` (edición carpeta)
3. `Server/game/morphs.server.luau`
4. `StarterGui/client/animator/init.luau`
5. `StarterGui/client/animator/playerSounds/init.luau`
6. `StarterGui/client/secondary/mechanics.luau`
7. `StarterGui/client/secondary/headRotation/init.luau`
8. `StarterGui/client/abilities/init.luau`
9. `StarterGui/client/default.luau`
10. `StarterGui/client/secondary/intro/shortcuts.luau`
11. `StarterGui/client/dataStorage.luau`

## 4. Prueba de aceptación (en orden)

1. **Arranque**: consola del servidor sin ningún warn rojo `[PursuitCore]`.
2. **Seleccioná a Dante** y esperá 3 segundos → DEBE aparecer esta línea:
   `[PursuitCore] Diagnóstico de movimiento de Dante: WalkSpeed=16.0 |
   PlatformStand=false | Sit=false | HRP del proxy anclado=false | partes
   del rig ancladas=0 | vida=100`
3. **Movete (WASD)** en la selección: camina. **Shift**: corre a 30.
4. **Empieza la ronda**: seguí moviéndote. Durante el intro te congelás como
   todos (normal) y al pasar el intro volvés a poder moverte.
5. **Consola (F9)**: CERO avisos de infinite yield (los de torso, arm1, leg1,
   headRotation, playerSounds, default y abilities desaparecieron todos) y
   sin el error rojo del intro.
6. **Fin de ronda**: Dante se resetea como el resto (S16 sigue intacto).
7. Jugá una ronda con un personaje TD (Amy/Sonic) para confirmar que todo
   sigue igual para ellos.

## 5. Si TODAVÍA no se puede mover (protocolo)

Copiame en el próximo chat: (a) la línea completa del **"Diagnóstico de
movimiento"**, (b) cualquier warn de **"Guardián de movimiento"** o **"Piso de
velocidad"** que aparezca, y (c) qué pasa con un personaje TD en la misma
partida. Con (a) ya sé exactamente qué estado lo está trabando.

Último sospechoso que NO puedo ver desde el repo: tu copia de
`ReplicatedStorage.CharacterMovesets.InputControl` (nunca llegó en ningún
dump). Si el congelamiento sobrevive a esta sesión, pegame su
`init.client.luau` en el chat — si adentro hace algo como desactivar el
ControlModule (los controles por defecto de Roblox), ese sería el culpable
final y lo parchearíamos en 1 línea.

## 6. Rollback

Cada capa es independiente: (1) el piso de velocidad del animator es un bloque
`[SESION 17]` autocontenido; (2) el guardián del puente es otro bloque
`[SESION 17]` dentro del attach; (3) los guards de los scripts cliente son
reemplazos 1:1 de las líneas WaitForChild. Revertí el archivo completo desde
GitHub (commit 2319aba) y listo.
