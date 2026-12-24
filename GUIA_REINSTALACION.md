# Guía de reinstalación completa — Sesión 20: "Dos mundos, un server"

> **Contexto.** Tus datos de Studio se reiniciaron: el lugar perdió todo lo
> pegado de las sesiones 12-19. El zip de la S19 solo traía el delta de esa
> sesión, por eso "Dante ya no está". Esta guía reinstala **TODO el sistema
> PursuitCore** en un solo paquete y de paso estrena la arquitectura de la
> Sesión 20: el **mundo B** (personajes PursuitCore) vive en su propio
> registro central (`pursuitWorld.luau`) y el juego TD los acepta por medio
> del puente: misma salud/barra/daño/selección/salida, mismos rig R15 y
> tamaño nativos (inmune al anti-R15), PERO sus propias animaciones y moveset
> del juego de origen.

## Qué contiene el paquete `sesion20-reinstalacion.zip`

| # | Archivo | Qué es |
|---|---|---|
| 1 | `Server/game/misc/pursuitBridge.luau` | Puente único (S13) — vida, barra, daño, selección, salida |
| 2 | `Server/game/misc/pursuitBridge/pursuitWorld.luau` | **NUEVO S20**: registro central del mundo B |
| 3 | `Server/game/misc/pursuitBridge/pursuitStandard.luau` | Estándar + delegación al registro central |
| 4 | `Server/game/misc/pursuitBridge/pursuitHost.luau` | Host: dummy de selección, validador de daño |
| 5 | `Server/game/misc/pursuitBridge/statsProvider.luau` | Stats puenteados (StunTime, IFrames, etc.) |
| 6 | `Server/game/morphs.server.luau` | Morphs + membresía mundo B desde el registro |
| 7 | `Server/global/RigConverter.server.luau` | Anti-R15 (ya respeta tag `pursuitcore`; sin cambios) |
| 8 | `Server/game/misc/hitReg.server.luau` | Señal `pursuitDamageRequested` (daño→TD) |
| 9 | `Server/ProfileFolder/DataManager.luau` | Stub de economía (require de los GameModules) |
| 10 | `StarterGui/GameModules/*.luau` (4) | AnimHandler / HitboxModule / DamageModule / StatusEffectIndicators (S19) |
| 11 | `StarterGui/client/dataStorage.luau` | Carrusel + stats + iconos (merge lazy mundo B) |
| 12 | `StarterGui/client/selection/init.luau` | Alturas de dummy desde el registro |
| 13 | `StarterGui/client/healthbars/shortcuts.luau` | Iconos de barra por mundo B |
| 14 | `StarterGui/client/secondary/intro/shortcuts.luau` | Tips de intro por mundo B |
| 15 | `StarterGui/client/pursuitMovementGuard.client.luau` | Guard de velocidad S18 |
| 16 | `StarterGui/client/abilities/*` (3) | Guards R6 + stub router dante |
| 17 | `StarterGui/client/animator/playerSounds/init.luau` | Fix leg1/leg2 S17 (timeout) |
| 18 | `StarterGui/client/secondary/mechanics.luau` | Guards torso/head S17 |
| 19 | `StarterGui/client/secondary/headRotation/init.luau` | Guard R15 S17 |
| 20 | `docs/CACHE.md`, `docs/LEARNING.md` | Memoria de las sesiones |

## Paso 1 — Server: el puente y el mundo B

1. En Studio, abre el **Explorer** y ubica `ServerScriptService/game/misc`.
   Si no existe la carpeta `misc`, créala.
2. Crea dentro un **ModuleScript** llamado `pursuitBridge` y pega TODO el
   contenido de `Server/game/misc/pursuitBridge.luau`.
