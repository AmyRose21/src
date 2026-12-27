# GUIA SESION 37 — "habilidad no está cableada" + salto de Dante roto otra vez

## Qué era cada bug

1. **Botones salen (S36 ✓) pero la habilidad "no hace nada"** — el culpable:
   `Users/Dante/Wingbeat` es una **CARPETA con `init.luau` dentro** (no un
   ModuleScript suelto como "Quick Swing"). El listener del S36 hacía
   `FindFirstChild("Wingbeat"):IsA("ModuleScript")` → **false** → retornaba
   **en silencio**: la rama servidor de Wingbeat (vuelo, stun, cooldowns, XP)
   NUNCA corría. Q hacía la animación en cliente y nada más. Sobre "speelthief":
   busqué la web (hice el fetch) — "SpeelThief" es un nombre de juego de
   Roblox, no un sistema; en NUESTRO repo el único warn parecido es
   `[SpellThief] Fase de habilidad no implementada` (spellThief.luau L126)
   que es el sistema de hechizos robados DEL TD (nada que ver con Dante) —
   casi seguro ruido que viste junto a nuestro fallo silencioso. La causa
   real de "no cableada" era la carpeta Wingbeat.
2. **El salto "se puso mrd otra vez"** — dos causas que se sumaban:
   - la gracia de 0.25 s del S36 era **puro retraso visible** para Dante
     (su salto nativo FIRMA C NUNCA despega → 0.25 s de nada en cada salto);
   - lo grave: tras aterrizar, el TD apaga el estado `Jumping` 1.8 s
     (SetJumpCooldown) y la compuerta del guardián devolvía false mientras
     estuviera apagado → **el rescate quedaba bloqueado ~2 s** → "salta una
     vez y luego no salta más".

## Arreglos (3 archivos, ambas ediciones del puente)

| Archivo | Arreglo |
|---|---|
| `Server/game/misc/pursuitBridge/pursuitHost.luau` | [S37] carpeta-moveset: si el move es Folder → resolver su `init.luau` interno y requerirlo; si sigue sin ser ModuleScript → **warn explícito** (nunca más silencio). |
| `Server/game/misc/pursuitBridge.luau` (archivo único) | Lo mismo. |
| `StarterGui/client/pursuitMovementGuard.client.luau` | [S37] gracia 0.25→**0.10 s** (6 frames: el nativo sano despega en 1-2) + **excepción FIRMA C**: personaje PURSUIT con intento de salto ACTIVO puede ser rescatado aunque el estado `Jumping` esté deshabilitado (el rescate no lo necesita: escribe velY + Freefall directo). Los TD nativos conservan la compuerta completa. |

## Instalación

Reemplaza esos 3 archivos. `InputControl` y `pursuitCharacter` no cambiaron
desde el zip S36 (usa los que ya pusiste).

## Prueba de aceptación

1. `Q` (Wingbeat): preparación con highlight morado + clic para volar +
   golpe aéreo con stun a la víctima + cooldown 30→20→0 contando. Si algo
   falta, la consola AHORA dice exactamente qué moveset no resolvió.
2. `E` (Quick Swing): animación + stun + cooldown 22→0.
3. Salta seguido 3-4 veces: sin retraso perceptible y sin quedarse clavado
   tras el primer salto (la excepción FIRMA C cubre el cooldown 1.8 s del TD).
4. Un personaje TD nativo (Sonic etc.): su salto conserva su cooldown
   normal (nada del puente lo interfiere).

## Rollback

`git checkout -- <archivo>` por cada uno.

## Verificación

- Sim S37 9/9: carpeta+init resuelve al ModuleScript interno; carpeta sin
  init queda en carpeta (warn); ModuleScript suelto pasa; gracia 0.10 bloquea
  50 ms / permite 200 ms; matriz de la excepción (pursuit+intento ✓,
  TD nativo bloqueado, sano ✓, pursuit sin intento bloqueado).
- Regresión: S36 8/8, S35 15/15 + 7/7, sintaxis ALL OK.
- Script persistido: `scripts/s37_final_check.py`.
