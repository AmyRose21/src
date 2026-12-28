# GUÍA DE INSTALACIÓN — S46 · ANIMACIONES DE DANTE (fin de la pose T)

## Qué arregla esta versión

Dante estaba en pose T porque el script que anima su cuerpo (el
`DanteAnimate` que vive dentro del rig) solo leía las animaciones
**originales de PursuitCore** — esas animaciones pertenecen al dueño de
ESE juego y **en tu juego no cargan** (Roblox solo reproduce animaciones
subidas por el dueño del juego, o compartidas por él).

Tú subiste las animaciones a tu cuenta y las pusiste en
`dataStorage.animations.dante` — eso estaba perfecto, pero el script
**nunca leía esa tabla**. S46 lo arregla: ahora el animador de Dante lee
TUS animaciones directamente del dataStorage, y si una id no carga
(por ejemplo las de downed/crawl que siguen siendo las viejas de
PursuitCore) lo avisa en consola y usa una animación hermana mientras
tanto — **nunca más pose T**.

## Archivos del zip y dónde va cada uno

| # | Archivo del zip | Dónde va en Studio (reemplazar el código fuente) |
|---|---|---|
| 1 | `DanteAnimate.client.luau` | **DENTRO del rig de Dante**: `ServerStorage > characters > Dante` (el modelo del rig) → LocalScript hijo llamado `DanteAnimate`. **Si ya existe un DanteAnimate viejo: bórralo y pega este.** |
| 2 | `animationTables.luau` | `StarterGui > client > animator > animationTables` (ModuleScript). Protege tu `land = { 0 }` de la entrada dante para que no rompa el animator del juego. |
| 3 | `dataStorage.luau` | `StarterGui > client > dataStorage` (ModuleScript). Es TU versión (tus ids de animación están intactos); solo trae la nota de `sprintJump` corregida. |
| 4 | `DanteMovementDebug.client.luau` | `StarterGui > client > DanteMovementDebug` (LocalScript). El panel F8 ahora muestra el build del animador. |

**Opcional (preview de selección):** para que Dante no se quede congelado
en la pantalla de selección, pega también el `DanteAnimate.client.luau`
como hijo del dummy `ReplicatedStorage > dummies > selection > dante dummy`
(el script detecta solo que está suelto y reproduce únicamente la
animación de parada).

## Verificación en 30 segundos (2 pasos)

1. Entra a una partida, morfa a Dante y abre la consola del cliente (F9):
   **TIENES** que ver una línea así:
   `[DANTE-ANIMATE] S46 activo. idle:dataStorage, walk:dataStorage, run:dataStorage, jump:dataStorage, ...`
   → eso significa que está leyendo TUS animaciones del dataStorage.
2. Pulsa F8 y mira el panel: la fila **Anim** debe mostrar el estado y
   `S46`, por ejemplo `run · S46`.

### Si algo sale mal

- **Panel dice `Anim: SIN ANIMADOR`** → el paso 1 no se hizo bien: el
  script va DENTRO del modelo del rig (`ServerStorage.characters.Dante`),
  no al lado. El mismo panel te avisa con una alerta.
- **Panel dice `Anim: idle · S40 viejo`** → quedó el DanteAnimate viejo:
  bórralo y pega el nuevo (paso 1).
- **Consola dice `MUERTA(140045885855455)` o `MUERTA(71615767369070)`** →
  son las animaciones **downed y crawl** que siguen siendo las viejas de
  PursuitCore (tú no re-subiste esas dos). Dante usa otra animación
  mientras tanto (no queda en T), pero para tenerlas bien: súbelas a tu
  cuenta y en la entrada `dante` del dataStorage cambia
  `downed = { nueva_downed, nueva_crawl }`. No hay que tocar nada más.
- **Consola dice `la id X no es jugable en este juego`** → esa animación
  la subió otra cuenta distinta a la dueña del juego. Re-súbela con la
  cuenta dueña del juego y cambia la id en el dataStorage.

## Qué NO cambió (para tu tranquilidad)

- El salto y la movilidad (S42–S45) están **intactos**: morphs, debug del
  servidor y todo el sistema de física no se tocaron en esta sesión.
- El panel sigue validando que morphs/debug-servidor sean mínimo S45.
- Para las demás animaciones solo tienes que editar la entrada `dante`
  del `dataStorage` — el rig las toma solo. Y si algún día subes una
  animación de **salto corriendo** propia, añade `sprintJump = { ID }`
  en esa misma entrada: el rig la usará solo para saltar mientras corres.
