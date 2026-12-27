# GUIA SESION 37b — el error "speelthief" real + el LAG de la selección

## Qué era cada bug

1. **"SpeelThief... esta habilidad no está cableada"** — tú añadiste los
   botones de Dante al HUD del TD (`createAbility("quickSwing","E")` /
   `("wingbeat","Q")` — buen cambio, se queda). Pero el HUD del TD enruta
   TODOS sus botones por el hook de hechizos del ladrón:
   `CastCustomLoadoutSpell` → `SpellThiefRemote("CastStoredSpell")` →
   servidor busca `thiefAbilities["quickSwing"]` → **no existe** (Quick
   Swing es un moveset Pursuit, no un hechizo del ladrón) → warn en consola.
   El botón estaba bien cableado... al enrutador equivocado.
2. **LAG/FPS en la selección y al saltar** — el dummy de selección de
   Dante se clona del rig COMPLETO y (en tu edición del puente) **no se le
   quitaban los scripts**: al parentarlo, sus LocalScripts ARRANCAN en cada
   cliente y corren para siempre en el lobby; lo mismo los Sounds y
   RemoteEvents del rig. Eso come CPU/FPS por solo VER el dummy.

## Arreglos (3 archivos, ambas ediciones del puente)

| Archivo | Arreglo |
|---|---|
| `StarterGui/client/SpellThiefGUI.client.luau` | [S37b] `CastCustomLoadoutSpell` intercepta `quickSwing`/`wingbeat` ANTES del camino del ladrón: resuelve el moveset (con el fix de carpeta→init del S37), corre su rama cliente, y hace eco al servidor por el `ServerRemote` del InputControl (el host S37 corre la rama server). Los hechizos reales (fireTornado, etc.) NO se tocan. |
| `Server/game/misc/pursuitBridge/pursuitHost.luau` | [S37b] dummy de selección saneado: se destruyen BaseScript/RemoteEvent/RemoteFunction/Sound del clon; solo el HRP anclado (patrón S22: el tween del cliente posa el dummy); CanTouch/CanQuery off. |
| `Server/game/misc/pursuitBridge.luau` (archivo único) | Mismo saneo de sonidos/remotos (los scripts ya se quitaban desde S18). |

## Instalación

Reemplaza esos 3 archivos. **Borra el dummy viejo**: en
`ReplicatedStorage.dummies.selection`, elimina `"Dante dummy"` y deja que el
puente lo re-cree saneado (se regenera solo al iniciar la partida).

## Prueba de aceptación

1. Botón E del HUD (y clic del mouse): Quick Swing se ejecuta de verdad
   (animación + stun + cooldown) y **no aparece el warn de SpellThief**.
2. Botón Q: Wingbeat ídem (preparación morada + vuelo al clic).
3. Teclas E/Q siguen funcionando igual que los botones (mismo camino ahora).
4. FPS en la pantalla de selección: suben tras regenerar el dummy. Si siguen
   bajando AL MIRAR a Dante, el peso es del MODELO (meshes/texturas del rig
   en tu Studio): revisa tamaños de textura y ParticleEmitters del rig.
5. El lag de salto: el rescate es un pico puntual por salto (no por frame);
   tras este fix, si el salto aún "siente" pesado, dímelo y mido el rig.

## Rollback

`git checkout -- <archivo>` por cada uno.

## Verificación

- Sim S37 extendida **19/19**: matriz del desvío (quickSwing/wingbeat →
  moveset correcto; hechizo real NO desviado), saneo del dummy (quita
  scripts/remotos/sonidos, conserva BaseParts/Decals/texturas), reuso del
  fix carpeta→init.
- Regresión: S36 8/8, S35 15/15 + 7/7, sintaxis 4/4 OK.
- Script persistido: `scripts/s37_final_check.py`.