3. Crea además una **Folder** (carpeta) llamada también `pursuitBridge`
   **hermana del ModuleScript** (misma carpeta `misc`) y dentro pon estos
   ModuleScripts con sus contenidos:
   - `pursuitWorld.luau` ← **el registro central del mundo B (nuevo)**
   - `pursuitStandard.luau`
   - `pursuitHost.luau`
   - `statsProvider.luau`
   - (los demás del zip si los trae: faceBridge, healthBridge,
     pursuitCharacter, rigAdapter)
   > El juego funciona con SOLO el ModuleScript único; la carpeta es la que
   > alimenta el registro central mundo B de S20. Si solo quieres lo mínimo,
   > el archivo obligatorio de la carpeta es `pursuitWorld.luau`.
4. `ServerScriptService/game/morphs.server.luau` → reemplaza TODO el script
   con `Server/game/morphs.server.luau`.
5. `ServerScriptService/ProfileFolder/DataManager.luau` → reemplaza con el
   stub del zip (los GameModules lo requieren).
6. Verifica que `ServerScriptService/global/RigConverter.server.luau`
   (anti-R15) siga diciendo `Estándar PursuitCore detectado` al arrancar.

## Paso 2 — Cliente: GameModules y scripts

1. `StarterGui/GameModules/` → crea la carpeta y los 4 ModuleScripts
   (AnimHandler, HitboxModule, DamageModule, StatusEffectIndicators).
2. Reemplaza por completo, cada uno con su archivo del zip:
   - `StarterGui/client/dataStorage.luau`
   - `StarterGui/client/selection/init.luau`
   - `StarterGui/client/healthbars/shortcuts.luau`
   - `StarterGui/client/secondary/intro/shortcuts.luau`
   - `StarterGui/client/secondary/mechanics.luau`
   - `StarterGui/client/secondary/headRotation/init.luau`
   - `StarterGui/client/animator/playerSounds/init.luau`
   - `StarterGui/client/abilities/init.luau`
   - `StarterGui/client/abilities/abilityBasics/init.luau` (y la carpeta
     `abilityBasics/dante/init.luau` del zip)
   - `StarterGui/client/pursuitMovementGuard.client.luau` (LocalScript)

## Paso 3 — El modelo de Dante (esto NO está en el zip)

El rig de Dante es un asset de tu copia de Studio, no un script. En tu
lugar reiniciado teneés que traerlo de nuevo:

1. Consigue el modelo `Dante` (contenedor con `StarterCharacter` adentro,
   rig R15 con Humanoid, más `FacialExpressions` y `CharacterScripts` si los
   tenés de la copia original).
2. Guárdalo en `ServerStorage/characters/Dante`.
3. Verificá que `ReplicatedStorage.CharacterMovesets` exista con
   `Users/Dante` y `InputControl` (lo clona `pursuitCharacter` al Backpack).

## Paso 4 — Prueba de humo (2 minutos)

Al arrancar el juego, la consola del servidor debe decir:
```
[RigStabilizer]: Estándar PursuitCore detectado — los personajes PursuitCore conservarán su R15 nativo.
[PursuitCore] pursuitBridge cargado (ModuleScript unico, Sesion 13): Dante disponible.
[PursuitCore] [MUNDO B] pursuitWorld: 1 personaje(s) en el registro (dante).
[PursuitCore] [MUNDO B] pursuitWorld publicado en ReplicatedStorage (los clientes ya pueden leer el registro).
```
La última línea aparece porque los LocalScripts **no ven ServerScriptService**
(no se replica al cliente): el host publica el registro en
`ReplicatedStorage/pursuitWorld` para que dataStorage/healthbars/intro/selection
también lo lean. Si pegás `pursuitWorld.luau` directamente como
`ReplicatedStorage/pursuitWorld` (ModuleScript), también vale y esa línea no
sale (no hace falta clonar nada).

Después:
1. **Seleccioná a Dante** en el carrusel (aparece al final de survivors).
2. Debe aparecer `[PursuitCore] Diagnóstico de movimiento de Dante:
   WalkSpeed=16.0` y poder moverse/saltar/correr.
3. Que otro jugador (o un dummy EXE) lo golpee: la barra de vida baja y el
   daño viaja por `pursuitDamageRequested`.
4. Botón X = salida normal; fin de ronda lo resetea como a todos.

## 🔴 "Dante no aparece en la selección" — checklist de diagnóstico

