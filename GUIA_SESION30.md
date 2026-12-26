# GUIA SESION 30 — ANIMACIONES DE DANTE: driver de locomoción psur-fiel

## Qué se arregla

Dante caminaba en T-pose. Causa raíz (verificada en código): el juego
original (PursuitCore) usa el rig COMO personaje (`CharModule.SetChar` hace
`player.Character = clone`), así que su Humanoid vive y su `Animate` interno
dispara solo. En TD el rig es un TÍTERE soldado al proxy: el puente lo fuerza
a `Physics` (WalkSpeed=0, re-forzado en cada StateChanged) para que no pelee
con la física del proxy (fix S16/S17). Consecuencia: el `Animate` interno
del rig JAMÁS recibe eventos de movimiento → T-pose para siempre, aunque los
cajones walk/run tengan sus Animation con IDs.

BONUS arreglado de paso: las animaciones de HABILIDAD (Swing, Wingbeat)
también estaban mudas — los movesets llaman
`AnimHandler.LoadAnimation(Character.Humanoid)` con el Humanoid del PROXY,
así que cargaban en el cuerpo invisible.

## Qué se entrega (3 archivos)

### 1. NUEVO — `pursuitAnimate.luau` (el driver)

Carpeta: `ServerScriptService/game/misc/pursuitBridge/pursuitAnimate`
(ModuleScript, MISMO nivel que pursuitCharacter/pursuitHost/etc).

Es la máquina de estados del Animate clásico de psur, adaptada:
- Escucha los eventos del Humanoid del PROXY (Running/StateChanged/Seated/
  Died) — quien de verdad camina.
- Reproduce los tracks en el Animator DEL RIG (el cuerpo visible).
- Lee las Animation de los CAJONES que ya trae el rig: `Animate.idle`,
  `Animate.walk`, `Animate.run`, `Animate.jump`, `Animate.fall`,
  `Animate.climb`, `Animate.sit`, `Animate.die`, `Animate.downed`
  (cajón NumberValue → Animation hija dentro).
- Estados: parado=idle, moviéndose=run (umbral 2 studs/s), salto=jump,
  caída=fall, escalada=climb, sentado=sit, muerte=die, derribado (tag
  `downed` de TD)=downed. Cajón vacío = ese estado no anima (nunca rompe).
- Priority=Core en los tracks de locomoción: las anims de habilidad
  (Action) siguen ganando.
- Safety-net 2 Hz: si el velocity-forcer de TD mueve el proxy sin eventos
  Running, el Heartbeat re-evalúa igual.

### 2. MODIFICADO — `pursuitCharacter.luau` (3 inserciones, nada tocado)

Misma carpeta. Añade:
- `local animateBridge = get("pursuitAnimate")` en `attach` y `detach`
- llamada `animateBridge.attach(player, rig, humanoid)` después de los
  demás bridges (el rig ya está soldado), antes del InputControl
- `animateBridge.stopForPlayer(player)` en `detach`

### 3. MODIFICADO — `AnimHandler.luau` (fix habilidades)

Carpeta: `StarterGui/GameModules/AnimHandler` (ModuleScript).

Antes: cargaba la anim en el Animator del humanoid que le pasaran — el
PROXY (invisible). Ahora: si el modelo tiene el atributo `HasPursuitAdapter`
(lo setea el puente), resuelve el RIG ANIDADO (la función resolveAnimHost
que ya existía pero estaba sin usar) y carga la anim ahí. Los personajes TD
nativos no se tocan (sin el atributo, comportamiento idéntico al original).

## Instalación en Studio

1. `ServerScriptService/game/misc/pursuitBridge` → botón derecho →
   *Insert Object* → **ModuleScript**. Renómbralo `pursuitAnimate`.
   Borra el contenido por defecto y pega TODO el archivo 1.
2. Abre el ModuleScript `pursuitCharacter` (misma carpeta) y reemplaza su
   contenido con el archivo 2 completo (más seguro que editar a mano:
   son 3 puntos de inserción).
3. `StarterGui/GameModules/AnimHandler` → reemplaza el contenido con el
   archivo 3 completo.
4. NADA MÁS. No hay que tocar el rig de Dante ni rellenar IDs: el driver
   lee las Animation que el rig YA tiene en sus cajones.

## Prueba de aceptación (Play en Studio)

1. Elige a Dante. En consola del SERVIDOR debe aparecer:
   `[PursuitCore] Animación de <tu usuario> activa: driver proxy->rig
   (cajones Animate: N, estados: ...)`
   — si N sale 14-16, el rig trae sus cajones y todo está conectado.
2. Camina: Dante debe ANIMAR caminar/correr (cajón `run`), no deslizarse.
3. Salta: pos de salto (`jump`); en el aire `fall`; al aterrizar vuelve a
   `idle`/`run`.
4. Si un EXE te derriba: pose `downed` (tag TD `downed`).
5. Usa Quick Swing (M1): ahora la anim del swing DEBE verse en el cuerpo
   (antes cargaba en el proxy invisible).

## Si algo no se ve

- **Sigue T-pose al caminar** → expande `Animate.walk` y `Animate.run` en
  el rig de `ServerStorage/characters/Dante` (¡el MASTER, no la copia en
  Workspace!) y comprueba que cada cajón tiene su Animation hija con
  AnimationId. Si un cajón está vacío, créale una Animation dentro.
- **Camina pero sin anim de salto** → cajón `jump`/`fall` vacío, igual que
  arriba.
- **El swing sigue mudo** → revisa que la consola no muestre errores del
  AnimHandler; la Animation `Swing1`/`Swing2` debe ser hija del script
  Quick Swing (así estaba ya en tu Studio).
- **Nada de nada y sin la línea de consola del paso 1** → el módulo no se
  llamó: verifica que `pursuitAnimate` es ModuleScript, está DENTRO de la
  carpeta pursuitBridge, y que reemplazaste `pursuitCharacter` completo.

## Rollback

Borra el ModuleScript `pursuitAnimate` y restaura `pursuitCharacter` y
`AnimHandler` con las copias anteriores (o descarta los cambios en git:
`git checkout -- Server/game/misc/pursuitBridge/pursuitCharacter.luau
StarterGui/GameModules/AnimHandler.luau`). El resto del puente no se tocó.

## Verificación realizada antes de entregar

- Máquina de estados simulada 1:1 (scripts/s30_state_sim.py): 19/19 firmas
  OK — idle/walk/run, ciclo de salto completo, downed gana sobre todo, sit,
  safety-net sin eventos, cajón vacío no rompe y corta el track previo,
  muerte, doble attach idempotente.
- Chequeo de sintaxis con parser (luaparser) en los 3 archivos: el módulo
  nuevo parsea limpio; en pursuitCharacter el parser falla IGUAL en la
  versión HEAD que lleva 20 sesiones funcionando en tu juego (limitación
  del parser con construcciones Luau, no un error del archivo — el diff
  del parche son solo 3 inserciones del mismo patrón que el resto del
  archivo).
