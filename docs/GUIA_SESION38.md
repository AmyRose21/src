# GUIA SESION 38 — PURSUITCORE FUERA: DANTE NATIVO DEL TD

Decisión del usuario: el personaje Dante pasa a ser NATIVO del TD y el
sistema PursuitCore (37 sesiones de puente) se retira del proyecto. Sus 2
habilidades se re-implementan con los sistemas PROPIOS del TD.

## Qué se creó (port nativo)

| Archivo | Qué es |
|---|---|
| `Server/game/abilities/dante.luau` | Módulo server estilo knuckles.luau: `quickSwing` (stun escalado stacks/LMS 2, knockback 25, IFrames 0.8 via tag "invincibility", cooldown 22 → MITAD si víctima es exe/minion), `wingbeatStart/End/Hit` (tag "flying", invulnerable volando, golpe aéreo stun 1.5→3 solo-LMS, gira al cliente con "wingbeatFace"). |
| `Server/game/misc/danteAnimator.server.luau` | Driver de locomoción del rig R15 anidado (port del pursuitAnimate): idle/walk/run/jump/fall/die/downed por sampler 10 Hz — sin esto Dante queda en T-pose. |
| `StarterGui/client/abilities/abilityBasics/dante/init.luau` | Orquestador (patrón knuckles/init): monta ambos moves con las variables del router. |
| `StarterGui/client/abilities/abilityBasics/dante/quickSwing.luau` | E: alterna Swing1/Swing2 (anims del rig), sonidos del rig, `FireServer("quickSwing")`, gate de cooldown local (checkForCooldowns del TD). |
| `StarterGui/client/abilities/abilityBasics/dante/wingbeat.luau` | Q: vuelo con **patrón fly de tailsdoll** (RenderStepped + AssemblyLinearVelocity, 80 + 20 up hacia la cámara, corte por stun/knock/muerte), golpe aéreo → `wingbeatHit`, aterrizaje en piso. |

## Cambios en archivos existentes

- `Server/game/abilities/init.luau`: `require(script.dante)` + handlers
  `quickSwing`/`wingbeatStart`/`wingbeatEnd`/`wingbeatHit` en abilityHandlers.
- `StarterGui/client/abilities/abilityBasics/init.luau`: rama dante real
  (setDanteVariables) + gate R15 (sin torso R6 monta dante antes de retornar).
- `StarterGui/client/abilities/init.luau`: botones NATIVOS del HUD
  (quickSwing E / wingbeat Q) — ahora el motor de input ejecuta los
  submódulos y ya NO pasa por CastCustomLoadoutSpell.
- `StarterGui/client/SpellThiefGUI.client.luau`: desvío S37b RETIRADO.
- `Server/game/morphs.server.luau`: attach del puente RETIRADO; el rig de
  Dante se resuelve inline (ServerStorage.characters → StarterCharacter).
- `Server/global/RigConverter.server.luau`: sin require del puente;
  protección R15 inline (isNativeR15Character + prepareNativeProxy).
- `Server/game/misc/hitReg.server.luau`: listener pursuitDamageRequested fuera.

## El .bat

`limpiar_pursuitcore.bat` (en download/): borra los .luau de PursuitCore
(bridge módulo+carpeta, pursuitWorld, InputControl, CharacterMovesets
Users/Zombies/Terminators, pursuitMovementGuard, pursuitAnimateClient,
danteAnimDebug×2, danteDebug), respalda TODO a `pursuitcore_backup/` antes
de borrar y escribe `limpieza_pursuitcore.log`. NO borra GameModules
(AnimHandler/DamageModule/HitboxModule los sigue usando Dante) ni los
archivos nuevos de Dante.

## Instalación

1. Copiar los 5 archivos nuevos + los 8 modificados (ver zip).
2. Correr el .bat desde la raíz del proyecto (o borrar a mano con la
   lista del punto 7 que imprime al final).
3. En Studio: borrar "Dante dummy" de ReplicatedStorage.dummies.selection.
4. PROBAR: elegir a Dante → camina/corre/salta/anima (no T-pose), E =
   Quick Swing (stun + knockback + cooldown 22), Q = Wingbeat (vuela,
   golpe aéreo stun), botones del HUD funcionan igual que las teclas.

## Rollback

`git checkout -- <archivo>` por cada uno; los nuevos se borran a mano.

## Verificación

- Sim S38: **30/30** (handlers, gates servidor, LMS stun doblado, cooldown
  mitad enemigo, router R15, submódulos, patrón de vuelo, desvío fuera,
  limpieza, .bat).
- Regresión: S35 15/15, S36 8/8, S37 19/19. Sintaxis: 10/10 OK.
- Script persistido: `scripts/s38_final_check.py`.
