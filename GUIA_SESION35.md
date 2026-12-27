# GUIA SESION 35 — Los 2 ataques de Dante adaptados (Quick Swing + Wingbeat)

## Qué se hizo

1. **Quick Swing (E)** y **Wingbeat (Q)** reescritos en
   `ReplicatedStorage/CharacterMovesets/Users/Dante/` — misma lógica, mismos
   valores y mismos tiempos del original (del `nucleo.rar`), con SOLO 2
   equivalencias TD donde el original usaba cosas que en TD no existen:
   - `#game.Teams.Users:GetPlayers() <= 1` → conteo de supervivientes vivos
     (tags survivor/alive, sin dead/downed) ≤ 1 → stun doble/triple (fiel).
   - `victima en workspace.Players.Zombies` → victima con tag `exe`/`minion`
     → cooldown a la MITAD (fiel).
2. **Ticker de cooldowns/IFrames** ([SESION 35] en pursuitHost, AMBAS
   ediciones del puente): bucle del servidor a 0.1 s que decrementa
   `Stats.Cooldowns.<move>` y `Stats.IFrames` de cada personaje. SIN ESTO las
   habilidades funcionaban UNA sola vez (el 22/30 nunca bajaba — el bucle del
   juego original se perdió con el dump).
3. **Lado servidor de MightAswellJump** (pursuitHost +
   pursuitCharacter.deployInputControl): enlaza el RemoteEvent del moveset
   clonado en el Backpack (vuelo del Wingbeat) y marca el atributo
   `PursuitWingbeatAirborne`.

## Instalación (5 archivos + docs)

| Archivo | Acción |
|---|---|
| `ReplicatedStorage/CharacterMovesets/Users/Dante/Quick Swing.luau` | REEMPLAZAR (ModuleScript) |
| `ReplicatedStorage/CharacterMovesets/Users/Dante/Wingbeat/init.luau` | REEMPLAZAR (ModuleScript) |
| `Server/game/misc/pursuitBridge/pursuitHost.luau` | REEMPLAZAR (edición CARPETA) |
| `Server/game/misc/pursuitBridge/pursuitCharacter.luau` | REEMPLAZAR (edición CARPETA) |
| `Server/game/misc/pursuitBridge.luau` | REEMPLAZAR (edición ARCHIVO ÚNICO — si usas esta) |
| `docs/CACHE.md` + `docs/LEARNING.md` | actualizar memoria |
| `GUIA_SESION35.md` | esta guía |

IMPORTANTE: ediciones CARPETA y ARCHIVO ÚNICO traen el MISMO cambio
(ticker + connectMovesetRemotes). Si usas la carpeta aplica esos 2 + movesets;
si usas el ModuleScript único aplica pursuitBridge.luau + movesets.

## Prueba de aceptación (en orden)

1. Elige a Dante → `E`: swing + sonido + fuego del hacha (si tu rig trae el
   Weapon con sus hijos), STUN 1 s al EXE (2 s si eres el ÚLTIMO
   superviviente), cooldown 22 s CONTANDO HACIA ABAJO en el botón (¡ticker!).
   Si la víctima es exe/minion el cooldown queda en 11.
2. `Q`: apunta con la cámara (~3 s), click → salto-dirección cámara,
   invulnerable durante el vuelo; darle a un EXE en el aire → stun grande,
   giras hacia la víctima, cooldown 20 → 10 y Quick Swing queda a 0.
   Cancelar (no clickear) → cooldown 10.
3. Los cooldowns de TODOS los personajes morphed siguen bajando (ticker).
4. Consola: líneas `[PursuitCore]` = diagnóstico vivo.

## Rollback

`git checkout -- <archivo>` por cada uno, o vuelve al zip anterior. Los
movesets originales (byte-identical al dump) siguen en git history.

## Verificación hecha antes de entregar

- Sintaxis: 6/6 archivos OK (desugar Luau→Lua 5.5 + load(), incl. control
  sin tocar The Kit Pistol).
- Simulación Quick Swing: 15/15 (IFrames 0.8, cd 22→11 killer-side, stun
  1.0/2.0 solo, kb 25, XP, miss silencioso, minion enrutado, ticker
  22→21.7 y 0.8→0.5, IFrames congelado bajo tag iframes).
- Simulación Wingbeat (rama servidor): 7/7 (WingbeatReady, cd 30, Sprinting
  lock, IFrames 0.5 en vuelo, piso QS 4, golpe → FireClient+Stun+XP+cd 20→10
  + QS 0, restauración post-vuelo).
- Scripts persistidos: `scripts/s35_syntax.py`, `scripts/s35_final_check.py`,
  `scripts/s35_suite_wb.py`, `scripts/s35_runtime_sim.py`.

## NOTAS de contexto que faltan en tu Studio (ya documentadas en CACHE)

- Los hijos Sound/Animation del moveset (Swing1/Swing2, WingbeatPrepare/
  Leap/Hit) y el RemoteEvent `MightAswellJump` NO están en git (rojo no los
  guarda sin metas) — YA los tienes en tu copia de Studio (S28b lo verificó).
  El moveset los usa por nombre, tal cual el original.
- El ClickPrompt del Wingbeat ya está (ScreenGui con meta) — el dump traía su
  LocalScript de Device móvil.