Leelo en orden; la PRIMERA que falle es tu causa (y todas menos la 1 son
cosas que se perdieron con el reset del lugar, no del zip):

1. **¿Pegaste los archivos del Paso 1 y 2 completos?** Sobre todo
   `StarterGui/client/dataStorage.luau` (es el que trae la lista del
   carrusel: si pegaste el viejo sin la entrada `dante`, no aparece).
   Buscá en el archivo `"dante"` — debe estar al final de `names` y de
   `survivors`.
2. **¿Ves a Dante en el carrusel pero al confirmar no pasa nada / vuelve
   el botón de selección?** El carrusel lo muestra igual aunque falte el
   modelo: al confirmar, el server busca `ServerStorage.characters.Dante`
   y al no encontrarlo **cancela la selección** con
   `selectionError` → parece "que no está". Consola del server:
   `[PursuitCore] No se encontro el rig de dante en
   ServerStorage.characters...` → es el Paso 3 (traé el modelo). Sin el
   modelo, Dante NUNCA va a funcionar por más scripts perfectos.
3. **¿`ReplicatedStorage.dummies.selection` existe?** Al elegirlo, el
   cliente clona `"<nombre> dummy"` de ahí; si la carpeta no existe, el
   host no puede crear el dummy de Dante y la selección se traba. Esa
   carpeta la crea el juego TD original (revivila con el Paso 3 o verificá
   que tu copia la tenga).
4. **¿Consola del server sin las 3 líneas de arriba?** → el puente no
   cargó: revisá que `pursuitBridge` (ModuleScript) esté en
   `ServerScriptService/game/misc/` con TODO el contenido (no truncado).
5. **¿Aparece el dummy pero Dante flota/enterrado?** → ajustá
   `hipHeight`/`rigYOffset` en `pursuitStandard.luau` (entrada `dante`).

El orden importa: si el modelo no está (2), nada de lo demás se puede
probar. Si el modelo está y no aparece en el carrusel (1), el problema es
dataStorage. El resto son capas que ya tienen diagnóstico propio en consola.

## Cómo agregar el PRÓXIMO personaje del mundo B (ya casi no hay que tocar nada)

Antes (S12-S19) había que editar 6+ archivos. Ahora:

1. Trae su modelo a `ServerStorage.characters/<nombre>`.
2. Abre `ServerScriptService/game/misc/pursuitBridge/pursuitWorld.luau`
   y agrega una entrada en `REGISTRY` copiando la forma de `dante`:
```lua
	mikaela = {
		displayName = "Mikaela",
		membership = true, nativeR15 = true, customScale = nil,
		health = 100, walkSpeed = 16, runSpeed = 30, jumpPower = 50,
		inputControl = true,
		moveset = { "mikaelaX", "mikaelaY" },
		tips = { "..." },
		healthbarIcons = { "mikaelaX", "mikaelaY" },
		selection = { dummyHeight = 5 },
	},
```
Con eso solo: morphs lo protege, el carrusel lo agrega, la barra de vida
toma sus iconos, el intro sus tips, y RigConverter lo deja con su R15 y
tamaño nativos. (Los `healthbarIcons`/`moveset` usan IDs de iconos reales
del juego de origen; mientras no los tengas, poné `nil` y la barra queda sin
iconos, como fiona.)

## Reglas de los dos mundos (resumen)

| Sistema | Mundo A (TD) | Mundo B (PursuitCore) |
|---|---|---|
| Rig | R6 convertido/estabilizado | R15 nativo intacto |
| Tamaño | ScaleTo 1.25 en mapas OM | **Nunca se escala** (tamaño nativo) |
| Vida/daño | hitReg TD | puente healthBridge + `pursuitDamageRequested` |
| Barra visual | healthbars TD | ídem, iconos propios vía registro |
| Selección/salida | carrusel + X | ídem (misma UI) |
| Animaciones | tablas TD | CharScripts copiados del juego de origen |
| Moveset | abilities TD | InputControl copiado (CharacterMovesets) |

