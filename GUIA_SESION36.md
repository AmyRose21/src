# GUIA SESION 36 — Botones de habilidad invisibles + "saltar lagea el cliente"

## Qué era cada bug

1. **No veías NI iconos NI letras**: el InputControl copiado moría EN SU
   PRIMER FRAME — 3 carreras de replicación: (a) leía `PlayerGui.GameGUI`
   con index directo ANTES de que el GameGUI (creado por el servidor en el
   morph) replicara al cliente; (b) `char.Stats.Cooldowns` antes de que
   Stats replicara; (c) `script.ServerRemote` (que había que crear A MANO en
   Studio). Cualquiera de las tres mataba el script en silencio => 0 botones.
2. **Y había un 4º bug más profundo**: aunque los botones salieran, las
   habilidades no harían daño: el InputControl hace
   `ServerRemote:FireServer(v1)` al presionar la tecla y NADIE lo escuchaba
   (el listener original era del CharModule del servidor, perdido con el
   dump). La rama server de los movesets (hitbox/stun/cooldowns/XP) nunca
   corría por la vía de input.
3. **"Cuando salto lagea"**: el guardián disparaba su rescate de salto en el
   MISMO frame que apretabas Espacio — un LinearVelocity(0,100000,0) +
   escritura de velocidad + ChangeState(Freefall) ENCIMA del salto nativo
   (que ya está sano desde S25/S26): doble impulso, animación de salto rota
   y re-creaciones del constraint durante 0.9 s => tirones visibles.

## Qué se arregló (5 archivos)

| Archivo | Arreglo |
|---|---|
| `ReplicatedStorage/CharacterMovesets/InputControl/init.client.luau` | [S36] WaitForChild(GameGUI/Stats) + v4 nil-safe + ServerRemote opcional. Los botones aparecen SIEMPRE (con aviso en consola si algo falta). |
| `Server/game/misc/pursuitBridge/pursuitHost.luau` (ed. CARPETA) | [S36] `connectMovesetRemotes` ahora además: PROVISIONA el RemoteEvent `ServerRemote` dentro del InputControl (ya NO lo crees a mano) y ESCUCHA `OnServerEvent`: valida dueño/adapter/vivo, resuelve el moveset por `Stats.Name` + PursuitTeam + SelectedUser, hace `require` del ORIGINAL de ReplicatedStorage y corre `moveset.Function(player)` EN SERVIDOR. Eco `FireClient` para soltar el debounce. |
| `Server/game/misc/pursuitBridge.luau` (ed. ARCHIVO ÚNICO) | Lo mismo que el anterior (misma lógica, misma validación). |
| `StarterGui/client/pursuitMovementGuard.client.luau` | [S36] `JUMP_NATIVE_GRACE = 0.25 s`: el PRIMER rescate de cada intento espera a que el salto nativo despegue; solo rescata si tras la gracia sigues en el suelo con velY < 5 (salto muerto real). El anti-ghost (0.12 s) queda intacto. |
| `docs/CACHE.md` + `docs/LEARNING.md` | memoria actualizada. |

## Instalación

Reemplaza esos 5 archivos (misma ruta del zip). **Ya NO necesitas crear el
RemoteEvent `ServerRemote` a mano** — el puente lo provisiona dentro del
InputControl clonado. `pursuitCharacter.luau` NO cambió esta sesión (usa el
del zip S35 o el actual de tu Studio, son iguales).

## Prueba de aceptación (en orden)

1. Play → elige a Dante → **deben salir los 2 botones** (icono + nombre +
   tecla E/Q debajo) abajo a la izquierda en el GameGUI provisionado
   (o en TU GameGUI real si copiaste el original — el puente lo respeta).
2. `E` (Quick Swing): animación en tu cliente + stun al EXE + cooldown
   contando 22→0 en vivo (ticker S35 + listener S36: la rama server AHORA
   corre). Consola: sin errores de "GameGUI is not a valid member".
3. `Q` (Wingbeat): apunta→click→vuelo; golpe aéreo → stun + giro hacia la
   víctima.
4. Salta con Espacio: **sin tirones ni doble altura** — el salto nativo ya
   no compite con el rescate (gracia 0.25 s). Si tu salto estaba SANO, ahora
   no hay boost sintético NUNCA; si estaba muerto (FIRMA C), se rescata a
   los 0.25 s igual que antes.
5. Consola: `grep [PursuitCore]` — si aparece "InputControl: ... no
   apareció", mándame la línea (eso sería un Stats que no replica: otro bug).

## Rollback

`git checkout -- <archivo>` por cada uno. El InputControl original del dump
(sin parches S11/S26/S36) NO funciona en TD — no vuelvas a esa versión.

## Verificación hecha antes de entregar

- Sintaxis 7/7 archivos OK (desugar Luau→Lua 5.5; se amplió para elidir las
  if-expressions del InputControl original).
- Sim S36 8/8: listener acepta payload válido→rama server; rechaza forjado,
  string y dueño ajeno; gracia nativa bloquea a 50 ms / permite a 300 ms /
  anti-ghost sin cambio.
- Regresión: suites S35 15/15 + 7/7 + sintaxis ALL OK tras los cambios.
- Scripts: `scripts/s36_final_check.py`, `scripts/s35_final_check.py`,
  `scripts/s35_suite_wb.py`, `scripts/s35_syntax.py`.
