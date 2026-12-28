# GUÍA DE INSTALACIÓN — S42 · Dante: fix de CARRERA y VELOCIDAD

**Problema que resuelve esta entrega (reporte tuyo):**
"Dante no entra en estado de correr al presionar el botón; corre lento y
camina lento y ni cambian entre los 2. Lo demás (salto y demás) está bien."

---

## LA CAUSA RAÍZ (para que sepas qué pasaba)

El juego cablea los controles de cada personaje cuando recibe el tag
"morphed": ahí enlaza el **sprint** (LeftShift / L2 / botón de correr), los
listeners de velocidad, el FOV al correr, etc. Ese flujo pasa por
`playerSounds`, que hace:

```lua
character:WaitForChild("leg1")
character:WaitForChild("leg2")
```

Esas partes **solo las tienen los muñecos TD normales**. Dante (proxy + rig
R15) no las tiene → **el flujo se quedaba colgado ahí para siempre** → el
sprint nunca se enlazaba (por eso el botón no hacía nada) y nadie corregía
su velocidad: Dante caminaba a **1.3** (un resto podrido de la ronda
anterior guardado en los stats, que sobreviven entre respawns). Por eso el
panel decía "Objetivo: 1.3 (walk)".

## QUÉ HACE EL FIX (3 archivos)

1. **`Server/game/morphs.server.luau`**
   - Crea **leg1/leg2 centinela**: dos partes invisibles soldadas al HRP
     del proxy (con la estructura de zapatos del TD, emisores apagados).
     Con ellas, el flujo del juego **termina de cablearse** → el sprint
     del propio TD funciona, suenan los pasos, etc.
   - Normaliza tus stats **al morfar a Dante**: walk **16** / run **30**
     (spec de Dante) y canRun/canMove/canJump — ANTES de poner los tags
     (para ganarle a la carrera de replicación).
   - WalkSpeed del proxy forzada a 16 al nacer.

2. **`StarterGui/client/DanteMovementDebug.client.luau` (v3)**
   - **Guardián de stats** (siempre activo): si la velocidad de caminar
     queda rota otra vez (< 10, como el 1.3), se autocura a 16 tras 2s.
   - **Sprint de RESPALDO**: si por lo que sea el flujo del TD volviera a
     colgarse (morph viejo sin actualizar), a los 3s se enlaza un sprint
     propio idéntico al del juego (mantener Shift / o alternar si tu
     ajuste "runToggle" lo dice; también botón en móvil).
   - Lo de "salí de psi" ya **no avisa al saltar** (era normal, como
     dijiste): solo alerta estados de verdad raros.
   - Arreglado el "SIN RIG / root 0.00" del panel (búsqueda profunda del
     root del rig) y el panel ahora muestra 2 líneas nuevas:
     **"Flujo TD"** (si el cableado del juego está OK) y
     **"Stats"** (w=16 r=30 corriendo=no).

3. **`Server/game/misc/DanteDebug.server.luau` (v3)**
   - Mismo criterio de avisos (saltar = normal).
   - Guardián del **servidor**: corrige desde el servidor cualquier stat
     roto de Dante y avisa si faltaran las legs.

## CÓMO INSTALAR (igual que siempre)

Reemplaza en Studio los 3 scripts por estas versiones (Rojo o pegar el
contenido en el script correspondiente):

| Archivo del zip | Destino en Studio |
|---|---|
| `Server/game/morphs.server.luau` | `ServerScriptService` → `game` → `morphs` |
| `Server/game/misc/DanteDebug.server.luau` | `ServerScriptService` → `game` → `misc` → `DanteDebug` |
| `StarterGui/client/DanteMovementDebug.client.luau` | `StarterPlayer` → `StarterGui` → `client` → `DanteMovementDebug` |

> NOTA: si editaste algo de estos 3 scripts a mano, guárdalo antes de
> reemplazar. Los demás archivos del juego NO se tocan en esta entrega.

## CÓMO PROBAR (checklist de 1 minuto)

1. Play en Studio → selecciona a **Dante**.
2. En consola del servidor debe salir:
   `[MORPHS][DANTE] Rig R15 adjuntado a ... Legs TD creadas ... stats normalizados (walk 16 / run 30).`
3. Panel (F8): **"Flujo TD: OK (TD cableado)"** y **"Stats: w=16 r=30"**.
4. Camina: Velocidad ≈ **16** / Objetivo: **16 (walk)**.
5. Mantén **LeftShift**: Velocidad ≈ **30** / Objetivo: **30 (run)**, y
   Dante cambia a la animación de correr. Suelta: vuelve a 16.
6. Salta un par de veces: ya NO deben aparecer avisos de
   "RIG_STATE_HIJACK" por saltar.
7. (Opcional) Prueba con otro personaje después de jugar Dante: su
   velocidad normal no debe cambiar.

Si algo raro aparece, mándame screenshot del panel (F8) y de la consola.
