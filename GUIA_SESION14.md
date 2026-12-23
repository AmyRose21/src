# Guía de instalación — Sesión 14: "El error exacto no me sale" (diagnóstico en vivo)

## 1. Qué estaba pasando (la respuesta a tu pregunta)

Tu pregunta: *"¿cuál es el problema? ¿no se supone que debería seleccionarse?
¿por qué no funciona?"*. Así funciona la cadena, punto por punto:

1. **Que Dante aparezca en la lista** solo significa que el CLIENTE conoce el
   nombre "dante" (dataStorage). Por eso lo ves en el carrusel.
2. **Al presionar seleccionar**, el cliente esconde los botones y le pide al
   SERVIDOR que te convierta en Dante.
3. El servidor **necesita el puente PursuitCore** (el ModuleScript
   `pursuitBridge`) para construir el personaje: rig R15, cola, alas, caras,
   vida. Es el único que sabe cómo.
4. Si el puente no cargó, el servidor **cancela la selección a propósito** y
   le devuelve los botones a tu pantalla (mecanismo `selectionError`). No es
   un error rojo porque nada está roto: es un rechazo diseñado. Por eso "no
   te sale el error exacto": el motivo se imprimía UNA sola vez al arrancar
   el servidor… entre otros cientos de mensajes, donde nadie lo encuentra.

Dato clave: **tu GitHub está perfecto** — comprobé tu última subida y los 3
archivos son idénticos byte a byte a lo entregado. O sea, el CÓDIGO del
puente está completo; lo que falla es **cómo quedó instalado en tu Studio**
(no se creó el ModuleScript, se creó como Script verde, quedó vacío el
pegado, o solo existe la carpeta vieja rota). Y solo el juego puede decirte
cuál de esas es. Para eso es esta sesión.

## 2. Qué cambia esta sesión (1 solo archivo)

| Archivo | Qué hace |
|---|---|
| `Server/game/morphs.server.luau` | Ahora el juego **te dice el error exacto dos veces**: (a) al arrancar, en la ÚLTIMA línea del arranque ("RESUMEN DE ARRANQUE"); y (b) **en el momento exacto en que elegís a Dante**, re-escanea `game/misc`, reintenta cargar el ModuleScript y te imprime un bloque "DIAGNOSTICO EN VIVO" al final de la consola — justo donde estás mirando. Además, si un require devuelve algo raro, te dice QUÉ pieza falta ("sin .character") en vez de "table: 0x..." que no decía nada. |

No toca nada más: el puente, el RigConverter y el cliente quedan igual.

## 3. Instalación (2 minutos)

1. Aplicá el archivo del zip: `Server/game/morphs.server.luau` (reemplaza el
   contenido del que ya tenés en `ServerScriptService/game/`).
2. **Play**.

## 4. Qué vas a ver

**Al arrancar** (buscá la ÚLTIMA línea [PursuitCore] del arranque):

- Si todo bien: `[PursuitCore] pursuitBridge cargado (ModuleScript unico, Sesion 13): Dante disponible.` → elegí Dante y listo.
- Si falló: `[PursuitCore] RESUMEN DE ARRANQUE: el puente NO cargo. MOTIVO EXACTO: <motivo>. ARREGLO: <arreglo>` → ya tenés la causa sin buscar nada.

**Al elegir a Dante sin puente** (esto es lo nuevo) — al final de la consola:

```
[PursuitCore] ============================================================
[PursuitCore] PUENTE PURSUITCORE - DIAGNOSTICO EN VIVO (re-escaneo en este instante):
[PursuitCore] 1. ServerScriptService/game/misc existe: SI
[PursuitCore] 2. Dentro de misc hay estos objetos con 'pursuit' en el nombre:
[PursuitCore]    - se llama "pursuitBridge" y es un ModuleScript
[PursuitCore]    - se llama "pursuitBridge" y es un Folder
[PursuitCore] 3. El ModuleScript 'pursuitBridge' existe y tiene N caracteres de codigo...
[PursuitCore] 4. require(pursuitBridge): ERROR EXACTO -> <el error, con texto>
[PursuitCore] 5. Lo que dio el servidor AL ARRANCAR: <motivo>
[PursuitCore] ARREGLO: <qué hacer>
[PursuitCore] ============================================================
```

Cada intento de selección repite el bloque (con el estado ACTUAL: si
arreglás algo a mitad de partida, el punto 2 lo refleja).

## 5. Cómo leer el diagnóstico

| Lo que dice | Causa | Arreglo |
|---|---|---|
| Punto 2: no hay NINGÚN objeto con 'pursuit' | El ModuleScript nunca se creó (o quedó en otra carpeta) | Clic derecho en `game/misc` → Insert Object → **ModuleScript** → nombrarlo EXACTAMENTE `pursuitBridge` |
| Punto 2: es un **Script** / otra cosa | Lo creaste verde (Script) en vez de ModuleScript | Borrálo y creá un ModuleScript |
| Punto 3: tiene **0** caracteres | El pegado quedó vacío | Reemplazá el contenido con el `pursuitBridge.luau` COMPLETO |
| Punto 4: ERROR EXACTO -> "Expected ... got ..." (error de sintaxis) | El pegado quedó cortado a la mitad | Reemplazá el contenido con el archivo COMPLETO y Guardá (Ctrl+S) |
| Punto 4: EXITOSO pero Dante sigue sin salir | El puente ya NO es el problema | Revisá el modelo `Dante` en `ServerStorage.characters` (aviso: "No se encontro el rig") |
| Solo aparece la carpeta vieja en el punto 2 | Estás usando la carpeta rota de 7 módulos | Borrala y pasate al ModuleScript único |

## 6. Rollback

Reemplazá `morphs.server.luau` con el de la Sesión 13. Nada más — ningún
otro sistema se tocó.

## 7. Archivos del zip

```
Server/game/morphs.server.luau    (modificado — diagnóstico en vivo)
docs/CACHE.md                     (actualizado)
docs/LEARNING.md                  (actualizado)
GUIA_SESION14.md                  (esta guía)
```
