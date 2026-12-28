# GUÍA DE INSTALACIÓN — S51 · CÁMARA QUIETA PARA DANTE (camara de OM)

## Qué arregla esta versión

En los mapas OM, la cámara de OM **orbita desde la cabeza del personaje**.
Con Dante, esa cabeza es la del avatar invisible, y el juego la anima con
las animaciones de Dante — así que la cámara subía y bajaba con cada
movimiento de cabeza (ese temblor arriba/abajo que da mareo).

**S51: los personajes de PursuitCore (Dante, y los que vengan después) ya no
exponen la cabeza a la cámara.** La cámara queda quieta: orbita desde un
punto fijo sobre la raíz del personaje (el mismo respaldo estable que la
cámara ya usaba al girar o saltar). Los personajes normales de TD siguen
exactamente igual que siempre (siguen su pieza "head" propia, que no tiembla).

## Archivo que viene en el zip (solo el modificado)

| Archivo del zip | Dónde va en Studio | Tipo |
|---|---|---|
| `Client/Camara de OM.client.luau` | `StarterPlayer > StarterPlayerScripts > Camara de OM` | LocalScript |

**OJO: esta vez la carpeta es distinta.** No es `StarterGui > client` como
los scripts de Dante — este script vive en **StarterPlayerScripts**, dentro
de **StarterPlayer**.

## Pasos

1. Abre el juego en Roblox Studio.
2. Ve a **StarterPlayer > StarterPlayerScripts**.
3. Abre el LocalScript **"Camara de OM"**, borra todo su contenido y pega el
   de `Client/Camara de OM.client.luau` del zip.
4. Guarda y publica.

## Cómo comprobar que quedó bien instalado

Entra a una partida. En la consola (F9) debe aparecer al cargar:

- `[OM-CAM] Camara de OM v5 (S51) cargada: PursuitCore (dante) = camara QUIETA, sin seguir la cabeza. TD: igual que siempre (siguen su pieza head).`

(si no aparece, el script pegado es el viejo: repite los pasos).

## Qué probar en el juego

1. Elige a Dante en un mapa OM y **camina/corre**: la cámara debe estar
   estable, sin ese sube-y-baja.
2. Salta y gira la cámara: todo como siempre.
3. Elige un personaje normal de TD (Amy, Sonic…): su cámara debe comportarse
   exactamente igual que antes (esa era la idea: TD no cambia nada).

## Para los futuros personajes de PursuitCore

Cuando entremos otro personaje de PursuitCore, para darle también la cámara
quieta hay dos opciones (sin tocar más este script):

- añadir su tag a la lista `STILL_CAMERA_TAGS` de este mismo archivo, o
- marcar en el morph del personaje el atributo `PCStillCamera = true`
  (el script lo respeta automáticamente).

## Notas

- Este cambio no toca la física, los saltos ni las animaciones; es
  únicamente de dónde mira la cámara.
- Los fixes v4 anteriores de esta misma cámara (bloqueo del ratón, salto al
  desbloquear, caída al terminar habilidades) siguen incluidos.
