# GUÍA DE INSTALACIÓN — S47 · POSE T DEFINITIVA (animador EXTERNO)

## Qué arregla esta versión

Dante seguía en pose T aunque el `Animate` del rig tuviera info y el
`dataStorage` tuviera las animaciones. **La causa real**: el animador de S46
tenía que ir pegado DENTRO del rig como hijo llamado `DanteAnimate`, y ahí hay
3 trampas:

1. **El juego DESACTIVA el "Animate" del rig.** El morph renombra cualquier
   script "Animate" del rig a `Animate_Drawers` y lo apaga (es el animator
   viejo con ids ajenas). Si la info se pega en ese "Animate" (revivirlo),
   el juego lo mata en cada selección: el panel dice "SIN ANIMADOR".
2. **La ubicación del rig cambia.** En Studio el rig vive en
   `Workspace > characters > Dante`, pero al ARRANCAR el juego la carpeta se
   mueve a `ServerStorage.characters`. La guía S46 decía "ServerStorage":
   en modo edición ahí no existe.
3. **El nombre exacto importa.** El panel busca un hijo llamado exactamente
   `DanteAnimate` (LocalScript) hijo directo del rig.

**S47 elimina el problema entero: el animador ya NO vive en el rig.** Es un
script externo en `StarterGui > client` (la misma carpeta donde ya
reemplazaste `DanteMovementDebug` y `dataStorage` mil veces) que encuentra el
cuerpo de Dante solo, lee TUS animaciones del `dataStorage` y las reproduce.
Además anima el dummy de la pantalla de selección (preview) sin que tengas
que hacer nada.

## Archivos del zip y dónde va cada uno (SOLO 2 PASOS)

| # | Archivo del zip | Dónde va en Studio |
|---|---|---|
| 1 | `DanteAnimator.client.luau` | **NUEVO**: `StarterGui > client` → crear un **LocalScript** llamado `DanteAnimator` (al lado de `dataStorage`) y pegarle TODO el contenido del archivo. |
| 2 | `DanteMovementDebug.client.luau` | `StarterGui > client > DanteMovementDebug` (LocalScript) → **reemplazar** el código por el del zip. La fila "Anim" del panel ahora detecta al animador externo. |

**No hay que tocar nada más**: ni el rig, ni ServerStorage, ni el dummy de
seleccion, ni morphs, ni dataStorage (tus ids ya están bien). Lo que hayas
pegado antes dentro del rig puede quedarse ahí (el juego lo ignora).

## Verificación en 30 segundos

1. Entra a una partida, morfa a Dante y abre la consola del cliente (F9).
   **TIENES** que ver:
   `[DANTE-ANIMATOR] S47 externo activo (jugador TU_NOMBRE). idle:dataStorage, walk:dataStorage, run:dataStorage, ...`
   → está leyendo TUS animaciones del dataStorage. Dante ya no está en T.
2. Pulsa **F8** y mira el panel: la fila **Anim** debe mostrar
   `idle · S47-ext` (o `walk · S47-ext` / `run · S47-ext` al moverte).

### Si algo sale mal

- **Panel dice `Anim: SIN ANIMADOR`** → el paso 1 no se hizo bien: el script
  va en `StarterGui > client`, como **LocalScript** (no ModuleScript, no
  Script), llamado exactamente `DanteAnimator`.
- **No aparece `[DANTE-ANIMATOR] S47 externo activo` en consola** → el
  `DanteAnimator` no existe o está en otra carpeta (no dentro de `client`).
- **Consola dice `la id X no es jugable en este juego`** → esa animación la
  subió una cuenta distinta a la dueña del juego. Re-súbela con la cuenta
  dueña y cambia la id en la entrada `dante` del `dataStorage`.
- **Consola dice `MUERTA(...)` en downed/crawl** → son las dos animaciones
  viejas de PursuitCore: mientras las re-subes, Dante usa otra animación
  hermana (no se queda en T).

## Qué NO cambió (para tu tranquilidad)

- **Salto y movilidad (S42–S45) intactos**: ni morphs ni debug-servidor se
  tocaron (siguen siendo los de S45, que siguen siendo válidos).
- El `DanteAnimate` interno del rig (S46) sigue funcionando si algún día lo
  pegas bien: si el rig trae el suyo, el externo **se retira solo** (nunca
  animan dos a la vez).
- Para cambiar una animación de Dante solo editas la entrada `dante` del
  `dataStorage` — el animador externo la toma solo, incluso con la partida
  abierta tras re-morfar.

## Por qué esto es más robusto (resumen técnico)

| Antes (S46) | Ahora (S47) |
|---|---|
| Script pegado DENTRO del rig (frágil) | Script en `StarterGui > client` (estable, igual que el resto del juego) |
| El juego podía desactivarlo (renombraba el "Animate") | Nada del juego lo toca |
| Depende del nombre exacto y ubicación del rig en Studio | Encuentra el rig solo (`DanteRig` en tu personaje + `dante dummy` del preview) |
| Si fallaba el pegado → pose T | Si falta, el panel te dice EXACTAMENTE qué archivo falta |