## Problemas conocidos y su diagnóstico

- **Dante no aparece en el carrusel**: falta el merge lazy — revisá que
  `dataStorage.luau` sea el del zip (buscá `survivorsWorldB`).
- **No se mueve**: consola del cliente debe mostrar el diagnóstico
  `[PursuitCore] Diagnóstico de movimiento` cada 1s; si no está, falta
  `pursuitMovementGuard.client.luau` o el `InputControl` de
  `ReplicatedStorage.CharacterMovesets`.
- **Barra no baja**: el golpe debe disparar `pursuitDamageRequested`
  (hitReg del zip); si el attacker es survivor lo rechaza (killer-side).
- **Se ve raro/estirado**: alguien escaló el rig — el anti-R15 lo permite
  por tag; revisá que nada llame `ScaleTo` sobre el modelo de Dante.

## Cambios de esta sesión (S20/S20b/S20c) respecto al zip S19

1. **NUEVO** `pursuitWorld.luau`: registro central "mundo B" con reglas
   (R15 nativo, nunca escalar, stats de origen) y consultas
   (`isWorldMember`, `getConfig`, `getTips`, `getHealthbarIcons`...).
2. `pursuitStandard.luau`: delega `isPursuitName`/`getConfig` al registro
   central (unión de registros — no rompe consumidores existentes).
3. `morphs.server.luau`: `PURSUITCORE_NAMES` se extiende en caliente con el
   registro central en sus 3 rutas de carga del puente.
4. `dataStorage.luau`: merge lazy de names/survivors + íconos por registro.
5. `selection/init.luau`: alturas de dummy del mundo B desde el registro.
6. `healthbars/shortcuts.luau`: `worldBIcons` → merge en `characterInfo`.
7. `intro/shortcuts.luau`: tips de Dante + merge por registro.
8. Se aplicaron por fin los **fixes S17** que nunca llegaron al repo:
   timeouts/guards R6 en `playerSounds`, `mechanics`, `headRotation`,
   `abilities` y tips de Dante en el intro.
9. **[S20b] Arreglo de ubicación del registro**: los LocalScripts NO ven
   `ServerScriptService` (no se replica al cliente), así que los cableados
   cliente de S20 leían el registro desde un sitio que nunca iban a
   alcanzar (fallaban en silencio dentro del pcall). Ahora: el host
   **auto-publica** `pursuitWorld` a `ReplicatedStorage/pursuitWorld` al
   arrancar, y los 4 lectores cliente (`dataStorage`, `healthbars`,
   `intro/shortcuts`, `selection`) leen **ReplicatedStorage primero**.
   `morphs` y `pursuitStandard` también aceptan la copia de RS. Podés pegar
   el ModuleScript directamente en `ReplicatedStorage/pursuitWorld` y todo
   funciona igual (sin clonación).
10. **[S20c] FIX del error `attempt to index nil with 'dante'` en
   `morphs:189`**: la tabla `PURSUITCORE_NAMES` estaba DECLARADA después
   de los bloques de carga del puente que la llenaban — al arrancar, esos
   bloques la indexaban ANTES de que existiera → error en consola (dentro
   de un pcall, así que solo se veía el stack: `Script
   'ServerScriptService.game.morphs', Line 189`) y la lista de nombres
   protegidos quedaba incompleta: al elegir a Dante, la selección se
   cancelaba como si el puente no existiera. Ahora la tabla se declara
   ANTES de todo uso (línea 152, arriba de los 3 bloques de carga) y el
   bloque de "carpeta de 7 módulos" distingue carpeta vs ModuleScript
   (si coexisten, `FindFirstChild` podía traer el módulo sin
   `pursuitWorld` dentro).

## Estado de verificación

- 12/12 archivos tocados validados por sintaxis (luaparser + balance de
  bloques; los marcados BASE-FAIL usan constructos Luau que el parser Lua
  no soporta **desde su versión original** — no son errores de esta sesión).
- El harness de runtime S19 sigue en `scripts/rt19_harness.luau`
  (15/15 ALL GREEN, no modificado en S20).
