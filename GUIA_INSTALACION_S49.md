# GUÍA DE INSTALACIÓN — S49 · SALTOS Y CUERPO SIN COLISIÓN

## Qué arregla esta versión

1. **Salto normal → animación `jump`, siempre.**
   Antes el animador miraba el estado del personaje solo 10 veces por segundo
   y con un fundido lento (0.15 s); un salto corto se cambiaba a `fall` antes
   de que se viera la animación de salto. Ahora reacciona al evento de salto
   en el mismo instante (como los personajes normales de TD), entra con un
   fundido de 0.05 s y mantiene la animación de salto un mínimo de 0.3 s.
2. **Salto corriendo → animación `fall`.**
   Ya no se usa ninguna animación propia de salto-corriendo.
3. **Un salto parado ya no sale como "salto de carrera".**
   El juego activa el sprint (`isRunning`) con solo apretar Shift (o con el
   sprint en modo alternado), aunque estés quieto. Antes eso bastaba para
   que el salto saliera como salto de carrera. Ahora hace falta estar
   corriendo de verdad (sprint activado **y** velocidad real de carrera).
4. **El cuerpo de Dante no roza el suelo ni los escalones (en el cliente).**
   El servidor ya quitaba la colisión a las partes del cuerpo, pero el motor
   de Roblox puede volver a activarla en el cliente. Hasta S47 el panel solo
   avisaba; S49 la desactiva en el acto. Es lo que perseguía el movimiento
   lateral al caminar y los tropiezos en escalones.

## Archivos que vienen en el zip (solo los modificados)

| Archivo del zip | Dónde va en Studio | Tipo |
|---|---|---|
| `DanteAnimator.client.luau` | `StarterGui > client > DanteAnimator` | LocalScript |
| `DanteMovementDebug.client.luau` | `StarterGui > client > DanteMovementDebug` | LocalScript |
| `GUIA_INSTALACION_S49.md` | (esta guía) | — |
| `EXPLICACION_ANIMACION_DANTE.md` | (documento de explicación) | — |
| `CACHE.md`, `LEARNING.md` | (memoria de la asistente) | — |

No cambies nada más: `morphs`, `dataStorage`, `DanteDebug` del servidor,
`animationTables` y el `DanteAnimate` interno del rig siguen siendo los de
S45–S47.

## Pasos

1. Abre el juego en Roblox Studio.
2. Ve a `StarterGui > client`.
3. Abre el script **`DanteAnimator`** (LocalScript), borra todo su contenido y
   pega el de `DanteAnimator.client.luau` del zip.
4. Abre el script **`DanteMovementDebug`** (LocalScript), borra todo su
   contenido y pega el de `DanteMovementDebug.client.luau` del zip.
5. Guarda y publica.

## Cómo comprobar que quedó bien instalado

Entra a una partida y elige a Dante. En la consola (F9) debe aparecer:

- `[DANTE-ANIMATOR] Animador EXTERNO de Dante S49 cargado...`
- `[DANTE-ANIMATOR] S49 externo activo (jugador TU_NOMBRE). idle:dataStorage, ...`
- `[DANTE-DEBUG] BUILD S49 ACTIVO (cliente)...`

Y en el panel F8, la fila **Anim** debe decir `idle · S49-ext`.

Si dice `S47-ext` o `S47`, el script que pegaste es el viejo: repite los
pasos 3 y 4.

## Qué probar en el juego

1. **Parado, sin tocar Shift:** salta → animación de salto normal.
2. **Caminando (sin sprint):** salta → animación de salto normal.
3. **Con Shift apretado pero parado:** salta → animación de salto normal
   (antes salía la de carrera).
4. **Corriendo:** salta → animación de `fall` desde el despegue.
5. **Camina y sube escalones** con el panel F8 abierto:
   - Si en la consola aparece
     `COLISION ON en parte del rig '...' -> desactivada en cliente [S49]`,
     el motor le estaba dando colisión al cuerpo y esa era la causa del
     movimiento lateral y de los tropiezos.
   - Si el movimiento lateral sigue igual **sin** ese aviso, el balanceo
     viene de la propia animación de caminar (mueve la cadera), no de la
     física. Avísame y lo reviso por ese lado.

## Notas

- Si en tu copia de `dataStorage` añadiste una clave `sprintJump`, no pasa
  nada: S49 la ignora (el salto corriendo siempre usa `fall`).
- El animador interno del rig (`DanteAnimate`, S46) no cambió. Si algún día
  lo pegas dentro del rig, el externo se retira y los saltos vuelven al
  comportamiento viejo. No lo instales.
