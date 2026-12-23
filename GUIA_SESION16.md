# Guía de instalación — Sesión 16: los 4 problemas después de seleccionar

## 1. Los 4 problemas y sus causas (todas diagnosticadas en el código)

| # | Problema | Causa real encontrada |
|---|---|---|
| 1 | Dante no corre/camina en la selección como los demás; su dummy no corre en el intro | En parte consecuencia del #2 (estaba trabado). Para la pantalla de intro: `dataStorage` tiene las animaciones de dante en **0** (placeholders) → el dummy corre con id 0 ( tieso) |
| 2 | No puedo moverme cuando empieza la partida | El rig de Dante conserva su **propio Humanoid R15 activo**, suelto al del avatar: **dos humanoides pelean por el balance** → personaje trabado. Y si el modelo vino con partes ancladas, el rig suelto congela TODO |
| 3 | El personaje nunca se resetea al final | Doble causa, ambas mías: (a) el puente **deshabilitó el estado Dead** del avatar → `Died` jamás dispara → no hay respawn; (b) el espejo de vida del healthBridge **te "revivía" 0.1s después** de que el juego te matara para resetearte |
| 4 | El kill test resetea al jugador EXE | **No hay bug.** El kill test jamás mata al Humanoid: pone la vida TD en 0 → el sistema de downed marca al EXE como muerto → la ronda ve "no hay EXE vivo" → **Game Over** → el reset de fin de ronda resetea a TODOS (incluido el EXE). Es la regla propia del juego |

Detalles del #4 (la respuesta a tu "¿por qué?"): tu botón "MATAR EXES (TEST)"
manda `DEBUG_KILLEXES` → el servidor pone `health.Value = 0` en el display
(vida TD) → `downed.server.luau` lo procesa como muerte del EXE (lo congela +
espectate, SIN LoadCharacter) → `rounds.luau` (bucle de partida): "si no hay
EXE vivo → terminar la ronda" → endRound → reset de todos. Si querés que la
ronda SIGA sin EXE (solo sobrevivir el temporizador), es un cambio de regla
de juego — pedímelo y lo hago; no lo apliqué solo.

## 2. Qué se corrigió (5 archivos, 16 ediciones)

**El rig pasa a ser un titere visual (arregla #1 y #2):**
- Todas las partes del rig: `Anchored = false` (por si tu modelo vino con
  partes ancladas — un rig anclado y suelto congela el personaje entero) y
  `Massless = true` (el rig no pesa sobre el avatar).
- El Humanoid del rig: estado **Physics** (cero fuerzas de balance) +
  `WalkSpeed = 0` + `AutoRotate = false`. Ahora SOLO el avatar (el proxy
  invisible) maneja la física; el rig lo sigue suelto. Se acabó la pelea
  de dos humanoides.

**La muerte vuelve a funcionar (arregla #3):**
- El estado **Dead queda HABILITADO** en el avatar del proxy (antes lo
  deshabilité siguiendo el CharModule original — en su juego tenía sentido,
  en TD no: TD resetea matando).
- healthBridge ahora entiende "escritura externa que pone vida en 0" =
  **intención de matar** (fin de zona, kill test, etc.): baja la vida TD a
  0, NO la reinyecta como daño, NO restaura el espejo, y apaga el espejo al
  morir. El respawn automático de Roblox vuelve a ocurrir como con el resto.

**Intro (parte del #1):**
- `intro/init.luau` (cliente): si un personaje no tiene animación run cargada
  (dante = 0s), usa la run por defecto del juego (`136766999330568`, la misma
  que usa DummySpawnerSystem como fallback) para que su dummy corra en el
  intro como el resto.

## 3. Instalación (4 minutos)

1. Aplicá los 5 archivos del zip (rutas de siempre):
   - `Server/game/misc/pursuitBridge.luau` (ModuleScript único — el que usás)
   - `Server/game/misc/pursuitBridge/pursuitStandard.luau` (si tenés la carpeta)
   - `Server/game/misc/pursuitBridge/pursuitCharacter.luau` (si tenés la carpeta)
   - `Server/game/misc/pursuitBridge/healthBridge.luau` (si tenés la carpeta)
   - `StarterGui/client/secondary/intro/init.luau` (cliente)
2. **Play** y probá: selección (corré por el escenario), ronda (movete),
   fin de zona (mirá que te resetees), intro (dummy corriendo).

## 4. Cómo verificar cada fix

| Momento | Éxito |
|---|---|
| Selección | Dante corre/camina por el escenario como los demás |
| Empieza la ronda | Movimiento completo (WASD), salto |
| Fin de zona/ronda | Dante se resetea inmediatamente como el resto (puede aparecer en consola `[PursuitCore] healthBridge: muerte externa aceptada`) |
| Pantalla intro | El dummy de Dante corre por la pantalla (con animación default) |
| Kill test al EXE | EXE muere (congelado + espectate) → Game Over → todos se resetean juntos |

## 5. Para dejar el intro de Dante perfecto (opcional, tu decisión)

El dummy del intro usa por ahora la **run por defecto del juego**. Si querés
que corra con las animaciones PROPIAS de Dante: abrí tu modelo de Dante en
Studio (el de PursuitCore), buscá las instancias `Animation` (en los scripts
del moveset o en el Animate del rig) y pasame los IDs de run/walk/idle —
los pongo en `dataStorage` en 2 minutos. Lo mismo para las demás animaciones
(death, downed, etc.).

## 6. Rollback

Reemplazá los 5 archivos con los de tu GitHub (estado Sesión 15). Nada más.

## 7. Archivos del zip

```
Server/game/misc/pursuitBridge.luau                     (modificado — 4 ediciones)
Server/game/misc/pursuitBridge/pursuitStandard.luau     (modificado — 1 edición)
Server/game/misc/pursuitBridge/pursuitCharacter.luau    (modificado — 2 ediciones)
Server/game/misc/pursuitBridge/healthBridge.luau        (modificado — 4 ediciones)
StarterGui/client/secondary/intro/init.luau             (modificado — 1 edición)
docs/CACHE.md                                           (actualizado)
docs/LEARNING.md                                        (actualizado)
GUIA_SESION16.md                                        (esta guía)
```
